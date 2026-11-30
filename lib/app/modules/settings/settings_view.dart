import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:parkir_mana/app/data/models/app_settings.dart';
import 'package:parkir_mana/app/data/models/user_account.dart';
import 'package:parkir_mana/app/modules/settings/settings_controller.dart';
import 'package:parkir_mana/app/theme/app_colors.dart';
import 'package:parkir_mana/utils/formatters.dart';

class SettingsView extends GetView<SettingsController> {
  const SettingsView({super.key});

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

  void _showEditRatesSheet(BuildContext context, AppSettings current) {
    final motorFirstCtrl =
        TextEditingController(text: current.motorFirstHourRate.toString());
    final motorNextCtrl =
        TextEditingController(text: current.motorNextHourRate.toString());
    final carFirstCtrl =
        TextEditingController(text: current.carFirstHourRate.toString());
    final carNextCtrl =
        TextEditingController(text: current.carNextHourRate.toString());
    final digitsOnly = [FilteringTextInputFormatter.digitsOnly];

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetCtx) {
        final theme = Theme.of(sheetCtx);
        final semantic = sheetCtx.semantic;

        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              0,
              16,
              MediaQuery.of(sheetCtx).viewInsets.bottom + 18,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Atur tarif parkir lokal',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.of(sheetCtx).pop();
                          controller.resetDefaultRates();
                        },
                        child: const Text('Reset Default'),
                      ),
                    ],
                  ),
                  Text(
                    'Digunakan untuk menghitung estimasi biaya parkir secara offline di Beranda dan Riwayat.',
                    style: TextStyle(fontSize: 13, color: semantic.inkMuted),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Motor',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: motorFirstCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: digitsOnly,
                          decoration: const InputDecoration(
                            labelText: 'Jam pertama',
                            prefixText: 'Rp ',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: motorNextCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: digitsOnly,
                          decoration: const InputDecoration(
                            labelText: 'Per jam berikutnya',
                            prefixText: 'Rp ',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Mobil',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: carFirstCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: digitsOnly,
                          decoration: const InputDecoration(
                            labelText: 'Jam pertama',
                            prefixText: 'Rp ',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: carNextCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: digitsOnly,
                          decoration: const InputDecoration(
                            labelText: 'Per jam berikutnya',
                            prefixText: 'Rp ',
                          ),
                        ),
                      ),
                    ],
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
                            final mFirst = int.tryParse(motorFirstCtrl.text);
                            final mNext = int.tryParse(motorNextCtrl.text);
                            final cFirst = int.tryParse(carFirstCtrl.text);
                            final cNext = int.tryParse(carNextCtrl.text);

                            if (mFirst == null ||
                                mNext == null ||
                                cFirst == null ||
                                cNext == null) {
                              Get.snackbar(
                                'Input tarif tidak valid',
                                'Isi seluruh kolom tarif dengan angka Rupiah.',
                                snackPosition: SnackPosition.BOTTOM,
                                margin: const EdgeInsets.all(14),
                              );
                              return;
                            }

                            Navigator.of(sheetCtx).pop();
                            controller.updateParkingRates(
                              motorFirstHourRate: mFirst,
                              motorNextHourRate: mNext,
                              carFirstHourRate: cFirst,
                              carNextHourRate: cNext,
                            );
                          },
                          child: const Text('Simpan Tarif'),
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
    ).whenComplete(() {
      motorFirstCtrl.dispose();
      motorNextCtrl.dispose();
      carFirstCtrl.dispose();
      carNextCtrl.dispose();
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
    final theme = Theme.of(context);
    final semantic = context.semantic;

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: Obx(() {
        final cfg = controller.settings.value;
        final activeUser = controller.currentUser.value;
        final isGuest = activeUser == null || activeUser.isGuest;
        final vehicleLabel =
            activeUser?.defaultVehicle == 'mobil' ? 'Mobil' : 'Motor';
        final plate = activeUser?.plateNumber;
        final count = controller.photoCount.value;
        final totalBytes = controller.photoTotalBytes.value;
        final loadingStorage = controller.isLoadingStorage.value;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            // 1. Akun Lokal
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
                          onPressed: controller.openLoginFromSettings,
                          icon: const Icon(Icons.login_rounded, size: 18),
                          label: const Text('Masuk atau Daftar Akun'),
                        ),
                      )
                    else
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.tonalIcon(
                              onPressed: () =>
                                  _showEditProfileSheet(context, activeUser),
                              icon: const Icon(Icons.edit_outlined, size: 18),
                              label: const Text('Edit Profil'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _confirmLogout(context),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: theme.colorScheme.error,
                                side: BorderSide(
                                  color: theme.colorScheme.error,
                                ),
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

            // 2. Pengingat dan Timer (FR-16)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pengingat dan Timer',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: semantic.primaryTintInk,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Waktu pengingat sebelum habis',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Notifikasi lokal dikirim sesuai jeda ini sebelum batas waktu parkir.',
                      style: TextStyle(fontSize: 12, color: semantic.inkMuted),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: SettingsController.reminderOptions.map((mins) {
                        return ChoiceChip(
                          label: Text('$mins mnt'),
                          selected: cfg.reminderMinutes == mins,
                          onSelected: (_) =>
                              controller.setReminderMinutes(mins),
                        );
                      }).toList(),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: Divider(),
                    ),
                    const Text(
                      'Durasi parkir default',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Otomatis terpilih saat membuka Form Simpan Parkir.',
                      style: TextStyle(fontSize: 12, color: semantic.inkMuted),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children:
                          SettingsController.defaultDurationOptions.map((mins) {
                        return ChoiceChip(
                          label: Text(SettingsController.durationLabel(mins)),
                          selected: cfg.defaultDurationMinutes == mins,
                          onSelected: (_) =>
                              controller.setDefaultDurationMinutes(mins),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 14),

            // 3. Tarif Parkir Default Lokal (FR-16 & FR-18)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Tarif Parkir Default',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: semantic.primaryTintInk,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => _showEditRatesSheet(context, cfg),
                          icon: const Icon(Icons.edit_outlined, size: 16),
                          label: const Text('Ubah'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    _RateSummaryRow(
                      icon: Icons.two_wheeler_rounded,
                      vehicle: 'Motor',
                      detail:
                          '${AppFormatters.formatRupiah(cfg.motorFirstHourRate)} jam pertama, +${AppFormatters.formatRupiah(cfg.motorNextHourRate)}/jam',
                    ),
                    const SizedBox(height: 10),
                    _RateSummaryRow(
                      icon: Icons.directions_car_outlined,
                      vehicle: 'Mobil',
                      detail:
                          '${AppFormatters.formatRupiah(cfg.carFirstHourRate)} jam pertama, +${AppFormatters.formatRupiah(cfg.carNextHourRate)}/jam',
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 14),

            // 4. Tampilan (Mode Basement)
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
                    value: cfg.isDarkMode,
                    onChanged: controller.setDarkMode,
                    title: const Text(
                      'Tema gelap area basement',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      'Nyaman dilihat di parkiran bawah tanah yang redup.',
                      style: TextStyle(fontSize: 12, color: semantic.inkMuted),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // 5. Penyimpanan Lokal (Ringkasan Foto)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Penyimpanan Lokal',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: semantic.primaryTintInk,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: loadingStorage
                              ? null
                              : controller.refreshStorageSummary,
                          tooltip: 'Hitung ulang penyimpanan foto',
                          visualDensity: VisualDensity.compact,
                          icon: loadingStorage
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.refresh_rounded, size: 19),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      count == 0
                          ? 'Belum ada foto parkir tersimpan di perangkat'
                          : '$count foto tersimpan (${AppFormatters.formatFileSize(totalBytes)})',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Seluruh data sesi (get_storage) dan file foto (parking_photos/) disimpan lokal di perangkat ini agar tetap berfungsi penuh tanpa internet.',
                      style: TextStyle(
                        fontSize: 12,
                        color: semantic.inkMuted,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _RateSummaryRow extends StatelessWidget {
  const _RateSummaryRow({
    required this.icon,
    required this.vehicle,
    required this.detail,
  });

  final IconData icon;
  final String vehicle;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semantic;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: semantic.surfaceSubtle,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: semantic.inkMuted),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  vehicle,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  detail,
                  style: TextStyle(
                    fontSize: 12,
                    color: semantic.inkMuted,
                    fontFeatures: const [FontFeature.tabularFigures()],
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
