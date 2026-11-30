import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:parkir_mana/app/data/models/parking_session.dart';
import 'package:parkir_mana/app/data/services/photo_service.dart';
import 'package:parkir_mana/app/data/services/storage_service.dart';
import 'package:parkir_mana/app/modules/history/history_controller.dart';
import 'package:parkir_mana/app/routes/app_routes.dart';
import 'package:parkir_mana/app/theme/app_colors.dart';
import 'package:parkir_mana/utils/formatters.dart';

class HistoryDetailView extends StatelessWidget {
  const HistoryDetailView({super.key});

  Future<void> _confirmAndDelete(
    BuildContext context,
    ParkingSession session,
  ) async {
    final theme = Theme.of(context);
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Hapus riwayat dan file foto?'),
        content: Text(
          session.hasPhoto
              ? 'Catatan riwayat serta file foto di penyimpanan lokal akan dihapus permanen.'
              : 'Catatan riwayat ini akan dihapus permanen dari perangkat.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Get.back(result: true),
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
            ),
            child: const Text('Hapus Permanen'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    if (Get.isRegistered<HistoryController>()) {
      await Get.find<HistoryController>().deleteSession(session);
    } else {
      final photoService = Get.find<PhotoService>();
      final storage = Get.find<StorageService>();
      await photoService.deletePhoto(session.photoPath);
      final updated =
          storage.getHistory().where((item) => item.id != session.id).toList();
      await storage.saveHistory(updated);
    }

    Get.back(result: true);
  }

  void _openFullPhoto(ParkingSession session) {
    if (!session.hasPhoto) return;
    Get.toNamed(
      AppRoutes.photo,
      arguments: {
        'photoPath': session.photoPath,
        'note': session.note,
        'subtitle':
            'Disimpan ${AppFormatters.formatDateTime(session.startAt)}',
        'heroTag': 'history-photo-${session.id}',
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final arg = Get.arguments;
    final session = arg is ParkingSession ? arg : null;
    final theme = Theme.of(context);
    final semantic = context.semantic;

    if (session == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Parkir')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 36,
                  color: semantic.inkMuted,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Data riwayat tidak ditemukan.',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 14),
                OutlinedButton(
                  onPressed: Get.back,
                  child: const Text('Kembali'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final hasFile =
        session.hasPhoto && File(session.photoPath!).existsSync();
    final photoService = Get.find<PhotoService>();
    final storage = Get.find<StorageService>();
    final fee = session.estimatedFee ??
        AppFormatters.calculateParkingFee(
          elapsed: session.elapsed,
          vehicleType: session.vehicleType,
          settings: storage.getSettings(),
        );
    final vehicleLabel = session.vehicleType == 'mobil' ? 'Mobil' : 'Motor';

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Parkir')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          Card(
            clipBehavior: Clip.antiAlias,
            child: AspectRatio(
              aspectRatio: 16 / 10,
              child: hasFile
                  ? InkWell(
                      onTap: () => _openFullPhoto(session),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Hero(
                            tag: 'history-photo-${session.id}',
                            child: Image.file(
                              File(session.photoPath!),
                              fit: BoxFit.cover,
                            ),
                          ),
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                stops: [0.0, 0.65, 1.0],
                                colors: [
                                  Color(0x14080C12),
                                  Color(0x28080C12),
                                  Color(0xB8080C12),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            top: 12,
                            right: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xC70F1926),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.zoom_in_rounded,
                                    size: 15,
                                    color: Colors.white,
                                  ),
                                  SizedBox(width: 5),
                                  Text(
                                    'Perbesar',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : Container(
                      color: semantic.surfaceTonal,
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.no_photography_outlined,
                            size: 30,
                            color: semantic.inkMuted,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            session.hasPhoto
                                ? 'File foto tidak ditemukan di perangkat'
                                : 'Sesi ini disimpan tanpa foto',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: semantic.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Column(
              children: [
                _DetailSpecRow(
                  icon: Icons.sticky_note_2_outlined,
                  label: 'Catatan lokasi',
                  value: session.note?.isNotEmpty == true
                      ? session.note!
                      : 'Tanpa catatan',
                ),
                const Divider(),
                _DetailSpecRow(
                  icon: session.vehicleType == 'mobil'
                      ? Icons.directions_car_outlined
                      : Icons.two_wheeler_rounded,
                  label: 'Jenis kendaraan',
                  value: vehicleLabel,
                ),
                const Divider(),
                _DetailSpecRow(
                  icon: Icons.location_on_outlined,
                  label: 'Alamat lokasi',
                  value: session.address?.isNotEmpty == true
                      ? session.address!
                      : 'Alamat tidak tersimpan (mode offline)',
                ),
                const Divider(),
                _DetailSpecRow(
                  icon: Icons.my_location_rounded,
                  label: 'Koordinat GPS',
                  value: AppFormatters.formatCoordinates(
                    session.latitude,
                    session.longitude,
                  ),
                  tabular: true,
                ),
                const Divider(),
                _DetailSpecRow(
                  icon: Icons.schedule_rounded,
                  label: 'Waktu parkir',
                  value: session.finishedAt != null
                      ? '${AppFormatters.formatDateTime(session.startAt)} sampai ${AppFormatters.formatClock(session.finishedAt!)}'
                      : AppFormatters.formatDateTime(session.startAt),
                  tabular: true,
                ),
                const Divider(),
                _DetailSpecRow(
                  icon: Icons.timer_outlined,
                  label: 'Durasi parkir',
                  value: AppFormatters.formatDurationShort(session.elapsed),
                  tabular: true,
                ),
                const Divider(),
                _DetailSpecRow(
                  icon: Icons.payments_outlined,
                  label: 'Estimasi biaya lokal',
                  value: AppFormatters.formatRupiah(fee),
                  tabular: true,
                ),
                const Divider(),
                FutureBuilder<int?>(
                  future: photoService.getPhotoSizeBytes(session.photoPath),
                  builder: (context, snapshot) {
                    String sizeLabel;
                    if (!session.hasPhoto) {
                      sizeLabel = 'Tanpa file foto';
                    } else if (snapshot.connectionState ==
                        ConnectionState.waiting) {
                      sizeLabel = 'Menghitung ukuran file...';
                    } else if (snapshot.data == null) {
                      sizeLabel = 'File tidak tersedia di perangkat';
                    } else {
                      sizeLabel =
                          '${AppFormatters.formatFileSize(snapshot.data!)} (penyimpanan aplikasi)';
                    }
                    return _DetailSpecRow(
                      icon: Icons.photo_size_select_large_outlined,
                      label: 'Ukuran file foto',
                      value: sizeLabel,
                      tabular: true,
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.tonalIcon(
              onPressed: () => _confirmAndDelete(context, session),
              style: FilledButton.styleFrom(
                backgroundColor: semantic.dangerBg,
                foregroundColor: semantic.dangerInk,
              ),
              icon: const Icon(Icons.delete_outline_rounded, size: 19),
              label: Text(
                session.hasPhoto
                    ? 'Hapus Riwayat dan File Foto'
                    : 'Hapus Riwayat',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: semantic.dangerInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailSpecRow extends StatelessWidget {
  const _DetailSpecRow({
    required this.icon,
    required this.label,
    required this.value,
    this.tabular = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool tabular;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semantic;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 19, color: semantic.inkMuted),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: semantic.inkMuted,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                    fontFeatures:
                        tabular ? const [FontFeature.tabularFigures()] : null,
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
