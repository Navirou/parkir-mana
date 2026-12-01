import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:parkir_mana/app/data/models/parking_session.dart';
import 'package:parkir_mana/app/modules/history/history_view.dart';
import 'package:parkir_mana/app/modules/home/home_controller.dart';
import 'package:parkir_mana/app/modules/save_parking/save_parking_controller.dart';
import 'package:parkir_mana/app/modules/settings/settings_view.dart';
import 'package:parkir_mana/app/theme/app_colors.dart';
import 'package:parkir_mana/app/widgets/brand_sign.dart';
import 'package:parkir_mana/app/widgets/mini_live_parking_card.dart';
import 'package:parkir_mana/app/widgets/parking_card.dart';
import 'package:parkir_mana/app/widgets/weather_chip.dart';
import 'package:parkir_mana/utils/formatters.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  void _showExtendSheet(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetCtx) {
        Widget optionTile(int minutes, String title, String subtitle) {
          return Material(
            color: semantic.surfaceSubtle,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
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
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: semantic.primaryTint,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '+$minutes',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: semantic.primaryTintInk,
                        ),
                      ),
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
                            style: TextStyle(
                              fontSize: 12,
                              color: semantic.inkMuted,
                            ),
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

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Perpanjang waktu parkir',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Countdown dan jadwal pengingat akan diperbarui otomatis.',
                  style: TextStyle(fontSize: 13, color: semantic.inkMuted),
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
    final noteEditController = TextEditingController(text: session.note ?? '');
    String? draftPhotoPath = session.photoPath;
    bool removePhoto = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final theme = Theme.of(ctx);
            final semantic = ctx.semantic;
            final hasPhoto = !removePhoto &&
                draftPhotoPath != null &&
                File(draftPhotoPath!).existsSync();

            Future<void> pick(ImageSource source) async {
              final picked = await controller.pickReplacementPhoto(source);
              if (picked != null) {
                setModalState(() {
                  draftPhotoPath = picked;
                  removePhoto = false;
                });
              }
            }

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  0,
                  16,
                  MediaQuery.of(ctx).viewInsets.bottom + 18,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Edit catatan dan foto',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (hasPhoto)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: AspectRatio(
                            aspectRatio: 16 / 9,
                            child: Image.file(
                              File(draftPhotoPath!),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton.tonalIcon(
                            onPressed: () => pick(ImageSource.camera),
                            icon: const Icon(Icons.camera_alt_outlined, size: 18),
                            label: Text(hasPhoto ? 'Foto ulang' : 'Ambil foto'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => pick(ImageSource.gallery),
                            icon: const Icon(Icons.photo_library_outlined, size: 18),
                            label: const Text('Galeri'),
                          ),
                          if (hasPhoto)
                            TextButton(
                              onPressed: () =>
                                  setModalState(() => removePhoto = true),
                              style: TextButton.styleFrom(
                                foregroundColor: theme.colorScheme.error,
                              ),
                              child: const Text('Hapus foto'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: noteEditController,
                        maxLength: 80,
                        decoration: const InputDecoration(
                          labelText: 'Catatan lokasi parkir',
                          hintText: 'Mis. Lantai P3, dekat Pilar D12',
                          counterText: '',
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: SaveParkingController.quickNoteSuggestions
                            .map(
                              (tag) => ActionChip(
                                label: Text(tag),
                                onPressed: () {
                                  final cur = noteEditController.text.trim();
                                  noteEditController.text =
                                      cur.isEmpty ? tag : '$cur, $tag';
                                },
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.of(sheetCtx).pop(),
                              child: const Text('Batal'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: FilledButton(
                              onPressed: () {
                                Navigator.of(sheetCtx).pop();
                                controller.updateActiveSession(
                                  note: noteEditController.text,
                                  newPhotoSourcePath: draftPhotoPath,
                                  removePhoto: removePhoto,
                                );
                              },
                              child: const Text('Simpan'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Perubahan langsung disimpan ke perangkat.',
                        style: TextStyle(fontSize: 12, color: semantic.inkMuted),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(noteEditController.dispose);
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
            const SettingsView(),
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
                icon: Icon(Icons.history_rounded),
                selectedIcon: Icon(Icons.history_rounded),
                label: 'Riwayat',
              ),
              NavigationDestination(
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings_rounded),
                label: 'Pengaturan',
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
            Text('ParkirMana'),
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
            return Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Center(
                child: WeatherChip(
                  weather: displayWeather,
                  onTap: active != null
                      ? () => controller.refreshAddressAndWeather()
                      : () => controller.refreshPreviewLocation(
                            requestPermission: true,
                          ),
                ),
              ),
            );
          }),
          Obx(() {
            final user = controller.currentUser.value;
            final isGuest = user == null || user.isGuest;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: IconButton(
                onPressed: () => controller.changeTab(2),
                tooltip: isGuest
                    ? 'Mode Tamu, buka Pengaturan'
                    : 'Akun ${user.name}',
                icon: CircleAvatar(
                  radius: 15,
                  backgroundColor: isGuest
                      ? semantic.surfaceTonal
                      : semantic.primaryTint,
                  child: isGuest
                      ? Icon(
                          Icons.person_outline_rounded,
                          size: 18,
                          color: semantic.inkMuted,
                        )
                      : Text(
                          user.initials,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: semantic.primaryTintInk,
                          ),
                        ),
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
          return ListView(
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
                onRefreshMetadata: () => controller.refreshAddressAndWeather(),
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
                          const Text(
                            'Pindah tempat parkir?',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Simpan lokasi baru untuk mengganti sesi aktif.',
                            style: TextStyle(
                              fontSize: 13,
                              color: semantic.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    FilledButton.tonal(
                      onPressed:
                          isFetchingGps ? null : controller.openSaveParking,
                      child: isFetchingGps
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Simpan Baru'),
                    ),
                  ],
                ),
              ),
            ],
          );
        }

        final recent = controller.history;
        final previewPos = controller.previewPosition.value;
        final previewAddr = controller.previewAddress.value;
        final previewStatus = controller.previewLocationStatus.value;
        final isLoadingPreview = controller.isLoadingPreviewLocation.value;
        final isDarkMode = controller.settings.value.isDarkMode;
        final latestThree = recent.take(3).toList();

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
          children: [
            // Personal greeting & active vehicle tariff context
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    controller.greetingTitle,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.35,
                    ),
                  ),
                  const SizedBox(height: 4),
                  InkWell(
                    onTap: () => controller.changeTab(2),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            controller.currentUser.value?.defaultVehicle ==
                                    'mobil'
                                ? Icons.directions_car_outlined
                                : Icons.two_wheeler_rounded,
                            size: 16,
                            color: semantic.primaryTintInk,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              controller.activeVehicleTariffSummary,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: semantic.inkMuted,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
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

            const SizedBox(height: 18),

            // Functional Quick-Start Presets (1-tap prefilled Save Parking)
            Text(
              'Mulai cepat',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _QuickStartPresetTile(
                    icon: Icons.schedule_rounded,
                    title: 'Mampir',
                    subtitle: '30 mnt',
                    disabled: isFetchingGps,
                    onTap: () => controller.openSaveParking(
                      presetDurationMinutes: 30,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QuickStartPresetTile(
                    icon: Icons.shopping_bag_outlined,
                    title: 'Belanja',
                    subtitle: '2 jam',
                    disabled: isFetchingGps,
                    onTap: () => controller.openSaveParking(
                      presetDurationMinutes: 120,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QuickStartPresetTile(
                    icon: Icons.layers_outlined,
                    title: 'Basement',
                    subtitle: 'Tanpa timer',
                    disabled: isFetchingGps,
                    onTap: () => controller.openSaveParking(
                      presetDurationMinutes: 0,
                      presetNote: 'Basement',
                    ),
                  ),
                ),
              ],
            ),

            if (recent.isNotEmpty) ...[
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Riwayat terakhir',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => controller.changeTab(1),
                    child: const Text('Lihat semua'),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: semantic.surfaceSubtle,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: semantic.border),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.history_rounded,
                      size: 17,
                      color: semantic.primaryTintInk,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${recent.length} sesi tercatat, estimasi total ${AppFormatters.formatRupiah(controller.totalHistoryEstimatedFee)}',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurface,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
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
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Yang langsung tercatat',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const _ChecklistRow(
                        icon: Icons.camera_alt_outlined,
                        title: 'Foto patokan pilar atau blok',
                        subtitle: 'Tetap jelas meski sinyal GPS lemah di gedung.',
                      ),
                      const SizedBox(height: 10),
                      const _ChecklistRow(
                        icon: Icons.near_me_outlined,
                        title: 'Titik GPS dan arah kembali',
                        subtitle: 'Jarak diperbarui real-time saat Peta dibuka.',
                      ),
                      const SizedBox(height: 10),
                      const _ChecklistRow(
                        icon: Icons.notifications_active_outlined,
                        title: 'Pengingat sebelum waktu habis',
                        subtitle: 'Notifikasi tetap muncul meski aplikasi ditutup.',
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Divider(),
                      ),
                      InkWell(
                        onTap: controller.toggleDarkModeQuick,
                        borderRadius: BorderRadius.circular(10),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Icon(
                                isDarkMode
                                    ? Icons.light_mode_outlined
                                    : Icons.dark_mode_outlined,
                                size: 19,
                                color: semantic.primaryTintInk,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  isDarkMode
                                      ? 'Ganti ke tema terang area outdoor'
                                      : 'Coba tema gelap untuk area basement',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: semantic.primaryTintInk,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.chevron_right_rounded,
                                size: 20,
                                color: semantic.primaryTintInk,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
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
    final semantic = context.semantic;
    final hasFile =
        session.hasPhoto && File(session.photoPath!).existsSync();

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: hasFile
                  ? Image.file(
                      File(session.photoPath!),
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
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
                        : 'Lokasi parkir',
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
                    style: TextStyle(fontSize: 13, color: semantic.inkMuted),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${AppFormatters.formatDateTime(session.startAt)} (${AppFormatters.formatDurationShort(session.elapsed)})',
                    style: TextStyle(
                      fontSize: 12,
                      color: semantic.inkMuted,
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

class _QuickStartPresetTile extends StatelessWidget {
  const _QuickStartPresetTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.disabled,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool disabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semantic;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: disabled ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: semantic.primaryTint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  size: 18,
                  color: semantic.primaryTintInk,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  color: semantic.inkMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChecklistRow extends StatelessWidget {
  const _ChecklistRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semantic;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: semantic.surfaceSubtle,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, size: 17, color: semantic.primaryTintInk),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: semantic.inkMuted,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
