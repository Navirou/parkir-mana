import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:parkir_mana/app/data/models/user_account.dart';
import 'package:parkir_mana/app/data/services/auth_service.dart';
import 'package:parkir_mana/app/modules/profile/profile_controller.dart';
import 'package:parkir_mana/app/theme/app_colors.dart';
import 'package:parkir_mana/app/theme/app_tokens.dart';
import 'package:parkir_mana/app/widgets/app_responsive_body.dart';
import 'package:parkir_mana/utils/app_feedback.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  Future<void> _showEditProfileSheet(
    BuildContext context,
    UserAccount user,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.lg)),
      ),
      builder: (_) => _EditProfileSheet(
        user: user,
        onSave: (name, vehicle, plate) {
          controller.updateUserProfile(
            name: name,
            defaultVehicle: vehicle,
            plateNumber: plate,
          );
        },
      ),
    );
  }

  Future<void> _showChangePasswordSheet(BuildContext context) async {
    final result = await showModalBottomSheet<AuthResult>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.lg)),
      ),
      builder: (_) => _ChangePasswordSheet(
        onSubmit: (currentPass, newPass) => controller.changePassword(
          currentPassword: currentPass,
          newPassword: newPass,
        ),
      ),
    );

    if (result != null && result.success) {
      AppFeedback.show(
        title: 'Kata sandi diperbarui',
        message: result.message,
        tone: AppFeedbackTone.success,
      );
    }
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
      appBar: AppBar(
        title: const Text('Profil'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: IconButton(
              onPressed: controller.openSettings,
              tooltip: 'Pengaturan',
              icon: const Icon(Icons.settings_rounded),
            ),
          ),
        ],
      ),
      body: Obx(() {
        final activeUser = controller.currentUser.value;
        final isGuest = activeUser == null || activeUser.isGuest;
        final isDark = theme.brightness == Brightness.dark;
        final vehicleLabel =
            activeUser?.defaultVehicle == 'mobil' ? 'Mobil' : 'Motor';
        final plate = activeUser?.plateNumber?.trim();
        final hasPlate = plate != null && plate.isNotEmpty;
        final hasActive = controller.hasActiveParking.value;
        final darkPref = controller.isDarkMode.value;

        return AppResponsiveBody(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            children: [
              // 1. Sculpted Signage Driver Identity Card
              Container(
                decoration: BoxDecoration(
                  borderRadius: AppRadii.brMd,
                  boxShadow: [
                    BoxShadow(
                      color: isDark
                          ? AppColors.heroCardShadowDark
                          : AppColors.heroCardShadowLight,
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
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
                        ),
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: 58,
                              height: 58,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.scrimBadgeBg
                                    : (isGuest
                                        ? semantic.surfaceTonal
                                        : theme.colorScheme.primary),
                                borderRadius: AppRadii.brMd,
                                border: Border.all(
                                  color: isDark
                                      ? AppColors.signageHeaderBorder
                                      : (isGuest
                                          ? semantic.border
                                          : theme.colorScheme.primary),
                                  width: 1.5,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: isGuest
                                  ? Icon(
                                      Icons.person_rounded,
                                      size: 28,
                                      color: isDark
                                          ? AppColors.signageHeaderInk
                                          : semantic.inkMuted,
                                    )
                                  : Text(
                                      activeUser.initials,
                                      style: theme.textTheme.headlineSmall
                                          ?.copyWith(
                                        color: isDark
                                            ? AppColors.signageHeaderInk
                                            : theme.colorScheme.onPrimary,
                                      ),
                                    ),
                            ),
                            const SizedBox(width: AppSpacing.lg),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isGuest ? 'Mode Tamu' : activeUser.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        theme.textTheme.headlineSmall?.copyWith(
                                      color: isDark
                                          ? AppColors.signageHeaderInk
                                          : theme.colorScheme.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    isGuest
                                        ? 'Masuk untuk menyimpan identitas dan kendaraan.'
                                        : activeUser.email,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: isDark
                                          ? AppColors.signageHeaderMuted
                                          : semantic.inkMuted,
                                    ),
                                  ),
                                  if (!isGuest) ...[
                                    const SizedBox(height: 10),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 6,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isDark
                                                ? AppColors.scrimBadgeBg
                                                : theme.colorScheme.surface,
                                            borderRadius:
                                                const BorderRadius.all(
                                              Radius.circular(6),
                                            ),
                                            border: Border.all(
                                              color: isDark
                                                  ? AppColors
                                                      .signageHeaderBorder
                                                  : AppColors
                                                      .signageHeaderLightBorder,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                activeUser.defaultVehicle ==
                                                        'mobil'
                                                    ? Icons
                                                        .directions_car_rounded
                                                    : Icons.two_wheeler_rounded,
                                                size: 14,
                                                color: isDark
                                                    ? AppColors.signageHeaderInk
                                                    : theme.colorScheme.primary,
                                              ),
                                              const SizedBox(width: 5),
                                              Text(
                                                vehicleLabel,
                                                style: theme
                                                    .textTheme.labelSmall
                                                    ?.copyWith(
                                                  color: isDark
                                                      ? AppColors
                                                          .signageHeaderInk
                                                      : theme.colorScheme
                                                          .onSurface,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (hasPlate)
                                          VehiclePlateBadge(
                                            plateNumber: plate,
                                            onDarkHeader: isDark,
                                          ),
                                        if (hasActive)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: semantic.successBg,
                                              borderRadius: AppRadii.brPill,
                                            ),
                                            child: Text(
                                              'Sedang parkir',
                                              style: theme.textTheme.labelSmall
                                                  ?.copyWith(
                                                color: semantic.successInk,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isGuest)
                        Padding(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: controller.openLoginFromProfile,
                              icon: const Icon(Icons.login_rounded, size: 18),
                              label: const Text('Masuk atau Daftar Akun'),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.xl),

              // 2. Quick Appearance Toggle (accessible directly from Profile)
              const SectionSignageHeader(title: 'Tampilan'),
              const SizedBox(height: 10),
              Card(
                clipBehavior: Clip.antiAlias,
                child: SwitchListTile(
                  value: darkPref,
                  onChanged: controller.setDarkMode,
                  secondary: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: semantic.primaryTint,
                      borderRadius: AppRadii.brSm,
                    ),
                    child: Icon(
                      darkPref
                          ? Icons.dark_mode_rounded
                          : Icons.light_mode_rounded,
                      size: 20,
                      color: semantic.primaryTintInk,
                    ),
                  ),
                  title: Text(
                    'Tema Gelap',
                    style: theme.textTheme.titleSmall,
                  ),
                  subtitle: Text(
                    'Nyaman dilihat di area parkir basement yang redup.',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ),

              // 3. Account & Security Menu
              if (!isGuest) ...[
                const SizedBox(height: AppSpacing.xl),
                const SectionSignageHeader(title: 'Akun & Keamanan'),
                const SizedBox(height: 10),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      _ProfileMenuRow(
                        icon: Icons.manage_accounts_rounded,
                        title: 'Edit Profil',
                        subtitle:
                            'Ubah nama, kendaraan ($vehicleLabel), dan plat',
                        onTap: () => _showEditProfileSheet(context, activeUser),
                      ),
                      const Divider(),
                      _ProfileMenuRow(
                        icon: Icons.lock_reset_rounded,
                        title: 'Ganti Kata Sandi',
                        subtitle: 'Perbarui kata sandi masuk akun Anda',
                        onTap: () => _showChangePasswordSheet(context),
                      ),
                    ],
                  ),
                ),
              ],

              if (!isGuest) ...[
                const SizedBox(height: AppSpacing.xxl),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _confirmLogout(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: theme.colorScheme.error,
                      side: BorderSide(color: theme.colorScheme.error),
                    ),
                    icon: const Icon(Icons.logout_rounded, size: 19),
                    label: const Text('Keluar dari Akun'),
                  ),
                ),
              ],

              const SizedBox(height: AppSpacing.xl),
              Text(
                'ParkirMana v1.0.0 · Data tersimpan lokal di perangkat',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({
    required this.user,
    required this.onSave,
  });

  final UserAccount user;
  final void Function(String name, String defaultVehicle, String plateNumber)
      onSave;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _plateController;
  late String _selectedVehicle;
  String? _formError;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _plateController =
        TextEditingController(text: widget.user.plateNumber ?? '');
    _selectedVehicle = widget.user.defaultVehicle;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _plateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;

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
              Text('Edit profil', style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Kendaraan utama akan otomatis dipilih saat menyimpan lokasi parkir.',
                style: theme.textTheme.bodySmall?.copyWith(fontSize: 13),
              ),
              const SizedBox(height: AppSpacing.lg),
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                onChanged: (_) {
                  if (_formError != null) {
                    setState(() => _formError = null);
                  }
                },
                decoration: InputDecoration(
                  labelText: 'Nama lengkap',
                  hintText: 'Masukkan nama lengkap',
                  prefixIcon: const Icon(Icons.badge_rounded),
                  errorText: _formError,
                ),
              ),
              const SizedBox(height: 14),
              Text('Kendaraan utama', style: theme.textTheme.labelLarge),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    avatar: Icon(
                      Icons.two_wheeler_rounded,
                      size: 18,
                      color: _selectedVehicle == 'motor'
                          ? semantic.primaryTintInk
                          : semantic.inkMuted,
                    ),
                    label: const Text('Motor'),
                    selected: _selectedVehicle == 'motor',
                    onSelected: (_) =>
                        setState(() => _selectedVehicle = 'motor'),
                  ),
                  ChoiceChip(
                    avatar: Icon(
                      Icons.directions_car_rounded,
                      size: 18,
                      color: _selectedVehicle == 'mobil'
                          ? semantic.primaryTintInk
                          : semantic.inkMuted,
                    ),
                    label: const Text('Mobil'),
                    selected: _selectedVehicle == 'mobil',
                    onSelected: (_) =>
                        setState(() => _selectedVehicle = 'mobil'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _plateController,
                textCapitalization: TextCapitalization.characters,
                maxLength: 14,
                decoration: const InputDecoration(
                  labelText: 'Nomor plat (opsional)',
                  hintText: 'Format: AB 1234 XY',
                  prefixIcon: Icon(Icons.confirmation_number_rounded),
                  counterText: '',
                ),
              ),
              const SizedBox(height: 18),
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
                        final trimmed = _nameController.text.trim();
                        if (trimmed.length < 2) {
                          setState(
                            () => _formError =
                                'Masukkan nama minimal 2 karakter.',
                          );
                          return;
                        }
                        Navigator.of(context).pop();
                        widget.onSave(
                          trimmed,
                          _selectedVehicle,
                          _plateController.text,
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
  }
}

class _ChangePasswordSheet extends StatefulWidget {
  const _ChangePasswordSheet({required this.onSubmit});

  final Future<AuthResult> Function(String currentPassword, String newPassword)
      onSubmit;

  @override
  State<_ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends State<_ChangePasswordSheet> {
  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  var _obscureCurrent = true;
  var _obscureNew = true;
  var _obscureConfirm = true;
  var _isSubmitting = false;
  String? _errorText;

  @override
  void dispose() {
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _clearError() {
    if (_errorText != null) {
      setState(() => _errorText = null);
    }
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    final currentPass = _currentCtrl.text;
    final newPass = _newCtrl.text;
    final confirmPass = _confirmCtrl.text;

    if (currentPass.isEmpty) {
      setState(() => _errorText = 'Kata sandi saat ini wajib diisi.');
      return;
    }
    if (newPass.length < 6) {
      setState(() => _errorText = 'Kata sandi baru minimal 6 karakter.');
      return;
    }
    if (newPass == currentPass) {
      setState(
        () => _errorText =
            'Kata sandi baru harus berbeda dari kata sandi saat ini.',
      );
      return;
    }
    if (confirmPass != newPass) {
      setState(() => _errorText = 'Konfirmasi kata sandi baru belum cocok.');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorText = null;
    });

    final result = await widget.onSubmit(currentPass, newPass);
    if (!mounted) return;
    if (!result.success) {
      setState(() {
        _isSubmitting = false;
        _errorText = result.message;
      });
      return;
    }
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;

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
              Text('Ganti kata sandi', style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Masukkan kata sandi lama Anda lalu buat kata sandi baru minimal 6 karakter.',
                style: theme.textTheme.bodySmall?.copyWith(fontSize: 13),
              ),
              const SizedBox(height: AppSpacing.lg),
              TextField(
                controller: _currentCtrl,
                obscureText: _obscureCurrent,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.password],
                onChanged: (_) => _clearError(),
                decoration: InputDecoration(
                  labelText: 'Kata sandi saat ini',
                  hintText: 'Masukkan kata sandi lama',
                  prefixIcon: const Icon(Icons.lock_rounded),
                  suffixIcon: IconButton(
                    onPressed: () =>
                        setState(() => _obscureCurrent = !_obscureCurrent),
                    tooltip: _obscureCurrent
                        ? 'Tampilkan kata sandi'
                        : 'Sembunyikan kata sandi',
                    icon: Icon(
                      _obscureCurrent
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _newCtrl,
                obscureText: _obscureNew,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                onChanged: (_) => _clearError(),
                decoration: InputDecoration(
                  labelText: 'Kata sandi baru',
                  hintText: 'Minimal 6 karakter',
                  prefixIcon: const Icon(Icons.lock_reset_rounded),
                  suffixIcon: IconButton(
                    onPressed: () => setState(() => _obscureNew = !_obscureNew),
                    tooltip: _obscureNew
                        ? 'Tampilkan kata sandi'
                        : 'Sembunyikan kata sandi',
                    icon: Icon(
                      _obscureNew
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _confirmCtrl,
                obscureText: _obscureConfirm,
                textInputAction: TextInputAction.done,
                onChanged: (_) => _clearError(),
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: 'Konfirmasi kata sandi baru',
                  hintText: 'Ulangi kata sandi baru',
                  prefixIcon: const Icon(Icons.verified_user_rounded),
                  suffixIcon: IconButton(
                    onPressed: () =>
                        setState(() => _obscureConfirm = !_obscureConfirm),
                    tooltip: _obscureConfirm
                        ? 'Tampilkan kata sandi'
                        : 'Sembunyikan kata sandi',
                    icon: Icon(
                      _obscureConfirm
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
              ),
              if (_errorText != null) ...[
                const SizedBox(height: AppSpacing.md),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: semantic.dangerBg,
                    borderRadius: AppRadii.brSm,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.error_rounded,
                        size: 18,
                        color: semantic.dangerInk,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          _errorText!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: semantic.dangerInk,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isSubmitting
                          ? null
                          : () => Navigator.of(context).pop(),
                      child: const Text('Batal'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: _isSubmitting ? null : _submit,
                      child: _isSubmitting
                          ? SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: theme.colorScheme.onPrimary,
                              ),
                            )
                          : const Text('Simpan Sandi'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileMenuRow extends StatelessWidget {
  const _ProfileMenuRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppBreakpoints.minTouchTarget,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                  icon,
                  size: 20,
                  color: semantic.primaryTintInk,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleSmall),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Icon(Icons.chevron_right_rounded, color: semantic.inkMuted),
            ],
          ),
        ),
      ),
    );
  }
}
