import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:parkir_mana/app/data/models/parking_session.dart';
import 'package:parkir_mana/app/data/models/user_account.dart';
import 'package:parkir_mana/app/modules/home/home_controller.dart';
import 'package:parkir_mana/app/modules/save_parking/save_parking_controller.dart';
import 'package:parkir_mana/app/theme/app_colors.dart';
import 'package:parkir_mana/app/widgets/brand_sign.dart';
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

  void _showEditProfileSheet(BuildContext context, UserAccount user) {
    final nameController = TextEditingController(text: user.name);
    final plateController = TextEditingController(text: user.plateNumber ?? '');
    var selectedVehicle = user.defaultVehicle;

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
                        'Edit profil',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Kendaraan utama akan otomatis dipilih saat menyimpan lokasi parkir.',
                        style: TextStyle(fontSize: 13, color: semantic.inkMuted),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: nameController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Nama lengkap',
                          hintText: 'Mis. Ahmad Santosa',
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Kendaraan utama',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          ChoiceChip(
                            avatar: Icon(
                              Icons.two_wheeler_rounded,
                              size: 18,
                              color: selectedVehicle == 'motor'
                                  ? semantic.primaryTintInk
                                  : semantic.inkMuted,
                            ),
                            label: const Text('Motor'),
                            selected: selectedVehicle == 'motor',
                            onSelected: (_) => setModalState(
                              () => selectedVehicle = 'motor',
                            ),
                          ),
                          ChoiceChip(
                            avatar: Icon(
                              Icons.directions_car_outlined,
                              size: 18,
                              color: selectedVehicle == 'mobil'
                                  ? semantic.primaryTintInk
                                  : semantic.inkMuted,
                            ),
                            label: const Text('Mobil'),
                            selected: selectedVehicle == 'mobil',
                            onSelected: (_) => setModalState(
                              () => selectedVehicle = 'mobil',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: plateController,
                        textCapitalization: TextCapitalization.characters,
                        maxLength: 14,
                        decoration: const InputDecoration(
                          labelText: 'Nomor plat (opsional)',
                          hintText: 'Mis. AB 1234 XY',
                          counterText: '',
                        ),
                      ),
                      const SizedBox(height: 18),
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
                                final trimmed = nameController.text.trim();
                                if (trimmed.length < 2) {
                                  Get.snackbar(
                                    'Nama terlalu pendek',
                                    'Masukkan nama minimal 2 karakter.',
                                    snackPosition: SnackPosition.BOTTOM,
                                    margin: const EdgeInsets.all(14),
                                  );
                                  return;
                                }
                                Navigator.of(sheetCtx).pop();
                                controller.updateUserProfile(
                                  name: trimmed,
                                  defaultVehicle: selectedVehicle,
                                  plateNumber: plateController.text,
                                );
                              },
                              child: const Text('Simpan'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      nameController.dispose();
      plateController.dispose();
    });
  }

  void _confirmLogout(BuildContext context) {
    final theme = Theme.of(context);
    Get.dialog<void>(
      AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text(
          'Anda akan kembali ke halaman Masuk. Data parkir aktif, foto, dan riwayat di perangkat ini tidak akan dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              Get.back();
              controller.logout();
            },
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
            ),
            child: const Text('Keluar'),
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
            _RiwayatTabPreview(
              sessions: controller.history,
              onOpenPhoto: controller.openPhotoViewer,
            ),
            _PengaturanTabPreview(
              user: controller.currentUser.value,
              isDarkMode: controller.settings.value.isDarkMode,
              onToggleDarkMode: controller.toggleDarkMode,
              onOpenLogin: controller.openLoginFromSettings,
              onEditProfile: (user) => _showEditProfileSheet(context, user),
              onLogout: () => _confirmLogout(context),
            ),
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
            final weather = controller.weather.value;
            if (active == null || weather == null) {
              return const SizedBox.shrink();
            }
            return Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Center(
                child: WeatherChip(
                  weather: weather,
                  onTap: () => controller.refreshAddressAndWeather(),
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
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.local_parking_rounded,
                          size: 26,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Belum ada kendaraan terparkir',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Simpan koordinat GPS, foto pilar atau blok parkir, serta pengingat waktu agar kendaraan langsung ketemu saat Anda kembali.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: semantic.inkMuted,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed:
                            isFetchingGps ? null : controller.openSaveParking,
                        icon: isFetchingGps
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.location_on_outlined, size: 20),
                        label: Text(
                          isFetchingGps
                              ? 'Mengambil posisi GPS...'
                              : 'Simpan Lokasi Parkir',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (recent.isNotEmpty) ...[
              const SizedBox(height: 22),
              Text(
                'Parkir terakhir',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Card(
                clipBehavior: Clip.antiAlias,
                child: _HistoryMiniRow(
                  session: recent.first,
                  onTap: () => controller.changeTab(1),
                ),
              ),
            ],
          ],
        );
      }),
    );
  }
}

