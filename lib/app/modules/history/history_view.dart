import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:parkir_mana/app/data/models/parking_session.dart';
import 'package:parkir_mana/app/modules/history/history_controller.dart';
import 'package:parkir_mana/app/theme/app_colors.dart';
import 'package:parkir_mana/utils/formatters.dart';

class HistoryView extends GetView<HistoryController> {
  const HistoryView({super.key});

  Future<bool> _confirmDeleteDialog(
    BuildContext context,
    ParkingSession session,
  ) async {
    final theme = Theme.of(context);
    final result = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Hapus riwayat parkir?'),
        content: Text(
          session.hasPhoto
              ? 'Data sesi parkir beserta file fotonya di perangkat akan dihapus permanen.'
              : 'Data sesi parkir ini akan dihapus permanen dari riwayat.',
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
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Parkir'),
        actions: [
          Obx(() {
            final total = controller.sessions.length;
            if (total == 0) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: semantic.primaryTint,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$total sesi',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: semantic.primaryTintInk,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
      body: Obx(() {
        final allSessions = controller.sessions;
        final visibleSessions = controller.filteredSessions;
        final rawQuery = controller.searchQuery.value;

        if (allSessions.isEmpty) {
          return ListView(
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
                        'Sesi parkir yang sudah selesai akan tersimpan di sini beserta fotonya. Menghapus riwayat otomatis membersihkan file foto di perangkat.',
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
          );
        }

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: TextField(
                controller: controller.searchController,
                onChanged: controller.onSearchChanged,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Cari catatan, alamat, atau kendaraan...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: rawQuery.isNotEmpty
                      ? IconButton(
                          onPressed: controller.clearSearch,
                          tooltip: 'Hapus pencarian',
                          icon: const Icon(Icons.close_rounded),
                        )
                      : null,
                ),
              ),
            ),
            Expanded(
              child: visibleSessions.isEmpty
                  ? ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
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
                                      Icons.search_off_rounded,
                                      size: 24,
                                      color: semantic.inkMuted,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        'Riwayat tidak ditemukan',
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Tidak ada sesi parkir yang cocok dengan "${controller.debouncedQuery.value.trim()}".',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: semantic.inkMuted,
                                    height: 1.45,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                OutlinedButton.icon(
                                  onPressed: controller.clearSearch,
                                  icon: const Icon(Icons.clear_rounded, size: 18),
                                  label: const Text('Reset Pencarian'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemCount: visibleSessions.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final session = visibleSessions[index];
                        final fee = controller.resolveEstimatedFee(session);

                        return Dismissible(
                          key: ValueKey('history-${session.id}'),
                          direction: DismissDirection.endToStart,
                          confirmDismiss: (_) =>
                              _confirmDeleteDialog(context, session),
                          onDismissed: (_) => controller.deleteSession(session),
                          background: Container(
                            decoration: BoxDecoration(
                              color: semantic.dangerBg,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.delete_outline_rounded,
                                  color: semantic.dangerInk,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Hapus',
                                  style: TextStyle(
                                    color: semantic.dangerInk,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          child: _HistoryListCard(
                            session: session,
                            estimatedFee: fee,
                            onTap: () => controller.openDetail(session),
                            onDelete: () async {
                              final ok =
                                  await _confirmDeleteDialog(context, session);
                              if (ok) {
                                await controller.deleteSession(session);
                              }
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      }),
    );
  }
}

class _HistoryListCard extends StatelessWidget {
  const _HistoryListCard({
    required this.session,
    required this.estimatedFee,
    required this.onTap,
    required this.onDelete,
  });

  final ParkingSession session;
  final int estimatedFee;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semantic;
    final hasFile =
        session.hasPhoto && File(session.photoPath!).existsSync();
    final vehicleLabel = session.vehicleType == 'mobil' ? 'Mobil' : 'Motor';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Hero(
                tag: 'history-photo-${session.id}',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: hasFile
                      ? Image.file(
                          File(session.photoPath!),
                          width: 66,
                          height: 66,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          width: 66,
                          height: 66,
                          color: semantic.surfaceTonal,
                          child: Icon(
                            Icons.no_photography_outlined,
                            size: 22,
                            color: semantic.inkMuted,
                          ),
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
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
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
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: semantic.surfaceSubtle,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            vehicleLabel,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          '${AppFormatters.formatDateTime(session.startAt)} (${AppFormatters.formatDurationShort(session.elapsed)})',
                          style: TextStyle(
                            fontSize: 12,
                            color: semantic.inkMuted,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        Text(
                          AppFormatters.formatRupiah(estimatedFee),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: semantic.primaryTintInk,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onDelete,
                tooltip: 'Hapus riwayat',
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  Icons.delete_outline_rounded,
                  size: 20,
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
