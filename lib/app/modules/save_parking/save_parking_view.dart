import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:parkir_mana/app/modules/save_parking/save_parking_controller.dart';
import 'package:parkir_mana/app/theme/app_colors.dart';
import 'package:parkir_mana/utils/formatters.dart';

class SaveParkingView extends GetView<SaveParkingController> {
  const SaveParkingView({super.key});

  void _showPhotoSourceSheet(BuildContext context) {
    final semantic = context.semantic;
    final theme = Theme.of(context);

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pilih foto lokasi parkir',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                _SheetOptionTile(
                  icon: Icons.camera_alt_outlined,
                  title: 'Ambil dengan Kamera',
                  subtitle: 'Potret pilar, blok, atau patokan sekitar',
                  bgColor: semantic.surfaceSubtle,
                  iconBgColor: semantic.primaryTint,
                  iconColor: semantic.primaryTintInk,
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    controller.pickPhoto(ImageSource.camera);
                  },
                ),
                const SizedBox(height: 10),
                _SheetOptionTile(
                  icon: Icons.photo_library_outlined,
                  title: 'Pilih dari Galeri',
                  subtitle: 'Gunakan foto yang sudah tersimpan di perangkat',
                  bgColor: semantic.surfaceSubtle,
                  iconBgColor: semantic.primaryTint,
                  iconColor: semantic.primaryTintInk,
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    controller.pickPhoto(ImageSource.gallery);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Simpan Lokasi Parkir'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              children: [
                // GPS Coordinates Strip
                Obx(
                  () => Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: semantic.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: semantic.primaryTint,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.my_location_rounded,
                            size: 19,
                            color: semantic.primaryTintInk,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppFormatters.formatCoordinates(
                                  controller.latitude.value,
                                  controller.longitude.value,
                                ),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                controller.hasLiveGps.value
                                    ? 'Koordinat GPS terkunci'
                                    : 'Koordinat cadangan — ketuk muat ulang untuk kunci GPS',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: semantic.inkMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: controller.isRefreshingGps.value
                              ? null
                              : controller.refreshGpsLocation,
                          tooltip: 'Ambil ulang koordinat GPS',
                          icon: controller.isRefreshingGps.value
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.refresh_rounded, size: 20),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Photo Picker Section (FR-02)
                Text(
                  'Foto tempat parkir',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Obx(() {
                  final path = controller.photoPath.value;
                  if (path == null) {
                    return InkWell(
                      onTap: () => _showPhotoSourceSheet(context),
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 28,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: theme.colorScheme.outline,
                            width: 1.2,
                          ),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: semantic.primaryTint,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.camera_alt_outlined,
                                color: semantic.primaryTintInk,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Ambil foto pilar, blok, atau patokan',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Pilih dari kamera atau galeri. Boleh dilewati.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                color: semantic.inkMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        AspectRatio(
                          aspectRatio: 16 / 10,
                          child: Image.file(
                            File(path),
                            fit: BoxFit.cover,
                            width: double.infinity,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Kompresi lokal ≤ 1080px (70%)',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: semantic.inkMuted,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () => _showPhotoSourceSheet(context),
                                child: const Text('Ganti'),
                              ),
                              TextButton(
                                onPressed: controller.removePhoto,
                                style: TextButton.styleFrom(
                                  foregroundColor: theme.colorScheme.error,
                                ),
                                child: const Text('Hapus'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }),

                const SizedBox(height: 20),

                // Vehicle Type Section (FR-04)
                Text(
                  'Jenis kendaraan',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Obx(
                  () => Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        avatar: Icon(
                          Icons.two_wheeler_rounded,
                          size: 18,
                          color: controller.vehicleType.value == 'motor'
                              ? semantic.primaryTintInk
                              : semantic.inkMuted,
                        ),
                        label: const Text('Motor'),
                        selected: controller.vehicleType.value == 'motor',
                        onSelected: (_) => controller.selectVehicle('motor'),
                      ),
                      ChoiceChip(
                        avatar: Icon(
                          Icons.directions_car_outlined,
                          size: 18,
                          color: controller.vehicleType.value == 'mobil'
                              ? semantic.primaryTintInk
                              : semantic.inkMuted,
                        ),
                        label: const Text('Mobil'),
                        selected: controller.vehicleType.value == 'mobil',
                        onSelected: (_) => controller.selectVehicle('mobil'),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Parking Note & Quick Chips (FR-04)
                Text(
                  'Catatan lantai atau patokan',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: controller.noteController,
                  maxLength: 80,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    hintText: 'Mis. Lantai P3, dekat Pilar D12 atau lift utara',
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: SaveParkingController.quickNoteSuggestions
                      .map(
                        (tag) => ActionChip(
                          label: Text(tag),
                          onPressed: () => controller.applyQuickNote(tag),
                        ),
                      )
                      .toList(),
                ),

                const SizedBox(height: 20),

                // Duration ChoiceChips (FR-05)
                Text(
                  'Durasi parkir',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Obx(
                  () => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _durationChip('30 menit', 30),
                          _durationChip('1 jam', 60),
                          _durationChip('2 jam', 120),
                          _durationChip(
                            'Kustom',
                            SaveParkingController.customDurationCode,
                          ),
                          _durationChip('Tanpa timer', 0),
                        ],
                      ),
                      if (controller.selectedDuration.value ==
                          SaveParkingController.customDurationCode) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            SizedBox(
                              width: 120,
                              child: TextField(
                                controller: controller.customDurationController,
                                keyboardType: TextInputType.number,
                                onChanged: controller.updateCustomMinutes,
                                decoration: const InputDecoration(
                                  hintText: '90',
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'menit (5–720)',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: semantic.inkMuted,
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: semantic.surfaceSubtle,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: semantic.border),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.notifications_active_outlined,
                              size: 19,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                controller.notificationPreviewText,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: semantic.inkMuted,
                                  height: 1.45,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Sticky Bottom Submit Bar
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              border: Border(top: BorderSide(color: semantic.border)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Obx(
                  () => FilledButton(
                    onPressed:
                        controller.isSaving.value ? null : controller.submitParking,
                    child: controller.isSaving.value
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2.4),
                          )
                        : const Text('Simpan Parkir'),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _durationChip(String label, int code) {
    return ChoiceChip(
      label: Text(label),
      selected: controller.selectedDuration.value == code,
      onSelected: (_) => controller.selectDuration(code),
    );
  }
}

class _SheetOptionTile extends StatelessWidget {
  const _SheetOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.bgColor,
    required this.iconBgColor,
    required this.iconColor,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color bgColor;
  final Color iconBgColor;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semantic;
    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 20, color: iconColor),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 12, color: semantic.inkMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
