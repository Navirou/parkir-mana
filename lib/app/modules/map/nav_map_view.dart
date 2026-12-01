import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:parkir_mana/app/modules/map/nav_map_controller.dart';
import 'package:parkir_mana/app/theme/app_colors.dart';
import 'package:parkir_mana/app/theme/app_tokens.dart';
import 'package:parkir_mana/app/widgets/app_responsive_body.dart';
import 'package:parkir_mana/app/widgets/safe_local_image.dart';
import 'package:parkir_mana/utils/formatters.dart';

class NavMapView extends GetView<NavMapController> {
  const NavMapView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final isDark = theme.brightness == Brightness.dark;
    final session = controller.session;
    final hasFile =
        session.hasPhoto && File(session.photoPath!).existsSync();
    final noteLabel = session.note?.isNotEmpty == true
        ? session.note!
        : 'Lokasi parkir tersimpan';

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                Obx(() {
                  final user = controller.userPosition.value;
                  final vehicle = controller.vehicleLatLng;

                  return FlutterMap(
                    mapController: controller.mapController,
                    options: MapOptions(
                      initialCenter: vehicle,
                      initialZoom: 17.5,
                      minZoom: 3,
                      maxZoom: 19,
                      onPositionChanged: (camera, _) {
                        controller.currentZoom.value = camera.zoom;
                      },
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.parkirmana.parkir_mana',
                        errorTileCallback: (_, _, _) =>
                            controller.markTileError(),
                        tileBuilder: isDark
                            ? (_, tileWidget, _) => ColorFiltered(
                                  colorFilter: AppColors.darkMapTileFilter,
                                  child: tileWidget,
                                )
                            : null,
                      ),
                      if (user != null)
                        PolylineLayer(
                          polylines: [
                            Polyline(
                              points: [user, vehicle],
                              strokeWidth: 4,
                              color: theme.colorScheme.primary,
                              pattern: StrokePattern.dashed(
                                segments: const [10, 7],
                              ),
                            ),
                          ],
                        ),
                      MarkerLayer(
                        markers: [
                          if (user != null)
                            Marker(
                              point: user,
                              width: 28,
                              height: 28,
                              child: Container(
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
                          Marker(
                            point: vehicle,
                            width: 42,
                            height: 42,
                            child: Container(
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary,
                                borderRadius: AppRadii.brSm,
                                border: Border.all(
                                  color: AppColors.mapMarkerBorder,
                                  width: 2.5,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: AppColors.mapMarkerShadow,
                                    blurRadius: 10,
                                    offset: Offset(0, 3),
                                  ),
                                ],
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                'P',
                                style: TextStyle(
                                  color: theme.colorScheme.onPrimary,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                }),

                // Floating top bar: Back + GPS tracking / offline notice (no duplicate nearby badge: R-09)
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Material(
                              color: theme.colorScheme.surface,
                              shape: const CircleBorder(),
                              elevation: 2,
                              child: IconButton(
                                onPressed: Get.back,
                                tooltip: 'Kembali',
                                icon: const Icon(Icons.arrow_back_rounded),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Obx(() {
                                final err = controller.locationError.value;
                                final tracking = controller.isTracking.value;

                                final Color bgColor;
                                final Color fgColor;
                                final IconData icon;
                                final String text;

                                if (err != null) {
                                  bgColor = semantic.amberBg;
                                  fgColor = semantic.amberInk;
                                  icon = Icons.location_off_rounded;
                                  text = err;
                                } else {
                                  bgColor = theme.colorScheme.surface;
                                  fgColor = theme.colorScheme.onSurface;
                                  icon = Icons.my_location_rounded;
                                  text = tracking
                                      ? 'Pelacakan aktif (per 5 m)'
                                      : 'Menunggu sinyal GPS...';
                                }

                                return Align(
                                  alignment: Alignment.centerLeft,
                                  child: Material(
                                    color: bgColor,
                                    elevation: 2,
                                    borderRadius: AppRadii.brPill,
                                    child: InkWell(
                                      onTap: err != null
                                          ? controller.openLocationOrAppSettings
                                          : null,
                                      borderRadius: AppRadii.brPill,
                                      child: ConstrainedBox(
                                        constraints: BoxConstraints(
                                          minHeight: err != null
                                              ? AppBreakpoints.minTouchTarget
                                              : 36,
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 8,
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                icon,
                                                size: 16,
                                                color: fgColor,
                                              ),
                                              const SizedBox(width: 6),
                                              Flexible(
                                                child: Text(
                                                  text,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: theme
                                                      .textTheme.labelMedium
                                                      ?.copyWith(
                                                    color: fgColor,
                                                  ),
                                                ),
                                              ),
                                              if (err != null) ...[
                                                const SizedBox(width: 6),
                                                Icon(
                                                  Icons.settings_rounded,
                                                  size: 16,
                                                  color: fgColor,
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ],
                        ),
                        Obx(() {
                          if (!controller.hasTileError.value) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: semantic.amberBg,
                                borderRadius: AppRadii.brSm,
                                border: Border.all(color: semantic.amberBorder),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.wifi_off_rounded,
                                    size: 16,
                                    color: semantic.amberInk,
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Flexible(
                                    child: Text(
                                      'Peta offline. Ikuti jarak, arah kompas, dan foto patokan di bawah.',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                        color: semantic.amberInk,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),

                // Zoom & recenter controls
                Positioned(
                  right: 12,
                  bottom: 16,
                  child: Column(
                    children: [
                      _MapControlButton(
                        icon: Icons.my_location_rounded,
                        tooltip: 'Pusatkan posisi',
                        onPressed: controller.recenterMarkers,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _MapControlButton(
                        icon: Icons.add_rounded,
                        tooltip: 'Perbesar peta',
                        onPressed: controller.zoomIn,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _MapControlButton(
                        icon: Icons.remove_rounded,
                        tooltip: 'Perkecil peta',
                        onPressed: controller.zoomOut,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Static Bottom Navigation Panel (no fake drag handle: R-26)
          Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppRadii.lg),
              ),
              border: Border(top: BorderSide(color: semantic.border)),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.mapPanelShadow,
                  blurRadius: 16,
                  offset: Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: AppResponsiveBody(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Obx(() {
                        final nearby = controller.isNearby;
                        final bearingDeg = controller.bearingDegrees.value;
                        final hasError = controller.locationError.value != null;

                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    controller.formattedDistance,
                                    style:
                                        theme.textTheme.headlineMedium?.copyWith(
                                      color: hasError
                                          ? semantic.amberInk
                                          : theme.colorScheme.onSurface,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Row(
                                    children: [
                                      if (hasError)
                                        Icon(
                                          Icons.location_off_rounded,
                                          size: 16,
                                          color: semantic.amberInk,
                                        )
                                      else if (bearingDeg != null)
                                        Transform.rotate(
                                          angle: bearingDeg * math.pi / 180,
                                          child: Icon(
                                            Icons.navigation_rounded,
                                            size: 16,
                                            color: theme.colorScheme.primary,
                                          ),
                                        )
                                      else
                                        SizedBox(
                                          width: 14,
                                          height: 14,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: theme.colorScheme.primary,
                                          ),
                                        ),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          controller.bearingDescription,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            if (nearby)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: semantic.successBg,
                                  borderRadius: AppRadii.brPill,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.check_rounded,
                                      size: 16,
                                      color: semantic.successInk,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      'Kendaraan sudah dekat',
                                      style: theme.textTheme.labelMedium
                                          ?.copyWith(
                                        color: semantic.successInk,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            else if (hasError)
                              TextButton.icon(
                                onPressed: controller.startTracking,
                                icon:
                                    const Icon(Icons.refresh_rounded, size: 17),
                                label: const Text('Coba lagi'),
                              ),
                          ],
                        );
                      }),

                      const SizedBox(height: AppSpacing.md),

                      // Miniatur foto + catatan (tap ke /photo)
                      Semantics(
                        button: hasFile,
                        label: hasFile
                            ? 'Buka foto penuh untuk $noteLabel'
                            : 'Catatan parkir $noteLabel tanpa foto',
                        child: Material(
                          color: semantic.surfaceSubtle,
                          borderRadius: AppRadii.brSm,
                          child: InkWell(
                            onTap: hasFile ? controller.openPhotoViewer : null,
                            borderRadius: AppRadii.brSm,
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: AppRadii.brXs,
                                    child: hasFile
                                        ? Hero(
                                            tag: 'parking-photo-${session.id}',
                                            child: SafeLocalImage(
                                              path: session.photoPath!,
                                              semanticLabel:
                                                  'Foto patokan $noteLabel',
                                              width: 56,
                                              height: 56,
                                              fallbackIconSize: 20,
                                            ),
                                          )
                                        : Container(
                                            width: 56,
                                            height: 56,
                                            color: semantic.surfaceTonal,
                                            child: Icon(
                                              Icons.no_photography_rounded,
                                              size: 20,
                                              color: semantic.inkMuted,
                                            ),
                                          ),
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          noteLabel,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.titleSmall,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          session.address?.isNotEmpty == true
                                              ? session.address!
                                              : AppFormatters.formatCoordinates(
                                                  session.latitude,
                                                  session.longitude,
                                                ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (hasFile)
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      color: semantic.inkMuted,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: AppSpacing.md),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: controller.finishParkingFromMap,
                          icon: const Icon(Icons.check_rounded, size: 18),
                          label: const Text('Sudah Ambil Kendaraan'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapControlButton extends StatelessWidget {
  const _MapControlButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      shape: const CircleBorder(),
      elevation: 2,
      child: IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        icon: Icon(icon, size: 20),
      ),
    );
  }
}
