import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:parkir_mana/app/data/services/location_service.dart';
import 'package:parkir_mana/app/theme/app_colors.dart';
import 'package:parkir_mana/app/widgets/brand_sign.dart';
import 'package:parkir_mana/utils/formatters.dart';

class MiniLiveParkingCard extends StatelessWidget {
  const MiniLiveParkingCard({
    super.key,
    required this.previewPosition,
    required this.previewAddress,
    required this.locationStatus,
    required this.isLoadingPreview,
    required this.isSavingNavigation,
    required this.onSaveParking,
    required this.onRefreshLocation,
    this.mapController,
    this.enableLiveTiles = true,
  });

  final LatLng? previewPosition;
  final String? previewAddress;
  final LocationReadinessStatus? locationStatus;
  final bool isLoadingPreview;
  final bool isSavingNavigation;
  final VoidCallback onSaveParking;
  final VoidCallback onRefreshLocation;
  final MapController? mapController;
  final bool enableLiveTiles;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final pos = previewPosition;
    final isDark = theme.brightness == Brightness.dark;

    final bool needsAction = locationStatus ==
            LocationReadinessStatus.serviceDisabled ||
        locationStatus == LocationReadinessStatus.permissionDenied ||
        locationStatus == LocationReadinessStatus.permissionDeniedForever;

