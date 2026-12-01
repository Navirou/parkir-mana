import 'dart:io';

import 'package:flutter/material.dart';
import 'package:parkir_mana/app/data/models/app_settings.dart';
import 'package:parkir_mana/app/data/models/parking_session.dart';
import 'package:parkir_mana/app/theme/app_colors.dart';
import 'package:parkir_mana/app/theme/app_tokens.dart';
import 'package:parkir_mana/app/widgets/countdown_text.dart';
import 'package:parkir_mana/app/widgets/safe_local_image.dart';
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
      pricingMode: session.pricingMode,
    );

    final coordsText = AppFormatters.formatCoordinates(
      session.latitude,
      session.longitude,
    );
    final reminderNote = session.hasTimer
        ? 'Pengingat ${session.reminderMinutes} mnt sebelum habis'
        : 'Tanpa pengingat timer';
    final noteDisplay = session.note?.isNotEmpty == true
        ? session.note!
        : 'Lokasi parkir tersimpan';

    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        borderRadius: AppRadii.brMd,
        boxShadow: [
          BoxShadow(
            color: isDark
                ? AppColors.heroCardShadowDark
                : AppColors.heroCardShadowLight,
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hero Photo Stage (16:10) with WCAG AA guaranteed >= 80% scrim
          AspectRatio(
            aspectRatio: 16 / 10,
            child: hasFile
                ? Semantics(
                    button: true,
                    label: 'Perbesar foto lokasi parkir: $noteDisplay',
                    child: InkWell(
                      onTap: onPhotoTap,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Hero(
                            tag: 'parking-photo-${session.id}',
                            child: SafeLocalImage(
                              path: session.photoPath!,
                              semanticLabel: 'Foto patokan parkir $noteDisplay',
                              fallbackIconSize: 34,
                            ),
                          ),
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                stops: [0.0, 0.42, 0.58, 1.0],
                                colors: [
                                  AppColors.scrimTopSoft,
                                  AppColors.scrimTransparent,
                                  AppColors.scrimTextSafe,
                                  AppColors.scrimBottomStrong,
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
                                    decoration: const BoxDecoration(
                                      color: AppColors.scrimBadgeBg,
                                      borderRadius: AppRadii.brPill,
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.zoom_in_rounded,
                                          size: 15,
                                          color: AppColors.scrimInk,
                                        ),
                                        SizedBox(width: 5),
                                        Text(
                                          'Perbesar',
                                          style: TextStyle(
                                            color: AppColors.scrimInk,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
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
                                      noteDisplay,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          theme.textTheme.titleMedium?.copyWith(
                                        color: AppColors.scrimInk,
                                        height: 1.25,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      'Disimpan pukul ${AppFormatters.formatClock(session.startAt)}',
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: AppColors.scrimInkMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : Container(
                    color: semantic.surfaceTonal,
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.no_photography_rounded,
                          size: 32,
                          color: semantic.inkMuted,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          session.note?.isNotEmpty == true
                              ? session.note!
                              : 'Tanpa foto lokasi parkir',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Disimpan pukul ${AppFormatters.formatClock(session.startAt)}. Ketuk Edit untuk menambah foto.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
          ),

          // Card Body
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CountdownText(session: session, now: now),
                const SizedBox(height: AppSpacing.md),

                // Vehicle & Local Fee Estimate Strip (FR-18) + Edit button (FR-17)
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: semantic.surfaceSubtle,
                        borderRadius: AppRadii.brXs,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            session.vehicleType == 'mobil'
                                ? Icons.directions_car_rounded
                                : Icons.two_wheeler_rounded,
                            size: 16,
                            color: semantic.inkMuted,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            session.vehicleType == 'mobil' ? 'Mobil' : 'Motor',
                            style: theme.textTheme.labelMedium,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        session.isFlatRate
                            ? 'Tarif flat ${AppFormatters.formatRupiah(fee)}'
                            : 'Estimasi ${AppFormatters.formatRupiah(fee)}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontSize: 13,
                          color: semantic.inkMuted,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit_rounded, size: 17),
                      label: const Text('Edit'),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(
                          AppBreakpoints.minTouchTarget,
                          AppBreakpoints.minTouchTarget,
                        ),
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
                        Icons.location_on_rounded,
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
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            session.address?.isNotEmpty == true
                                ? '$coordsText, $reminderNote'
                                : 'Alamat belum dimuat, $reminderNote',
                            style: theme.textTheme.bodySmall?.copyWith(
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
                        onPressed:
                            isRefreshingMetadata ? null : onRefreshMetadata,
                        tooltip: 'Muat ulang alamat dan cuaca',
                        icon: isRefreshingMetadata
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.refresh_rounded, size: 20),
                      ),
                  ],
                ),

                if (onRefreshMetadata != null &&
                    (session.address?.isNotEmpty != true || !hasWeather)) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed:
                          isRefreshingMetadata ? null : onRefreshMetadata,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(
                          AppBreakpoints.minTouchTarget,
                          AppBreakpoints.minTouchTarget,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                      ),
                      icon: isRefreshingMetadata
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.refresh_rounded, size: 18),
                      label: Text(
                        isRefreshingMetadata
                            ? 'Memuat alamat dan cuaca...'
                            : 'Muat ulang alamat dan cuaca',
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: AppSpacing.lg),

                // Primary & Secondary Actions
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: onOpenMap,
                    icon: const Icon(Icons.near_me_rounded, size: 18),
                    label: const Text('Buka Peta dan Arah'),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.tonalIcon(
                        onPressed: onExtend,
                        icon:
                            const Icon(Icons.add_circle_outline_rounded, size: 18),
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
      ),
    );
  }
}
