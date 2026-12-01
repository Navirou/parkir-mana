import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:parkir_mana/app/data/models/parking_session.dart';
import 'package:parkir_mana/app/modules/save_parking/save_parking_controller.dart';
import 'package:parkir_mana/app/theme/app_colors.dart';
import 'package:parkir_mana/app/theme/app_tokens.dart';
import 'package:parkir_mana/app/widgets/app_responsive_body.dart';
import 'package:parkir_mana/app/widgets/safe_local_image.dart';
import 'package:parkir_mana/utils/formatters.dart';

class SaveParkingView extends GetView<SaveParkingController> {
  const SaveParkingView({super.key});

  void _showPhotoSourceSheet(BuildContext context) {
    final semantic = context.semantic;
    final theme = Theme.of(context);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.lg)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pilih foto lokasi parkir',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                _SheetOptionTile(
                  icon: Icons.camera_alt_rounded,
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
                  icon: Icons.photo_library_rounded,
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

  Future<void> _openEndTimePicker(BuildContext context) async {
    final initialTarget = DateTime.now().add(
      Duration(minutes: controller.customMinutes.value),
    );
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initialTarget),
      initialEntryMode: TimePickerEntryMode.dial,
      helpText: 'Pilih jam selesai parkir',
      cancelText: 'Batal',
      confirmText: 'Terapkan',
      builder: (ctx, child) {
        return MediaQuery(
          data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );
    if (picked != null) {
      controller.applyTargetEndTime(picked);
    }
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
            child: AppResponsiveBody(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                children: [
                  // 1. Compact GPS Coordinates Strip
                  Obx(
                    () => Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: semantic.primaryTint,
                                borderRadius: AppRadii.brSm,
                              ),
                              child: Icon(
                                Icons.my_location_rounded,
                                size: 20,
                                color: semantic.primaryTintInk,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppFormatters.formatCoordinates(
                                      controller.latitude.value,
                                      controller.longitude.value,
                                    ),
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    controller.hasLiveGps.value
                                        ? 'Koordinat GPS terkunci'
                                        : 'Koordinat cadangan. Ketuk muat ulang untuk kunci GPS.',
                                    style: theme.textTheme.bodySmall,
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
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.refresh_rounded, size: 20),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // 2. Quick-fill presets inside balanced row / responsive stack
                  const SectionSignageHeader(title: 'Isi cepat'),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Ketuk sekali untuk mengisi skema tarif, durasi, dan catatan.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 10),
                  Obx(() {
                    final selectedPreset = controller.selectedQuickPreset.value;
                    final scaledBody = MediaQuery.textScalerOf(context).scale(14);
                    return LayoutBuilder(
                      builder: (context, constraints) {
                        final stacked =
                            constraints.maxWidth < 290 || scaledBody >= 22;
                        final tiles = [
                          _QuickPresetCard(
                            icon: Icons.schedule_rounded,
                            label: 'Mampir (30 mnt)',
                            subtitle: 'Per jam',
                            isSelected:
                                selectedPreset == QuickParkingPreset.mampir,
                            onTap: () => controller
                                .applyQuickPreset(QuickParkingPreset.mampir),
                          ),
                          _QuickPresetCard(
                            icon: Icons.layers_rounded,
                            label: 'Basement',
                            subtitle: 'Tanpa timer',
                            isSelected:
                                selectedPreset == QuickParkingPreset.basement,
                            onTap: () => controller
                                .applyQuickPreset(QuickParkingPreset.basement),
                          ),
                          _QuickPresetCard(
                            icon: Icons.confirmation_number_rounded,
                            label: 'Konser / Event',
                            subtitle: 'Tarif flat',
                            isSelected:
                                selectedPreset == QuickParkingPreset.event,
                            onTap: () => controller
                                .applyQuickPreset(QuickParkingPreset.event),
                          ),
                        ];

                        if (stacked) {
                          return Column(
                            children: [
                              for (var i = 0; i < tiles.length; i++) ...[
                                if (i > 0) const SizedBox(height: 8),
                                SizedBox(
                                  width: double.infinity,
                                  child: tiles[i],
                                ),
                              ],
                            ],
                          );
                        }

                        return IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var i = 0; i < tiles.length; i++) ...[
                                if (i > 0) const SizedBox(width: 8),
                                Expanded(child: tiles[i]),
                              ],
                            ],
                          ),
                        );
                      },
                    );
                  }),

                  const SizedBox(height: AppSpacing.lg),

                  // 3. Photo Picker Section (FR-02)
                  const SectionSignageHeader(title: 'Foto tempat parkir'),
                  const SizedBox(height: 10),
                  Obx(() {
                    final path = controller.photoPath.value;
                    if (path == null) {
                      return Semantics(
                        button: true,
                        label:
                            'Pilih foto tempat parkir dari kamera atau galeri',
                        child: Card(
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => _showPhotoSourceSheet(context),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 20,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      color: semantic.primaryTint,
                                      borderRadius: AppRadii.brSm,
                                    ),
                                    child: Icon(
                                      Icons.camera_alt_rounded,
                                      color: semantic.primaryTintInk,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Ambil foto pilar atau blok',
                                          style: theme.textTheme.titleSmall,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Dari kamera atau galeri. Boleh dilewati.',
                                          style: theme.textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    color: semantic.inkMuted,
                                  ),
                                ],
                              ),
                            ),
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
                            child: SafeLocalImage(
                              path: path,
                              semanticLabel: 'Pratinjau foto tempat parkir',
                              width: double.infinity,
                              fallbackIconSize: 32,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Foto siap disimpan di perangkat',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      _showPhotoSourceSheet(context),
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

                  const SizedBox(height: AppSpacing.lg),

                  // 4. Grouped Vehicle & Pricing Card
                  const SectionSignageHeader(title: 'Kendaraan dan tarif'),
                  const SizedBox(height: 10),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Obx(() {
                        final isMotor = controller.vehicleType.value == 'motor';
                        final isFlat = controller.pricingMode.value ==
                            ParkingSession.pricingFlat;
                        final firstRate =
                            controller.firstHourRateForSelectedVehicle;
                        final nextRate =
                            controller.nextHourRateForSelectedVehicle;
                        final rateHint = isFlat
                            ? 'Tarif pasti ${AppFormatters.formatRupiah(controller.flatRateForSelectedVehicle)} sekali parkir (berapa pun durasinya).'
                            : nextRate <= 0
                                ? 'Tarif ${AppFormatters.formatRupiah(firstRate)} jam pertama, tanpa biaya tambahan per jam.'
                                : 'Tarif ${AppFormatters.formatRupiah(firstRate)} jam pertama, +${AppFormatters.formatRupiah(nextRate)}/jam berikutnya.';

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Jenis kendaraan',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: semantic.inkMuted,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _SymmetricSegmentPair(
                              left: _SegmentOption(
                                icon: Icons.two_wheeler_rounded,
                                label: 'Motor',
                                selected: isMotor,
                                onTap: () => controller.selectVehicle('motor'),
                              ),
                              right: _SegmentOption(
                                icon: Icons.directions_car_rounded,
                                label: 'Mobil',
                                selected: !isMotor,
                                onTap: () => controller.selectVehicle('mobil'),
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 14),
                              child: Divider(),
                            ),
                            Text(
                              'Skema tarif parkir',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: semantic.inkMuted,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _SymmetricSegmentPair(
                              left: _SegmentOption(
                                icon: Icons.store_mall_directory_rounded,
                                label: 'Per Jam',
                                subtitle: 'Mall / Gedung',
                                selected: !isFlat,
                                onTap: () => controller.selectPricingMode(
                                  ParkingSession.pricingProgressive,
                                ),
                              ),
                              right: _SegmentOption(
                                icon: Icons.confirmation_number_rounded,
                                label: 'Flat Event',
                                subtitle: 'Konser / Lapangan',
                                selected: isFlat,
                                onTap: () => controller.selectPricingMode(
                                  ParkingSession.pricingFlat,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: semantic.surfaceSubtle,
                                borderRadius: AppRadii.brSm,
                              ),
                              child: Text(
                                rateHint,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurface,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        );
                      }),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // 5. Grouped Parking Note Card
                  const SectionSignageHeader(
                    title: 'Catatan lantai atau patokan',
                  ),
                  const SizedBox(height: 10),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextField(
                            controller: controller.noteController,
                            maxLength: 80,
                            textInputAction: TextInputAction.done,
                            decoration: const InputDecoration(
                              labelText: 'Catatan lokasi parkir',
                              hintText:
                                  'Lantai P3, dekat Pilar D12 atau lift utara',
                              counterText: '',
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: SaveParkingController.quickNoteSuggestions
                                .map(
                                  (tag) => ActionChip(
                                    label: Text(tag),
                                    onPressed: () =>
                                        controller.applyQuickNote(tag),
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // 6. Grouped Duration & Digital Clock Picker Card
                  const SectionSignageHeader(title: 'Durasi dan pengingat'),
                  const SizedBox(height: 10),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Obx(() {
                        final selectedDur = controller.selectedDuration.value;
                        final isCustom = selectedDur ==
                            SaveParkingController.customDurationCode;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _DurationGrid(
                              selectedDuration: selectedDur,
                              onSelect: controller.selectDuration,
                            ),
                            if (isCustom) ...[
                              const SizedBox(height: 14),
                              _CustomClockDurationPanel(
                                hours: controller.customHours,
                                minutes: controller.customRemainingMinutes,
                                formattedDuration:
                                    controller.formattedCustomDuration,
                                endClockText:
                                    controller.estimatedEndClockText(),
                                errorText:
                                    controller.customDurationError.value,
                                canDecreaseHour: controller.customMinutes.value >
                                    SaveParkingController.minCustomMinutes,
                                canIncreaseHour: controller.customMinutes.value <
                                    SaveParkingController.maxCustomMinutes,
                                canDecreaseMinute:
                                    controller.customMinutes.value >
                                        SaveParkingController.minCustomMinutes,
                                canIncreaseMinute:
                                    controller.customMinutes.value <
                                        SaveParkingController.maxCustomMinutes,
                                onAdjustHour: controller.adjustCustomHours,
                                onAdjustMinute: controller.adjustCustomMinutes,
                                onPickClockTime: () =>
                                    _openEndTimePicker(context),
                              ),
                            ],
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: semantic.surfaceSubtle,
                                borderRadius: AppRadii.brSm,
                                border: Border.all(color: semantic.border),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.notifications_active_rounded,
                                    size: 18,
                                    color: theme.colorScheme.primary,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      controller.notificationPreviewText,
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        fontSize: 13,
                                        height: 1.45,
                                        color: theme.colorScheme.onSurface,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      }),
                    ),
                  ),
                ],
              ),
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
              child: AppResponsiveBody(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Obx(
                    () => SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: controller.isSaving.value
                            ? null
                            : controller.submitParking,
                        child: controller.isSaving.value
                            ? SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.4,
                                  color: theme.colorScheme.onPrimary,
                                ),
                              )
                            : const Text('Simpan Parkir'),
                      ),
                    ),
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

class _QuickPresetCard extends StatelessWidget {
  const _QuickPresetCard({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;

    return Semantics(
      button: true,
      selected: isSelected,
      label: 'Isi cepat $label, $subtitle',
      child: Material(
        color: isSelected ? semantic.primaryTint : theme.colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.brMd,
          side: BorderSide(
            color: isSelected ? theme.colorScheme.primary : semantic.border,
            width: isSelected ? 1.6 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppBreakpoints.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? theme.colorScheme.primary
                          : semantic.surfaceTonal,
                      borderRadius: AppRadii.brXs,
                    ),
                    child: Icon(
                      icon,
                      size: 17,
                      color: isSelected
                          ? theme.colorScheme.onPrimary
                          : semantic.primaryTintInk,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? semantic.primaryTintInk
                          : theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SegmentOption {
  const _SegmentOption({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.subtitle,
  });

  final IconData icon;
  final String label;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;
}

class _SymmetricSegmentPair extends StatelessWidget {
  const _SymmetricSegmentPair({
    required this.left,
    required this.right,
  });

  final _SegmentOption left;
  final _SegmentOption right;

  @override
  Widget build(BuildContext context) {
    final scaledBody = MediaQuery.textScalerOf(context).scale(14);
    return LayoutBuilder(
      builder: (context, constraints) {
        final stacked = constraints.maxWidth < 240 || scaledBody >= 22;
        if (stacked) {
          return Column(
            children: [
              _SegmentTile(option: left),
              const SizedBox(height: 8),
              _SegmentTile(option: right),
            ],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _SegmentTile(option: left)),
              const SizedBox(width: 8),
              Expanded(child: _SegmentTile(option: right)),
            ],
          ),
        );
      },
    );
  }
}

class _SegmentTile extends StatelessWidget {
  const _SegmentTile({required this.option});

  final _SegmentOption option;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final selected = option.selected;

    return Semantics(
      button: true,
      selected: selected,
      label: option.subtitle != null
          ? '${option.label}, ${option.subtitle}'
          : option.label,
      child: Material(
        color: selected ? semantic.primaryTint : semantic.surfaceSubtle,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.brSm,
          side: BorderSide(
            color: selected ? theme.colorScheme.primary : semantic.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: option.onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppBreakpoints.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                mainAxisAlignment: option.subtitle == null
                    ? MainAxisAlignment.center
                    : MainAxisAlignment.start,
                children: [
                  Icon(
                    option.icon,
                    size: 19,
                    color:
                        selected ? semantic.primaryTintInk : semantic.inkMuted,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          option.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontSize: 13,
                            fontWeight:
                                selected ? FontWeight.w800 : FontWeight.w600,
                            color: selected
                                ? semantic.primaryTintInk
                                : theme.colorScheme.onSurface,
                          ),
                        ),
                        if (option.subtitle != null)
                          Text(
                            option.subtitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 11,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DurationGrid extends StatelessWidget {
  const _DurationGrid({
    required this.selectedDuration,
    required this.onSelect,
  });

  final int selectedDuration;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final scaledBody = MediaQuery.textScalerOf(context).scale(14);
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 250 || scaledBody >= 22;

        Widget durBtn({
          required String label,
          required int code,
          IconData? icon,
        }) {
          final theme = Theme.of(context);
          final semantic = context.semantic;
          final isSelected = selectedDuration == code;

          return Semantics(
            button: true,
            selected: isSelected,
            label: 'Durasi parkir $label',
            child: Material(
              color: isSelected
                  ? theme.colorScheme.primary
                  : semantic.surfaceSubtle,
              shape: RoundedRectangleBorder(
                borderRadius: AppRadii.brSm,
                side: BorderSide(
                  color:
                      isSelected ? theme.colorScheme.primary : semantic.border,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onSelect(code),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppBreakpoints.minTouchTarget,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize:
                          compact ? MainAxisSize.min : MainAxisSize.max,
                      children: [
                        if (icon != null) ...[
                          Icon(
                            icon,
                            size: 16,
                            color: isSelected
                                ? theme.colorScheme.onPrimary
                                : semantic.primaryTintInk,
                          ),
                          const SizedBox(width: 6),
                        ],
                        Flexible(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontSize: 13,
                              fontWeight: isSelected
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: isSelected
                                  ? theme.colorScheme.onPrimary
                                  : theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }

        if (compact) {
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              durBtn(label: '30 menit', code: 30),
              durBtn(label: '1 jam', code: 60),
              durBtn(label: '2 jam', code: 120),
              durBtn(
                label: 'Kustom',
                code: SaveParkingController.customDurationCode,
                icon: Icons.access_time_rounded,
              ),
              durBtn(label: 'Tanpa timer', code: 0),
            ],
          );
        }

        return Column(
          children: [
            Row(
              children: [
                Expanded(child: durBtn(label: '30 menit', code: 30)),
                const SizedBox(width: 8),
                Expanded(child: durBtn(label: '1 jam', code: 60)),
                const SizedBox(width: 8),
                Expanded(child: durBtn(label: '2 jam', code: 120)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: durBtn(
                    label: 'Kustom',
                    code: SaveParkingController.customDurationCode,
                    icon: Icons.access_time_rounded,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(child: durBtn(label: 'Tanpa timer', code: 0)),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _CustomClockDurationPanel extends StatelessWidget {
  const _CustomClockDurationPanel({
    required this.hours,
    required this.minutes,
    required this.formattedDuration,
    required this.endClockText,
    required this.errorText,
    required this.canDecreaseHour,
    required this.canIncreaseHour,
    required this.canDecreaseMinute,
    required this.canIncreaseMinute,
    required this.onAdjustHour,
    required this.onAdjustMinute,
    required this.onPickClockTime,
  });

  final int hours;
  final int minutes;
  final String formattedDuration;
  final String endClockText;
  final String? errorText;
  final bool canDecreaseHour;
  final bool canIncreaseHour;
  final bool canDecreaseMinute;
  final bool canIncreaseMinute;
  final ValueChanged<int> onAdjustHour;
  final ValueChanged<int> onAdjustMinute;
  final VoidCallback onPickClockTime;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final hh = hours.toString().padLeft(2, '0');
    final mm = minutes.toString().padLeft(2, '0');
    final scaledBody = MediaQuery.textScalerOf(context).scale(14);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: semantic.surfaceSubtle,
        borderRadius: AppRadii.brMd,
        border: Border.all(
          color: errorText != null ? theme.colorScheme.error : semantic.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Atur durasi jam & menit',
                style: theme.textTheme.labelLarge,
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: semantic.primaryTint,
                  borderRadius: AppRadii.brPill,
                ),
                child: Text(
                  'Selesai $endClockText',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: semantic.primaryTintInk,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final stacked = constraints.maxWidth < 250 || scaledBody >= 22;
              final hourBox = _DigitalClockUnit(
                valueText: hh,
                unitLabel: 'Jam',
                decreaseTooltip: 'Kurangi 1 jam',
                increaseTooltip: 'Tambah 1 jam',
                canDecrease: canDecreaseHour,
                canIncrease: canIncreaseHour,
                onDecrease: () => onAdjustHour(-1),
                onIncrease: () => onAdjustHour(1),
              );
              final minuteBox = _DigitalClockUnit(
                valueText: mm,
                unitLabel: 'Menit',
                decreaseTooltip: 'Kurangi 5 menit',
                increaseTooltip: 'Tambah 5 menit',
                canDecrease: canDecreaseMinute,
                canIncrease: canIncreaseMinute,
                onDecrease: () => onAdjustMinute(-5),
                onIncrease: () => onAdjustMinute(5),
              );

              if (stacked) {
                return Column(
                  children: [
                    hourBox,
                    const SizedBox(height: 8),
                    minuteBox,
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: hourBox),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      ':',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: semantic.inkMuted,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  Expanded(child: minuteBox),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.tonalIcon(
              onPressed: onPickClockTime,
              icon: const Icon(Icons.access_time_filled_rounded, size: 18),
              label: const Text('Pilih Jam Selesai'),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Total $formattedDuration (rentang 5 menit sampai 12 jam)',
            style: theme.textTheme.bodySmall?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (errorText != null) ...[
            const SizedBox(height: 6),
            Text(
              errorText!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DigitalClockUnit extends StatelessWidget {
  const _DigitalClockUnit({
    required this.valueText,
    required this.unitLabel,
    required this.decreaseTooltip,
    required this.increaseTooltip,
    required this.canDecrease,
    required this.canIncrease,
    required this.onDecrease,
    required this.onIncrease,
  });

  final String valueText;
  final String unitLabel;
  final String decreaseTooltip;
  final String increaseTooltip;
  final bool canDecrease;
  final bool canIncrease;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: AppRadii.brSm,
        border: Border.all(color: semantic.border),
      ),
      child: Column(
        children: [
          Text(
            unitLabel,
            style: theme.textTheme.labelSmall?.copyWith(
              color: semantic.inkMuted,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: canDecrease ? onDecrease : null,
                tooltip: decreaseTooltip,
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.remove_circle_outline_rounded, size: 22),
              ),
              Flexible(
                child: Text(
                  valueText,
                  maxLines: 1,
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: semantic.primaryTintInk,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              IconButton(
                onPressed: canIncrease ? onIncrease : null,
                tooltip: increaseTooltip,
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.add_circle_outline_rounded, size: 22),
              ),
            ],
          ),
        ],
      ),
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
    final theme = Theme.of(context);
    return Material(
      color: bgColor,
      borderRadius: AppRadii.brSm,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.brSm,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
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
                    Text(title, style: theme.textTheme.titleSmall),
                    const SizedBox(height: 2),
                    Text(subtitle, style: theme.textTheme.bodySmall),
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