    final String statusLabel;
    final Color statusDotColor;
    if (isLoadingPreview) {
      statusLabel = 'Mencari posisi GPS...';
      statusDotColor = theme.colorScheme.primary;
    } else if (pos != null) {
      statusLabel = 'Posisi GPS siap';
      statusDotColor = semantic.success;
    } else if (locationStatus == LocationReadinessStatus.serviceDisabled) {
      statusLabel = 'GPS perangkat nonaktif';
      statusDotColor = semantic.amberBorder;
    } else if (needsAction) {
      statusLabel = 'Izin lokasi belum aktif';
      statusDotColor = semantic.amberBorder;
    } else {
      statusLabel = 'Siap catat parkir';
      statusDotColor = theme.colorScheme.primary;
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 224,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Architectural parking-bay canvas (always visible underneath / offline)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkSurfaceSubtle
                        : AppColors.lightSurfaceSubtle,
                  ),
                  child: CustomPaint(
                    painter: _ParkingBayPainter(
                      lineColor: semantic.border,
                      accentColor: theme.colorScheme.primary.withValues(
                        alpha: isDark ? 0.24 : 0.16,
                      ),
                    ),
                  ),
                ),

                // Live read-only OpenStreetMap preview when GPS position is locked
                if (pos != null)
                  IgnorePointer(
                    child: FlutterMap(
                      mapController: mapController,
                      options: MapOptions(
                        initialCenter: pos,
                        initialZoom: 17.0,
                        interactionOptions: const InteractionOptions(
                          flags: InteractiveFlag.none,
                        ),
                      ),
                      children: [
                        if (enableLiveTiles)
                          TileLayer(
                            urlTemplate:
                                'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.parkirmana.parkir_mana',
                          ),
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: pos,
                              width: 52,
                              height: 52,
                              child: Center(
                                child: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.primary
                                        .withValues(alpha: 0.20),
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Container(
                                    width: 18,
                                    height: 18,
                                    decoration: BoxDecoration(
                                      color: AppColors.lightPrimary,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 3,
                                      ),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Color(0x400F1926),
                                          blurRadius: 8,
                                          offset: Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                // Contrast scrim & live address caption over map
                if (pos != null) ...[
                  const IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: [0.0, 0.52, 1.0],
                          colors: [
                            Color(0x26080C12),
                            Color(0x14080C12),
                            Color(0xDB080C12),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 14,
                    right: 14,
                    bottom: 12,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          previewAddress?.isNotEmpty == true
                              ? previewAddress!
                              : 'Koordinat ${AppFormatters.formatCoordinates(pos.latitude, pos.longitude)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          previewAddress?.isNotEmpty == true
                              ? AppFormatters.formatCoordinates(
                                  pos.latitude,
                                  pos.longitude,
                                )
                              : 'Posisi Anda saat ini di peta sekitar',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFFE2E8F0),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else
                  // Fallback stage when GPS hasn't locked yet or permission denied
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 48, 18, 12),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const BrandSign(size: 36),
                          const SizedBox(height: 8),
                          Text(
                            needsAction
                                ? 'Aktifkan GPS untuk pratinjau peta'
                                : 'Siap menandai lokasi parkir',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            needsAction
                                ? 'Tetap bisa mencatat foto pilar dan lantai di basement.'
                                : 'Ketuk tombol lokasi untuk menampilkan peta sekitar.',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: semantic.inkMuted,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 10),
                          FilledButton.tonalIcon(
                            onPressed:
                                isLoadingPreview ? null : onRefreshLocation,
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(48, 38),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                            ),
                            icon: isLoadingPreview
                                ? const SizedBox(
                                    width: 15,
                                    height: 15,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(
                                    Icons.my_location_rounded,
                                    size: 16,
                                  ),
                            label: Text(
                              needsAction
                                  ? 'Aktifkan Lokasi'
                                  : 'Tampilkan Peta Sekitar',
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Top floating status pill + locate refresh button
                Positioned(
                  top: 10,
                  left: 12,
                  right: 12,
                  child: Row(
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: pos != null
                                ? const Color(0xD90F1926)
                                : theme.colorScheme.surface
                                    .withValues(alpha: 0.94),
                            borderRadius: BorderRadius.circular(999),
                            border: pos != null
                                ? null
                                : Border.all(color: semantic.border),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (isLoadingPreview)
                                SizedBox(
                                  width: 11,
                                  height: 11,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: pos != null
                                        ? Colors.white
                                        : theme.colorScheme.primary,
                                  ),
                                )
                              else
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: statusDotColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              const SizedBox(width: 7),
                              Flexible(
                                child: Text(
                                  statusLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: pos != null
                                        ? Colors.white
                                        : theme.colorScheme.onSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Material(
                        color: theme.colorScheme.surface
                            .withValues(alpha: 0.94),
                        shape: CircleBorder(
                          side: BorderSide(color: semantic.border),
                        ),
                        child: IconButton(
                          onPressed:
                              isLoadingPreview ? null : onRefreshLocation,
                          tooltip: 'Perbarui posisi peta sekitar',
                          constraints: const BoxConstraints.tightFor(
                            width: 38,
                            height: 38,
                          ),
                          padding: EdgeInsets.zero,
                          icon: Icon(
                            Icons.my_location_rounded,
                            size: 18,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Action Deck
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Belum ada kendaraan terparkir',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.25,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  pos != null
                      ? 'Koordinat sekitar sudah siap. Ketuk tombol di bawah untuk menambah foto pilar dan timer.'
                      : 'Simpan titik GPS, foto pilar atau papan blok, serta pengingat agar kendaraan mudah ditemukan.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 13,
                    color: semantic.inkMuted,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: isSavingNavigation ? null : onSaveParking,
                    icon: isSavingNavigation
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: theme.colorScheme.onPrimary,
                            ),
                          )
                        : const Icon(Icons.add_location_alt_outlined, size: 20),
                    label: Text(
                      isSavingNavigation
                          ? 'Mengunci posisi GPS...'
                          : 'Simpan Lokasi Parkir',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Stylized architectural parking bay stall lines for the offline/fallback stage.
class _ParkingBayPainter extends CustomPainter {
  const _ParkingBayPainter({
    required this.lineColor,
    required this.accentColor,
  });

  final Color lineColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final bayPaint = Paint()
      ..color = lineColor.withValues(alpha: 0.75)
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;

    final lanePaint = Paint()
      ..color = accentColor
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    // Subtle top and bottom parking stall dividers
    const stallCount = 4;
    final stallWidth = size.width / stallCount;
    final topStallDepth = size.height * 0.22;
    final bottomStallTop = size.height * 0.78;

    for (var i = 1; i < stallCount; i++) {
      final x = stallWidth * i;
      canvas.drawLine(Offset(x, 0), Offset(x, topStallDepth), bayPaint);
      canvas.drawLine(
        Offset(x, bottomStallTop),
        Offset(x, size.height),
        bayPaint,
      );
    }

    // Center driving lane guide line (dashed)
    final centerY = size.height * 0.5;
    const dashWidth = 14.0;
    const dashGap = 12.0;
    var startX = 16.0;
    while (startX < size.width - 16) {
      final endX = (startX + dashWidth).clamp(0.0, size.width - 16);
      canvas.drawLine(Offset(startX, centerY), Offset(endX, centerY), lanePaint);
      startX += dashWidth + dashGap;
    }
  }

  @override
  bool shouldRepaint(covariant _ParkingBayPainter oldDelegate) {
    return oldDelegate.lineColor != lineColor ||
        oldDelegate.accentColor != accentColor;
  }
}
