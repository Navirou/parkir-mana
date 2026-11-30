import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:parkir_mana/app/modules/map/nav_map_controller.dart';
import 'package:parkir_mana/app/theme/app_colors.dart';
import 'package:parkir_mana/utils/formatters.dart';

class NavMapView extends GetView<NavMapController> {
  const NavMapView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final session = controller.session;
    final hasFile =
        session.hasPhoto && File(session.photoPath!).existsSync();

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
                                    color: Colors.white,
                                    width: 3,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x40000000),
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
                                color: AppColors.lightPrimary,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2.5,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x4D0F1926),
                                    blurRadius: 10,
                                    offset: Offset(0, 3),
                                  ),
                                ],
                              ),
                              alignment: Alignment.center,
                              child: const Text(
                                'P',
                                style: TextStyle(
                                  color: Colors.white,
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

                // Floating top bar: Back + live tracking / status pill
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                    child: Row(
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
                            final nearby = controller.isNearby;
                            final tracking = controller.isTracking.value;

                            final Color bgColor;
                            final Color fgColor;
                            final IconData icon;
                            final String text;

                            if (err != null) {
                              bgColor = semantic.amberBg;
                              fgColor = semantic.amberInk;
                              icon = Icons.location_off_outlined;
                              text = err;
                            } else if (nearby) {
                              bgColor = semantic.successBg;
                              fgColor = semantic.successInk;
                              icon = Icons.check_circle_outline_rounded;
                              text = 'Kendaraan sudah dekat';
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
                                borderRadius: BorderRadius.circular(999),
                                child: InkWell(
                                  onTap: err != null
                                      ? controller.openLocationOrAppSettings
                                      : null,
                                  borderRadius: BorderRadius.circular(999),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(icon, size: 16, color: fgColor),
                                        const SizedBox(width: 6),
                                        Flexible(
                                          child: Text(
                                            text,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: fgColor,
                                            ),
                                          ),
                                        ),
                                        if (err != null) ...[
                                          const SizedBox(width: 6),
                                          Icon(
                                            Icons.refresh_rounded,
                                            size: 16,
                                            color: fgColor,
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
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
                      const SizedBox(height: 8),
                      _MapControlButton(
                        icon: Icons.add_rounded,
                        tooltip: 'Perbesar peta',
                        onPressed: controller.zoomIn,
                      ),
                      const SizedBox(height: 8),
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

          // Bottom Navigation Panel (FR-10, FR-11)
          Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              border: Border(top: BorderSide(color: semantic.border)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x140F1926),
                  blurRadius: 16,
                  offset: Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: semantic.border,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    Obx(() {
                      final nearby = controller.isNearby;
                      final bearingDeg = controller.bearingDegrees.value ?? 0.0;

                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  controller.formattedDistance,
                                  style: theme.textTheme.headlineMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.5,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Transform.rotate(
                                      angle: bearingDeg * math.pi / 180,
                                      child: Icon(
                                        Icons.navigation_rounded,
                                        size: 16,
                                        color: theme.colorScheme.primary,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        controller.bearingDescription,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: semantic.inkMuted,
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
                                borderRadius: BorderRadius.circular(999),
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
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: semantic.successInk,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else if (controller.locationError.value != null)
                            TextButton.icon(
                              onPressed: controller.startTracking,
                              icon: const Icon(Icons.refresh_rounded, size: 16),
                              label: const Text('Coba lagi'),
                            ),
                        ],
                      );
                    }),

                    const SizedBox(height: 12),

                    // Miniatur foto + catatan (tap ke /photo)
                    Material(
                      color: semantic.surfaceSubtle,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        onTap: hasFile ? controller.openPhotoViewer : null,
                        borderRadius: BorderRadius.circular(14),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: hasFile
                                    ? Hero(
                                        tag: 'parking-photo-${session.id}',
                                        child: Image.file(
                                          File(session.photoPath!),
                                          width: 56,
                                          height: 56,
                                          fit: BoxFit.cover,
                                        ),
                                      )
                                    : Container(
                                        width: 56,
                                        height: 56,
                                        color: semantic.surfaceTonal,
                                        child: Icon(
                                          Icons.no_photography_outlined,
                                          size: 20,
                                          color: semantic.inkMuted,
                                        ),
                                      ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      session.note?.isNotEmpty == true
                                          ? session.note!
                                          : 'Lokasi parkir tersimpan',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                      ),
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
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: semantic.inkMuted,
                                      ),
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

                    const SizedBox(height: 12),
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
