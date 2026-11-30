import 'dart:io';

import 'package:flutter/material.dart';
import 'package:parkir_mana/app/data/models/app_settings.dart';
import 'package:parkir_mana/app/data/models/parking_session.dart';
import 'package:parkir_mana/app/theme/app_colors.dart';
import 'package:parkir_mana/app/widgets/countdown_text.dart';
import 'package:parkir_mana/utils/formatters.dart';

class ParkingCard extends StatelessWidget {
  const ParkingCard({
    super.key,
    required this.session,
    required this.settings,
    required this.now,
    required this.onPhotoTap,
    required this.onOpenMap,
    required this.onExtend,
    required this.onEdit,
    required this.onFinish,
    this.hasWeather = false,
    this.isRefreshingMetadata = false,
    this.onRefreshMetadata,
  });

  final ParkingSession session;
  final AppSettings settings;
  final DateTime now;
  final VoidCallback onPhotoTap;
  final VoidCallback onOpenMap;
  final VoidCallback onExtend;
  final VoidCallback onEdit;
  final VoidCallback onFinish;
  final bool hasWeather;
  final bool isRefreshingMetadata;
  final VoidCallback? onRefreshMetadata;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final hasFile =
        session.hasPhoto && File(session.photoPath!).existsSync();

    final elapsed = now.difference(session.startAt);
    final safeElapsed = elapsed.isNegative ? Duration.zero : elapsed;
    final fee = AppFormatters.calculateParkingFee(
      elapsed: safeElapsed,
      vehicleType: session.vehicleType,
      settings: settings,
    );

    final coordsText = AppFormatters.formatCoordinates(
      session.latitude,
      session.longitude,
    );
    final reminderNote = session.hasTimer
        ? 'Pengingat ${session.reminderMinutes} mnt sebelum habis'
        : 'Tanpa pengingat timer';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hero Photo Stage (16:10) with guaranteed contrast scrim
          AspectRatio(
            aspectRatio: 16 / 10,
            child: hasFile
                ? InkWell(
                    onTap: onPhotoTap,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Hero(
                          tag: 'parking-photo-${session.id}',
                          child: Image.file(
                            File(session.photoPath!),
                            fit: BoxFit.cover,
                          ),
                        ),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: [0.0, 0.5, 1.0],
                              colors: [
                                Color(0x14080C12),
                                Color(0x3D080C12),
                                Color(0xDB080C12),
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Align(
                                alignment: Alignment.topRight,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xC70F1926),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.zoom_in_rounded,
                                        size: 15,
                                        color: Colors.white,
                                      ),
                                      SizedBox(width: 5),
                                      Text(
                                        'Perbesar',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    session.note?.isNotEmpty == true
                                        ? session.note!
                                        : 'Lokasi parkir tersimpan',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                      height: 1.25,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'Disimpan pukul ${AppFormatters.formatClock(session.startAt)}',
                                    style: const TextStyle(
                                      color: Color(0xFFE2E8F0),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                : Container(
                    color: semantic.surfaceTonal,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.no_photography_outlined,
                          size: 32,
                          color: semantic.inkMuted,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          session.note?.isNotEmpty == true
                              ? session.note!
                              : 'Tanpa foto lokasi parkir',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Disimpan pukul ${AppFormatters.formatClock(session.startAt)} — ketuk Edit untuk menambah foto',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: semantic.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),

          // Card Body
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CountdownText(session: session, now: now),
                const SizedBox(height: 12),

                // Vehicle & Local Fee Estimate Strip (FR-18) + Edit button (FR-17)
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: semantic.surfaceSubtle,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            session.vehicleType == 'mobil'
                                ? Icons.directions_car_outlined
                                : Icons.two_wheeler_rounded,
                            size: 15,
                            color: semantic.inkMuted,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            session.vehicleType == 'mobil' ? 'Mobil' : 'Motor',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Estimasi ${AppFormatters.formatRupiah(fee)}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: semantic.inkMuted,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: const Text('Edit'),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                    ),
                  ],
                ),

                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Divider(),
                ),

                // Location Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Icon(
                        Icons.location_on_outlined,
                        size: 19,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            session.address?.isNotEmpty == true
                                ? session.address!
                                : 'Koordinat $coordsText',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            session.address?.isNotEmpty == true
                                ? '$coordsText, $reminderNote'
                                : 'Alamat belum dimuat • $reminderNote',
                            style: TextStyle(
                              fontSize: 12,
                              color: semantic.inkMuted,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (onRefreshMetadata != null &&
                        session.address?.isNotEmpty == true &&
                        hasWeather)
                      IconButton(
                        onPressed: isRefreshingMetadata ? null : onRefreshMetadata,
                        tooltip: 'Muat ulang alamat & cuaca',
                        icon: isRefreshingMetadata
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.refresh_rounded, size: 19),
                      ),
                  ],
                ),

                if (onRefreshMetadata != null &&
                    (session.address?.isNotEmpty != true || !hasWeather)) ...[
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: isRefreshingMetadata ? null : onRefreshMetadata,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 36),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                      ),
                      icon: isRefreshingMetadata
                          ? const SizedBox(
                              width: 15,
                              height: 15,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.refresh_rounded, size: 17),
                      label: Text(
                        isRefreshingMetadata
                            ? 'Memuat alamat & cuaca...'
                            : 'Muat ulang alamat & cuaca',
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 16),

                // Primary & Secondary Actions
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: onOpenMap,
                    icon: const Icon(Icons.near_me_outlined, size: 18),
                    label: const Text('Buka Peta dan Arah'),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.tonalIcon(
                        onPressed: onExtend,
                        icon: const Icon(Icons.add_circle_outline, size: 18),
                        label: const Text('Perpanjang'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onFinish,
                        icon: const Icon(Icons.check_rounded, size: 18),
                        label: const Text('Sudah Ambil'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