class _RiwayatTabPreview extends StatelessWidget {
  const _RiwayatTabPreview({
    required this.sessions,
    required this.onOpenPhoto,
  });

  final List<ParkingSession> sessions;
  final ValueChanged<ParkingSession> onOpenPhoto;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Parkir')),
      body: sessions.isEmpty
          ? ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.history_rounded,
                              size: 24,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Riwayat masih kosong',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Sesi parkir yang sudah selesai akan tersimpan di sini beserta fotonya.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: semantic.inkMuted,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      for (var i = 0; i < sessions.length; i++) ...[
                        _HistoryMiniRow(
                          session: sessions[i],
                          onTap: () => onOpenPhoto(sessions[i]),
                        ),
                        if (i < sessions.length - 1) const Divider(),
                      ],
                    ],
                  ),
                ),
              ],
            ),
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

class _PengaturanTabPreview extends StatelessWidget {
  const _PengaturanTabPreview({
    required this.user,
    required this.isDarkMode,
    required this.onToggleDarkMode,
    required this.onOpenLogin,
    required this.onEditProfile,
    required this.onLogout,
  });

  final UserAccount? user;
  final bool isDarkMode;
  final ValueChanged<bool> onToggleDarkMode;
  final VoidCallback onOpenLogin;
  final ValueChanged<UserAccount> onEditProfile;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final activeUser = user;
    final isGuest = activeUser == null || activeUser.isGuest;
    final vehicleLabel = activeUser?.defaultVehicle == 'mobil'
        ? 'Mobil'
        : 'Motor';
    final plate = activeUser?.plateNumber;

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Akun Lokal',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: semantic.primaryTintInk,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: isGuest
                            ? semantic.surfaceTonal
                            : semantic.primaryTint,
                        child: isGuest
                            ? Icon(
                                Icons.person_outline_rounded,
                                size: 24,
                                color: semantic.inkMuted,
                              )
                            : Text(
                                activeUser.initials,
                                style: TextStyle(
                                  fontSize: 16,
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
                              isGuest ? 'Mode Tamu' : activeUser.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isGuest
                                  ? 'Masuk untuk menyimpan profil dan kendaraan utama.'
                                  : activeUser.email,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                color: semantic.inkMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (!isGuest) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: semantic.surfaceSubtle,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            activeUser.defaultVehicle == 'mobil'
                                ? Icons.directions_car_outlined
                                : Icons.two_wheeler_rounded,
                            size: 16,
                            color: semantic.inkMuted,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            plate != null && plate.isNotEmpty
                                ? 'Kendaraan utama: $vehicleLabel ($plate)'
                                : 'Kendaraan utama: $vehicleLabel',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  if (isGuest)
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: onOpenLogin,
                        icon: const Icon(Icons.login_rounded, size: 18),
                        label: const Text('Masuk atau Daftar Akun'),
                      ),
                    )
                  else
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.tonalIcon(
                            onPressed: () => onEditProfile(activeUser),
                            icon: const Icon(Icons.edit_outlined, size: 18),
                            label: const Text('Edit Profil'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: onLogout,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: theme.colorScheme.error,
                              side: BorderSide(color: theme.colorScheme.error),
                            ),
                            icon: const Icon(Icons.logout_rounded, size: 18),
                            label: const Text('Keluar'),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                  child: Text(
                    'Tampilan',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: semantic.primaryTintInk,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                SwitchListTile(
                  value: isDarkMode,
                  onChanged: onToggleDarkMode,
                  title: const Text(
                    'Tema gelap area basement',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    'Nyaman dilihat di parkiran bawah tanah yang redup.',
                    style: TextStyle(fontSize: 12, color: semantic.inkMuted),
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
