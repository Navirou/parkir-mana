import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:parkir_mana/app/data/models/parking_session.dart';
import 'package:parkir_mana/app/modules/history/history_view.dart';
import 'package:parkir_mana/app/modules/home/home_controller.dart';
import 'package:parkir_mana/app/modules/profile/profile_view.dart';
import 'package:parkir_mana/app/modules/save_parking/save_parking_controller.dart';
import 'package:parkir_mana/app/theme/app_colors.dart';
import 'package:parkir_mana/app/theme/app_tokens.dart';
import 'package:parkir_mana/app/widgets/app_responsive_body.dart';
import 'package:parkir_mana/app/widgets/brand_sign.dart';
import 'package:parkir_mana/app/widgets/mini_live_parking_card.dart';
import 'package:parkir_mana/app/widgets/parking_card.dart';
import 'package:parkir_mana/app/widgets/safe_local_image.dart';
import 'package:parkir_mana/app/widgets/weather_chip.dart';
import 'package:parkir_mana/utils/formatters.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  void _showExtendSheet(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.lg)),
      ),
      builder: (sheetCtx) {
        Widget optionTile(int minutes, String title, String subtitle) {
          return Material(
            color: semantic.surfaceSubtle,
            borderRadius: AppRadii.brSm,
            child: InkWell(
              borderRadius: AppRadii.brSm,
              onTap: () {
                Navigator.of(sheetCtx).pop();
                controller.extendParking(minutes);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: semantic.primaryTint,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '+$minutes',
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: semantic.primaryTintInk,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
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

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Perpanjang waktu parkir',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Sisa waktu dan jadwal pengingat akan diperbarui otomatis.',
                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 13),
                ),
                const SizedBox(height: 14),
                optionTile(
                  15,
                  'Tambah 15 menit',
                  'Cocok untuk antre kasir atau berjalan ke parkiran',
                ),
                const SizedBox(height: 10),
                optionTile(
                  30,
                  'Tambah 30 menit',
                  'Perpanjangan standar belanja singkat',
                ),
                const SizedBox(height: 10),
                optionTile(
                  60,
                  'Tambah 1 jam',
                  'Perpanjangan waktu parkir lebih leluasa',
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showEditSessionSheet(BuildContext context, ParkingSession session) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.lg)),
      ),
      builder: (_) => _EditSessionSheet(
        session: session,
        onPickPhoto: controller.pickReplacementPhoto,
        onSave: (note, draftPhotoPath, removePhoto) {
          controller.updateActiveSession(
            note: note,
            newPhotoSourcePath: draftPhotoPath,
            removePhoto: removePhoto,
          );
        },
      ),
    );
  }

  void _confirmFinishParking(BuildContext context) {
    Get.dialog<void>(
      AlertDialog(
        title: const Text('Sudah mengambil kendaraan?'),
        content: const Text(
          'Sesi parkir akan dipindahkan ke Riwayat dan pengingat aktif akan dihentikan.',
        ),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              Get.back();
              controller.finishParking();
            },
            child: const Text('Selesaikan Parkir'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final semantic = context.semantic;

    return Obx(
      () => Scaffold(
        body: IndexedStack(
          index: controller.currentTabIndex.value,
          children: [
            _BerandaTab(
              controller: controller,
              onOpenMap: controller.openMap,
              onExtend: () => _showExtendSheet(context),
              onEdit: (session) => _showEditSessionSheet(context, session),
              onFinish: () => _confirmFinishParking(context),
            ),
            const HistoryView(),
            const ProfileView(),
          ],
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: semantic.border, width: 1)),
          ),
          child: NavigationBar(
            selectedIndex: controller.currentTabIndex.value,
            onDestinationSelected: controller.changeTab,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Beranda',
              ),
              NavigationDestination(
                icon: Icon(Icons.history_toggle_off_rounded),
                selectedIcon: Icon(Icons.history_rounded),
                label: 'Riwayat',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(Icons.person_rounded),
                label: 'Profil',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BerandaTab extends StatelessWidget {
  const _BerandaTab({
    required this.controller,
    required this.onOpenMap,
    required this.onExtend,
    required this.onEdit,
    required this.onFinish,
  });

  final HomeController controller;
  final VoidCallback onOpenMap;
  final VoidCallback onExtend;
  final ValueChanged<ParkingSession> onEdit;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            BrandSign(size: 32),
            SizedBox(width: 10),
            Flexible(
              child: Text(
                'ParkirMana',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          Obx(() {
            final active = controller.activeParking.value;
            final activeWeather = controller.weather.value;
            final surroundingWeather = controller.previewWeather.value;
            final displayWeather =
                active != null ? activeWeather : surroundingWeather;
            if (displayWeather == null) {
              return const SizedBox.shrink();
            }
            final isRefreshing = active != null
                ? controller.isLoadingMetadata.value
                : controller.isLoadingPreviewLocation.value;

            return Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Center(
                child: WeatherChip(
                  weather: displayWeather,
                  isLoading: isRefreshing,
                  onTap: active != null
                      ? () => controller.refreshAddressAndWeather()
                      : () => controller.refreshPreviewLocation(
                            requestPermission: true,
                            showFeedback: true,
                          ),
                ),
              ),
            );
          }),
          Obx(() {
            final isDark = controller.settings.value.isDarkMode;
            return Padding(
              padding: const EdgeInsets.only(right: 6),
              child: IconButton(
                onPressed: controller.toggleTheme,
                tooltip: isDark
                    ? 'Aktifkan tema terang'
                    : 'Aktifkan tema gelap',
                icon: Icon(
                  isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                  size: 21,
                ),
              ),
            );
          }),
        ],
      ),
      body: Obx(() {
        final active = controller.activeParking.value;
        final now = controller.nowTick.value;
        final weather = controller.weather.value;
        final isLoadingMeta = controller.isLoadingMetadata.value;
        final isFetchingGps = controller.isFetchingLocation.value;

        if (active != null) {
          return AppResponsiveBody(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              children: [
                ParkingCard(
                  session: active,
                  settings: controller.settings.value,
                  now: now,
                  onPhotoTap: () => controller.openPhotoViewer(active),
                  onOpenMap: onOpenMap,
                  onExtend: onExtend,
                  onEdit: () => onEdit(active),
                  onFinish: onFinish,
                  hasWeather: weather != null,
                  isRefreshingMetadata: isLoadingMeta,
                  onRefreshMetadata: () =>
                      controller.refreshAddressAndWeather(),
                ),
                const SizedBox(height: 18),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 14, 4, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pindah tempat parkir?',
                              style: theme.textTheme.titleSmall,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Simpan lokasi baru untuk mengganti sesi aktif.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      FilledButton.tonal(
                        onPressed:
                            isFetchingGps ? null : controller.openSaveParking,
                        child: isFetchingGps
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Simpan Baru'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        final recent = controller.history;
        final previewPos = controller.previewPosition.value;
        final previewAddr = controller.previewAddress.value;
        final previewStatus = controller.previewLocationStatus.value;
        final isLoadingPreview = controller.isLoadingPreviewLocation.value;
        final latestThree = recent.take(3).toList();

        return AppResponsiveBody(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
            children: [
              // Signature Deep-Navy Architectural Driver Welcome Banner
              _DriverHeroBanner(
                dateLabel: controller.greetingDateLabel,
                greetingTitle: controller.greetingTitle,
                isCar: controller.currentUser.value?.defaultVehicle == 'mobil',
                tariffLabel: controller.activeVehicleTariffLabel,
                tariffSummary: controller.activeVehicleTariffSummary,
                plateNumber: controller.activePlateNumber,
                onTapProfile: () => controller.changeTab(2),
              ),

              const SizedBox(height: 14),

              // Hero Mini Live Parking Map Card
              MiniLiveParkingCard(
                previewPosition: previewPos,
                previewAddress: previewAddr,
                locationStatus: previewStatus,
                isLoadingPreview: isLoadingPreview,
                isSavingNavigation: isFetchingGps,
                mapController: controller.previewMapController,
                onSaveParking: controller.openSaveParking,
                onRefreshLocation: () => controller.refreshPreviewLocation(
                  requestPermission: true,
                ),
              ),

              const SizedBox(height: AppSpacing.xl),

              // Real Current-Month Parking Summary Strip (R-17, R-03)
              SectionSignageHeader(
                title: 'Ringkasan bulan ini',
                trailing: TextButton(
                  onPressed: () => controller.changeTab(1),
                  child: const Text('Riwayat'),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              _MonthlySummaryStrip(
                monthLabel: controller.thisMonthLabel,
                sessionCount: controller.thisMonthSessionCount,
                estimatedFee: controller.thisMonthEstimatedFee,
                onTap: () => controller.changeTab(1),
              ),

              const SizedBox(height: AppSpacing.xl),

              if (recent.isNotEmpty) ...[
                SectionSignageHeader(
                  title: 'Riwayat terakhir',
                  trailing: TextButton(
                    onPressed: () => controller.changeTab(1),
                    child: const Text('Lihat semua'),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      for (var i = 0; i < latestThree.length; i++) ...[
                        _HistoryMiniRow(
                          session: latestThree[i],
                          onTap: () =>
                              controller.openHistoryDetail(latestThree[i]),
                        ),
                        if (i < latestThree.length - 1) const Divider(),
                      ],
                    ],
                  ),
                ),
              ] else ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: semantic.surfaceSubtle,
                    borderRadius: AppRadii.brSm,
                    border: Border.all(color: semantic.border),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.offline_pin_rounded,
                        size: 20,
                        color: semantic.primaryTintInk,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          'Foto patokan, catatan blok, dan notifikasi bar atas tetap bekerja penuh saat offline.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 13,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: AppSpacing.md),

              Semantics(
                button: true,
                label:
                    'Preferensi pengingat dan durasi: ${controller.activePreferenceSummary}. Ketuk untuk membuka Pengaturan.',
                child: Material(
                  color: semantic.surfaceSubtle,
                  borderRadius: AppRadii.brSm,
                  child: InkWell(
                    onTap: controller.openSettings,
                    borderRadius: AppRadii.brSm,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: AppBreakpoints.minTouchTarget,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.tune_rounded,
                              size: 18,
                              color: semantic.primaryTintInk,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                controller.activePreferenceSummary,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontSize: 13,
                                  color: theme.colorScheme.onSurface,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Text(
                              'Atur',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: semantic.primaryTintInk,
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: semantic.primaryTintInk,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _HistoryMiniRow extends StatelessWidget {
  const _HistoryMiniRow({
    required this.session,
    required this.onTap,
  });

  final ParkingSession session;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final hasFile =
        session.hasPhoto && File(session.photoPath!).existsSync();
    final title = session.note?.isNotEmpty == true
        ? session.note!
        : 'Lokasi parkir';

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: AppRadii.brSm,
              child: hasFile
                  ? SafeLocalImage(
                      path: session.photoPath!,
                      semanticLabel: 'Miniatur foto $title',
                      width: 56,
                      height: 56,
                      fallbackIconSize: 20,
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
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
                    style: theme.textTheme.bodySmall?.copyWith(fontSize: 13),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${AppFormatters.formatDateTime(session.startAt)} (${AppFormatters.formatDurationShort(session.elapsed)})',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: semantic.inkMuted),
          ],
        ),
      ),
    );
  }
}

class _DriverHeroBanner extends StatelessWidget {
  const _DriverHeroBanner({
    required this.dateLabel,
    required this.greetingTitle,
    required this.isCar,
    required this.tariffLabel,
    required this.tariffSummary,
    required this.plateNumber,
    required this.onTapProfile,
  });

  final String dateLabel;
  final String greetingTitle;
  final bool isCar;
  final String tariffLabel;
  final String tariffSummary;
  final String? plateNumber;
  final VoidCallback onTapProfile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final isDark = theme.brightness == Brightness.dark;

    final dotColor =
        isDark ? AppColors.signageSignalAmber : theme.colorScheme.primary;
    final dateColor =
        isDark ? AppColors.signageHeaderMuted : semantic.primaryTintInk;
    final titleColor =
        isDark ? AppColors.signageHeaderInk : theme.colorScheme.onSurface;
    final pillBg = isDark ? AppColors.scrimBadgeBg : theme.colorScheme.surface;
    final pillBorder = isDark
        ? AppColors.signageHeaderBorder
        : AppColors.signageHeaderLightBorder;
    final vehicleIconColor =
        isDark ? AppColors.signageSignalAmber : theme.colorScheme.primary;
    final tariffColor =
        isDark ? AppColors.signageHeaderInk : theme.colorScheme.onSurface;
    final chevronColor =
        isDark ? AppColors.signageHeaderMuted : semantic.inkMuted;

    return Container(
      decoration: BoxDecoration(
        borderRadius: AppRadii.brLg,
        border: isDark
            ? Border.all(color: semantic.border, width: 1)
            : Border.all(color: AppColors.signageHeaderLightBorder, width: 1),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [
                  AppColors.signageHeaderDark,
                  AppColors.signageHeaderDarkEnd,
                ]
              : const [
                  AppColors.signageHeaderLight,
                  AppColors.signageHeaderLightEnd,
                ],
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? AppColors.heroCardShadowDark
                : AppColors.heroCardShadowLight,
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: AppRadii.brLg,
        child: CustomPaint(
          painter: _HeroBayLinesPainter(
            stripeColor: isDark
                ? AppColors.signageHeaderStripe
                : AppColors.signageHeaderLightStripe,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: dotColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        dateLabel,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: dateColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  greetingTitle,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: titleColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 14),
                Semantics(
                  button: true,
                  label:
                      'Kendaraan dan tarif aktif: $tariffSummary. Ketuk untuk ubah di Profil.',
                  child: Material(
                    color: pillBg,
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadii.brSm,
                      side: BorderSide(color: pillBorder),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: onTapProfile,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: AppBreakpoints.minTouchTarget,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 9,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                isCar
                                    ? Icons.directions_car_rounded
                                    : Icons.two_wheeler_rounded,
                                size: 18,
                                color: vehicleIconColor,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Wrap(
                                  spacing: 8,
                                  runSpacing: 4,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      tariffLabel,
                                      style:
                                          theme.textTheme.labelMedium?.copyWith(
                                        fontSize: 13,
                                        color: tariffColor,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                    if (plateNumber != null)
                                      VehiclePlateBadge(
                                        plateNumber: plateNumber!,
                                        onDarkHeader: isDark,
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Icon(
                                Icons.chevron_right_rounded,
                                size: 19,
                                color: chevronColor,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroBayLinesPainter extends CustomPainter {
  const _HeroBayLinesPainter({required this.stripeColor});

  final Color stripeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = stripeColor
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;

    for (double x = size.width * 0.45; x < size.width + 60; x += 26) {
      canvas.drawLine(
        Offset(x, -10),
        Offset(x - 42, size.height + 10),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HeroBayLinesPainter oldDelegate) =>
      oldDelegate.stripeColor != stripeColor;
}

class _MonthlySummaryStrip extends StatelessWidget {
  const _MonthlySummaryStrip({
    required this.monthLabel,
    required this.sessionCount,
    required this.estimatedFee,
    required this.onTap,
  });

  final String monthLabel;
  final int sessionCount;
  final int estimatedFee;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final scaledBody = MediaQuery.textScalerOf(context).scale(14);

    return LayoutBuilder(
      builder: (context, constraints) {
        final useStacked = constraints.maxWidth < 260 || scaledBody >= 22;

        final sessionsTile = _MonthlyStatTile(
          icon: Icons.directions_car_filled_rounded,
          label: monthLabel,
          value: '$sessionCount sesi',
          valueColor: theme.colorScheme.onSurface,
          theme: theme,
          semantic: semantic,
          onTap: onTap,
        );
        final feeTile = _MonthlyStatTile(
          icon: Icons.payments_outlined,
          label: 'Estimasi bulan ini',
          value: AppFormatters.formatRupiah(estimatedFee),
          valueColor: semantic.primaryTintInk,
          theme: theme,
          semantic: semantic,
          onTap: onTap,
        );

        if (useStacked) {
          return Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                sessionsTile,
                const Divider(),
                feeTile,
              ],
            ),
          );
        }

        return Card(
          clipBehavior: Clip.antiAlias,
          child: IntrinsicHeight(
            child: Row(
              children: [
                Expanded(child: sessionsTile),
                VerticalDivider(width: 1, color: semantic.border),
                Expanded(child: feeTile),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MonthlyStatTile extends StatelessWidget {
  const _MonthlyStatTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.valueColor,
    required this.theme,
    required this.semantic,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color valueColor;
  final ThemeData theme;
  final AppSemanticColors semantic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$label: $value. Ketuk untuk lihat riwayat.',
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppBreakpoints.minTouchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: semantic.primaryTint,
                        borderRadius: AppRadii.brXs,
                      ),
                      child: Icon(
                        icon,
                        size: 15,
                        color: semantic.primaryTintInk,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  value,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: valueColor,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EditSessionSheet extends StatefulWidget {
  const _EditSessionSheet({
    required this.session,
    required this.onPickPhoto,
    required this.onSave,
  });

  final ParkingSession session;
  final Future<String?> Function(ImageSource source) onPickPhoto;
  final void Function(String note, String? draftPhotoPath, bool removePhoto)
      onSave;

  @override
  State<_EditSessionSheet> createState() => _EditSessionSheetState();
}

class _EditSessionSheetState extends State<_EditSessionSheet> {
  late final TextEditingController _noteEditController;
  String? _draftPhotoPath;
  bool _removePhoto = false;

  @override
  void initState() {
    super.initState();
    _noteEditController = TextEditingController(text: widget.session.note ?? '');
    _draftPhotoPath = widget.session.photoPath;
  }

  @override
  void dispose() {
    _noteEditController.dispose();
    super.dispose();
  }

  void _applyQuickTag(String tag) {
    final cur = _noteEditController.text.trim();
    String next;
    if (cur.isEmpty) {
      next = tag;
    } else if (cur.toLowerCase().contains(tag.toLowerCase())) {
      next = cur;
    } else {
      next = '$cur, $tag';
    }
    if (next.length > 80) {
      next = next.substring(0, 80);
    }
    _noteEditController.text = next;
    _noteEditController.selection = TextSelection.fromPosition(
      TextPosition(offset: _noteEditController.text.length),
    );
  }

  Future<void> _pick(ImageSource source) async {
    final picked = await widget.onPickPhoto(source);
    if (!mounted) return;
    if (picked != null) {
      setState(() {
        _draftPhotoPath = picked;
        _removePhoto = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasPhoto = !_removePhoto &&
        _draftPhotoPath != null &&
        File(_draftPhotoPath!).existsSync();

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          MediaQuery.of(context).viewInsets.bottom + 18,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Edit catatan dan foto',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 14),
              if (hasPhoto)
                ClipRRect(
                  borderRadius: AppRadii.brSm,
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: SafeLocalImage(
                      path: _draftPhotoPath!,
                      semanticLabel: 'Pratinjau foto lokasi parkir',
                    ),
                  ),
                ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.tonalIcon(
                    onPressed: () => _pick(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt_rounded, size: 18),
                    label: Text(hasPhoto ? 'Foto ulang' : 'Ambil foto'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _pick(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_rounded, size: 18),
                    label: const Text('Galeri'),
                  ),
                  if (hasPhoto)
                    TextButton(
                      onPressed: () => setState(() => _removePhoto = true),
                      style: TextButton.styleFrom(
                        foregroundColor: theme.colorScheme.error,
                      ),
                      child: const Text('Hapus foto'),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _noteEditController,
                maxLength: 80,
                decoration: const InputDecoration(
                  labelText: 'Catatan lokasi parkir',
                  hintText: 'Lantai P3, dekat Pilar D12',
                  counterText: '',
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: SaveParkingController.quickNoteSuggestions
                    .map(
                      (tag) => ActionChip(
                        label: Text(tag),
                        onPressed: () => _applyQuickTag(tag),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Batal'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        widget.onSave(
                          _noteEditController.text,
                          _draftPhotoPath,
                          _removePhoto,
                        );
                      },
                      child: const Text('Simpan'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Perubahan langsung disimpan ke perangkat.',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
