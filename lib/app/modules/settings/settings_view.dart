import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:parkir_mana/app/data/models/app_settings.dart';
import 'package:parkir_mana/app/modules/settings/settings_controller.dart';
import 'package:parkir_mana/app/theme/app_colors.dart';
import 'package:parkir_mana/app/theme/app_tokens.dart';
import 'package:parkir_mana/app/widgets/app_responsive_body.dart';
import 'package:parkir_mana/utils/formatters.dart';

class SettingsView extends GetView<SettingsController> {
  const SettingsView({super.key});

  void _showEditRatesSheet(BuildContext context, AppSettings current) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.lg)),
      ),
      builder: (_) => _EditRatesSheet(
        current: current,
        onResetDefaults: controller.resetDefaultRates,
        onSave: ({
          required int motorFirstHourRate,
          required int motorNextHourRate,
          required int carFirstHourRate,
          required int carNextHourRate,
          required int eventMotorFlatRate,
          required int eventCarFlatRate,
        }) {
          controller.updateParkingRates(
            motorFirstHourRate: motorFirstHourRate,
            motorNextHourRate: motorNextHourRate,
            carFirstHourRate: carFirstHourRate,
            carNextHourRate: carNextHourRate,
            eventMotorFlatRate: eventMotorFlatRate,
            eventCarFlatRate: eventCarFlatRate,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: Obx(() {
        final cfg = controller.settings.value;

        return AppResponsiveBody(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            children: [
              // 1. Pengingat dan Timer (FR-16)
              const SectionSignageHeader(title: 'Pengingat dan Timer'),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Waktu pengingat sebelum habis',
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Notifikasi lokal dikirim sesuai jeda ini sebelum batas waktu parkir.',
                        style: theme.textTheme.bodySmall,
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
                      Text(
                        'Durasi parkir default',
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Otomatis terpilih saat membuka Form Simpan Parkir.',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: SettingsController.defaultDurationOptions
                            .map((mins) {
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

              const SizedBox(height: AppSpacing.xl),

              // 2. Tarif Parkir Default (FR-16 & FR-18)
              SectionSignageHeader(
                title: 'Tarif Parkir Default',
                trailing: TextButton.icon(
                  onPressed: () => _showEditRatesSheet(context, cfg),
                  icon: const Icon(Icons.edit_rounded, size: 17),
                  label: const Text('Ubah'),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    children: [
                      _RateSummaryRow(
                        icon: Icons.two_wheeler_rounded,
                        vehicle: 'Motor (Per Jam)',
                        detail:
                            '${AppFormatters.formatRupiah(cfg.motorFirstHourRate)} jam pertama, +${AppFormatters.formatRupiah(cfg.motorNextHourRate)}/jam',
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _RateSummaryRow(
                        icon: Icons.directions_car_rounded,
                        vehicle: 'Mobil (Per Jam)',
                        detail:
                            '${AppFormatters.formatRupiah(cfg.carFirstHourRate)} jam pertama, +${AppFormatters.formatRupiah(cfg.carNextHourRate)}/jam',
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _RateSummaryRow(
                        icon: Icons.confirmation_number_rounded,
                        vehicle: 'Flat Konser / Event',
                        detail:
                            'Motor ${AppFormatters.formatRupiah(cfg.eventMotorFlatRate)}, Mobil ${AppFormatters.formatRupiah(cfg.eventCarFlatRate)} (tarif pasti)',
                      ),
                    ],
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
    final theme = Theme.of(context);
    final semantic = context.semantic;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: semantic.surfaceSubtle,
        borderRadius: AppRadii.brSm,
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
                  style: theme.textTheme.labelMedium?.copyWith(fontSize: 13),
                ),
                const SizedBox(height: 2),
                Text(
                  detail,
                  style: theme.textTheme.bodySmall?.copyWith(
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

class _EditRatesSheet extends StatefulWidget {
  const _EditRatesSheet({
    required this.current,
    required this.onResetDefaults,
    required this.onSave,
  });

  final AppSettings current;
  final VoidCallback onResetDefaults;
  final void Function({
    required int motorFirstHourRate,
    required int motorNextHourRate,
    required int carFirstHourRate,
    required int carNextHourRate,
    required int eventMotorFlatRate,
    required int eventCarFlatRate,
  }) onSave;

  @override
  State<_EditRatesSheet> createState() => _EditRatesSheetState();
}

class _EditRatesSheetState extends State<_EditRatesSheet> {
  late final TextEditingController _motorFirstCtrl;
  late final TextEditingController _motorNextCtrl;
  late final TextEditingController _carFirstCtrl;
  late final TextEditingController _carNextCtrl;
  late final TextEditingController _eventMotorCtrl;
  late final TextEditingController _eventCarCtrl;
  String? _rateError;

  @override
  void initState() {
    super.initState();
    _motorFirstCtrl = TextEditingController(
      text: widget.current.motorFirstHourRate.toString(),
    );
    _motorNextCtrl = TextEditingController(
      text: widget.current.motorNextHourRate.toString(),
    );
    _carFirstCtrl = TextEditingController(
      text: widget.current.carFirstHourRate.toString(),
    );
    _carNextCtrl = TextEditingController(
      text: widget.current.carNextHourRate.toString(),
    );
    _eventMotorCtrl = TextEditingController(
      text: widget.current.eventMotorFlatRate.toString(),
    );
    _eventCarCtrl = TextEditingController(
      text: widget.current.eventCarFlatRate.toString(),
    );
  }

  @override
  void dispose() {
    _motorFirstCtrl.dispose();
    _motorNextCtrl.dispose();
    _carFirstCtrl.dispose();
    _carNextCtrl.dispose();
    _eventMotorCtrl.dispose();
    _eventCarCtrl.dispose();
    super.dispose();
  }

  void _clearError() {
    if (_rateError != null) {
      setState(() => _rateError = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final digitsOnly = [FilteringTextInputFormatter.digitsOnly];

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
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Atur tarif parkir lokal',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      widget.onResetDefaults();
                    },
                    child: const Text('Reset Default'),
                  ),
                ],
              ),
              Text(
                'Digunakan untuk menghitung tarif per jam (mall/gedung) dan tarif flat konser/event secara offline.',
                style: theme.textTheme.bodySmall?.copyWith(fontSize: 13),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Motor (Per Jam)', style: theme.textTheme.labelLarge),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _motorFirstCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: digitsOnly,
                      onChanged: (_) => _clearError(),
                      decoration: const InputDecoration(
                        labelText: 'Jam pertama',
                        prefixText: 'Rp ',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _motorNextCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: digitsOnly,
                      onChanged: (_) => _clearError(),
                      decoration: const InputDecoration(
                        labelText: 'Per jam berikutnya',
                        prefixText: 'Rp ',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Mobil (Per Jam)', style: theme.textTheme.labelLarge),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _carFirstCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: digitsOnly,
                      onChanged: (_) => _clearError(),
                      decoration: const InputDecoration(
                        labelText: 'Jam pertama',
                        prefixText: 'Rp ',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _carNextCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: digitsOnly,
                      onChanged: (_) => _clearError(),
                      decoration: const InputDecoration(
                        labelText: 'Per jam berikutnya',
                        prefixText: 'Rp ',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Flat Lapangan Konser / Event',
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _eventMotorCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: digitsOnly,
                      onChanged: (_) => _clearError(),
                      decoration: const InputDecoration(
                        labelText: 'Motor (flat)',
                        prefixText: 'Rp ',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _eventCarCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: digitsOnly,
                      onChanged: (_) => _clearError(),
                      decoration: const InputDecoration(
                        labelText: 'Mobil (flat)',
                        prefixText: 'Rp ',
                      ),
                    ),
                  ),
                ],
              ),
              if (_rateError != null) ...[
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
                    children: [
                      Icon(
                        Icons.error_rounded,
                        size: 18,
                        color: semantic.dangerInk,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          _rateError!,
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
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Batal'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        final mFirst = int.tryParse(_motorFirstCtrl.text);
                        final mNext = int.tryParse(_motorNextCtrl.text);
                        final cFirst = int.tryParse(_carFirstCtrl.text);
                        final cNext = int.tryParse(_carNextCtrl.text);
                        final eMotor = int.tryParse(_eventMotorCtrl.text);
                        final eCar = int.tryParse(_eventCarCtrl.text);

                        if (mFirst == null ||
                            mNext == null ||
                            cFirst == null ||
                            cNext == null ||
                            eMotor == null ||
                            eCar == null) {
                          setState(
                            () => _rateError =
                                'Isi seluruh kolom tarif dengan angka Rupiah.',
                          );
                          return;
                        }

                        Navigator.of(context).pop();
                        widget.onSave(
                          motorFirstHourRate: mFirst,
                          motorNextHourRate: mNext,
                          carFirstHourRate: cFirst,
                          carNextHourRate: cNext,
                          eventMotorFlatRate: eMotor,
                          eventCarFlatRate: eCar,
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
  }
}
