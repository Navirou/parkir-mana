import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:parkir_mana/app/data/services/location_service.dart';
import 'package:parkir_mana/app/theme/app_colors.dart';
import 'package:parkir_mana/app/theme/app_tokens.dart';
import 'package:parkir_mana/app/widgets/brand_sign.dart';
import 'package:parkir_mana/utils/formatters.dart';

class MiniLiveParkingCard extends StatefulWidget {
  static const double previewZoom = 19.8;
  static const double previewRadiusMeters = 15.0;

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
  State<MiniLiveParkingCard> createState() => _MiniLiveParkingCardState();
}

class _MiniLiveParkingCardState extends State<MiniLiveParkingCard> {
  bool _tileLoadFailed = false;

  @override
  void didUpdateWidget(covariant MiniLiveParkingCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.previewPosition != oldWidget.previewPosition &&
        _tileLoadFailed) {
      _tileLoadFailed = false;
    }
  }

  void _onTileError(TileImage tile, Object error, StackTrace? stackTrace) {
    if (!mounted || _tileLoadFailed) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_tileLoadFailed) {
        setState(() => _tileLoadFailed = true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final pos = widget.previewPosition;
    final isDark = theme.brightness == Brightness.dark;

    final bool needsAction = widget.locationStatus ==
            LocationReadinessStatus.serviceDisabled ||
        widget.locationStatus == LocationReadinessStatus.permissionDenied ||
        widget.locationStatus ==
            LocationReadinessStatus.permissionDeniedForever;

    final String statusLabel;
    final Color? liveDotColor;
    if (widget.isLoadingPreview) {
      statusLabel = 'Mencari posisi GPS...';
      liveDotColor = null;
    } else if (pos != null) {
      statusLabel = _tileLoadFailed
          ? 'Posisi GPS siap (peta offline)'
          : 'Posisi GPS siap';
      // High-contrast green dot over dark scrim pill (10.15:1)
      liveDotColor = AppColors.scrimSuccessDot;
    } else if (widget.locationStatus ==
        LocationReadinessStatus.serviceDisabled) {
      statusLabel = 'GPS perangkat nonaktif';
      liveDotColor = semantic.amberBorder;
    } else if (needsAction) {
      statusLabel = 'Izin lokasi belum aktif';
      liveDotColor = semantic.amberBorder;
    } else {
      statusLabel = 'Siap catat parkir';
      // Neutral idle state uses an icon rather than a decorative status dot (R-09)
      liveDotColor = null;
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: AppRadii.brLg,
        boxShadow: [
          BoxShadow(
            color: isDark
                ? AppColors.heroCardShadowDark
                : AppColors.heroCardShadowLight,
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
            child: ClipRRect(
              borderRadius: AppRadii.brMd,
              child: pos != null
                  ? SizedBox(
                      height: 224,
                      width: double.infinity,
                      child: _buildLiveMapStage(
                        context: context,
                        pos: pos,
                        isDark: isDark,
                        statusLabel: statusLabel,
                        liveDotColor: liveDotColor,
                      ),
                    )
                  : ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 212),
                      child: _buildFallbackStage(
                        context: context,
                        isDark: isDark,
                        needsAction: needsAction,
                        statusLabel: statusLabel,
                        liveDotColor: liveDotColor,
                      ),
                    ),
            ),
          ),

          // Action Deck
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Belum ada kendaraan terparkir',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  pos != null
                      ? 'Koordinat sekitar sudah siap. Ketuk tombol di bawah untuk menambah foto pilar dan timer.'
                      : 'Simpan titik GPS, foto pilar atau papan blok, serta pengingat agar kendaraan mudah ditemukan.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 13,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: widget.isSavingNavigation
                        ? null
                        : widget.onSaveParking,
                    icon: widget.isSavingNavigation
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: theme.colorScheme.onPrimary,
                            ),
                          )
                        : const Icon(Icons.add_location_alt_rounded, size: 20),
                    label: Text(
                      widget.isSavingNavigation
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
      ),
    );
  }

  Widget _buildLiveMapStage({
    required BuildContext context,
    required LatLng pos,
    required bool isDark,
    required String statusLabel,
    required Color? liveDotColor,
  }) {
    final theme = Theme.of(context);
    final semantic = context.semantic;

    return Stack(
      fit: StackFit.expand,
      children: [
        _buildBayBackdrop(theme, semantic, isDark),

        // Live read-only OpenStreetMap preview zoomed tightly (~15-20 m radius)
        IgnorePointer(
          child: FlutterMap(
            mapController: widget.mapController,
            options: MapOptions(
              initialCenter: pos,
              initialZoom: MiniLiveParkingCard.previewZoom,
              minZoom: 15,
              maxZoom: 21,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.none,
              ),
            ),
            children: [
              if (widget.enableLiveTiles)
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.parkirmana.parkir_mana',
                  maxNativeZoom: 19,
                  maxZoom: 21,
                  errorTileCallback: _onTileError,
                  tileBuilder: isDark
                      ? (_, tileWidget, _) => ColorFiltered(
                            colorFilter: AppColors.darkMapTileFilter,
                            child: tileWidget,
                          )
                      : null,
                ),
              CircleLayer(
                circles: [
                  CircleMarker(
                    point: pos,
                    radius: MiniLiveParkingCard.previewRadiusMeters,
                    useRadiusInMeter: true,
                    color: theme.colorScheme.primary.withValues(alpha: 0.14),
                    borderColor:
                        theme.colorScheme.primary.withValues(alpha: 0.65),
                    borderStrokeWidth: 1.5,
                  ),
                ],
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
                          color:
                              theme.colorScheme.primary.withValues(alpha: 0.22),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.mapMarkerBorder,
                              width: 3,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: AppColors.mapMarkerShadow,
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

        // Guaranteed >= 80% dark scrim across entire bottom text zone (R-25)
        const IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.0, 0.44, 0.62, 1.0],
                colors: [
                  AppColors.scrimTopSoft,
                  AppColors.scrimTransparent,
                  AppColors.scrimTextSafe,
                  AppColors.scrimBottomStrong,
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
                widget.previewAddress?.isNotEmpty == true
                    ? widget.previewAddress!
                    : 'Koordinat ${AppFormatters.formatCoordinates(pos.latitude, pos.longitude)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: AppColors.scrimInk,
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                widget.previewAddress?.isNotEmpty == true
                    ? AppFormatters.formatCoordinates(
                        pos.latitude,
                        pos.longitude,
                      )
                    : 'Posisi Anda saat ini di peta sekitar',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.scrimInkMuted,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),

        _buildTopOverlayBar(
          context: context,
          hasLivePos: true,
          statusLabel: statusLabel,
          liveDotColor: liveDotColor,
        ),
      ],
    );
  }

  Widget _buildFallbackStage({
    required BuildContext context,
    required bool isDark,
    required bool needsAction,
    required String statusLabel,
    required Color? liveDotColor,
  }) {
    final theme = Theme.of(context);
    final semantic = context.semantic;

    return Stack(
      children: [
        Positioned.fill(child: _buildBayBackdrop(theme, semantic, isDark)),

        // Non-positioned fallback content expands cleanly at 200% font scale (R-03)
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 62, 18, 18),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const BrandSign(size: 38),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  needsAction
                      ? 'Aktifkan GPS untuk pratinjau peta'
                      : 'Siap menandai lokasi parkir',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  needsAction
                      ? 'Tetap bisa mencatat foto pilar dan lantai di basement.'
                      : 'Ketuk tombol lokasi untuk menampilkan peta sekitar.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                ),
                const SizedBox(height: AppSpacing.md),
                FilledButton.tonalIcon(
                  onPressed: widget.isLoadingPreview
                      ? null
                      : widget.onRefreshLocation,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(
                      AppBreakpoints.minTouchTarget,
                      AppBreakpoints.minTouchTarget,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                  ),
                  icon: widget.isLoadingPreview
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.my_location_rounded, size: 18),
                  label: Text(
                    needsAction ? 'Aktifkan Lokasi' : 'Tampilkan Peta Sekitar',
                  ),
                ),
              ],
            ),
          ),
        ),

        _buildTopOverlayBar(
          context: context,
          hasLivePos: false,
          statusLabel: statusLabel,
          liveDotColor: liveDotColor,
        ),
      ],
    );
  }

  Widget _buildBayBackdrop(
    ThemeData theme,
    AppSemanticColors semantic,
    bool isDark,
  ) {
    return DecoratedBox(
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
    );
  }

  Widget _buildTopOverlayBar({
    required BuildContext context,
    required bool hasLivePos,
    required String statusLabel,
    required Color? liveDotColor,
  }) {
    final theme = Theme.of(context);
    final semantic = context.semantic;

    return Positioned(
      top: 10,
      left: 12,
      right: 12,
      child: Row(
        children: [
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: hasLivePos
                    ? AppColors.scrimBadgeBg
                    : theme.colorScheme.surface.withValues(alpha: 0.94),
                borderRadius: AppRadii.brPill,
                border: hasLivePos ? null : Border.all(color: semantic.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.isLoadingPreview)
                    SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: hasLivePos
                            ? AppColors.scrimInk
                            : theme.colorScheme.primary,
                      ),
                    )
                  else if (liveDotColor != null)
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: liveDotColor,
                        shape: BoxShape.circle,
                      ),
                    )
                  else
                    Icon(
                      Icons.local_parking_rounded,
                      size: 14,
                      color: theme.colorScheme.primary,
                    ),
                  const SizedBox(width: 7),
                  Flexible(
                    child: Text(
                      statusLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: hasLivePos
                            ? AppColors.scrimInk
                            : theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Material(
            color: theme.colorScheme.surface.withValues(alpha: 0.94),
            shape: CircleBorder(side: BorderSide(color: semantic.border)),
            child: IconButton(
              onPressed:
                  widget.isLoadingPreview ? null : widget.onRefreshLocation,
              tooltip: 'Perbarui posisi peta sekitar',
              constraints: const BoxConstraints.tightFor(
                width: AppBreakpoints.minTouchTarget,
                height: AppBreakpoints.minTouchTarget,
              ),
              padding: EdgeInsets.zero,
              icon: Icon(
                Icons.my_location_rounded,
                size: 19,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Architectural parking bay stall lines for the offline/fallback stage.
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

    final centerY = size.height * 0.5;
    const dashWidth = 14.0;
    const dashGap = 12.0;
    var startX = 16.0;
    while (startX < size.width - 16) {
      final endX = (startX + dashWidth).clamp(0.0, size.width - 16);
      canvas.drawLine(
        Offset(startX, centerY),
        Offset(endX, centerY),
        lanePaint,
      );
      startX += dashWidth + dashGap;
    }
  }

  @override
  bool shouldRepaint(covariant _ParkingBayPainter oldDelegate) {
    return oldDelegate.lineColor != lineColor ||
        oldDelegate.accentColor != accentColor;
  }
}
