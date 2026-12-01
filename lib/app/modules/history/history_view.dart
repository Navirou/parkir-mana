import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:parkir_mana/app/data/models/parking_session.dart';
import 'package:parkir_mana/app/modules/history/history_controller.dart';
import 'package:parkir_mana/app/theme/app_colors.dart';
import 'package:parkir_mana/app/theme/app_tokens.dart';
import 'package:parkir_mana/app/widgets/app_responsive_body.dart';
import 'package:parkir_mana/app/widgets/safe_local_image.dart';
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
                    borderRadius: AppRadii.brPill,
                  ),
                  child: Text(
                    '$total sesi',
                    style: theme.textTheme.labelMedium?.copyWith(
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
        final groups = controller.groupedSessions;
        final activePeriod = controller.selectedPeriod.value;
        final rawQuery = controller.searchQuery.value;

        if (allSessions.isEmpty) {
          return AppResponsiveBody(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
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
                            Expanded(
                              child: Text(
                                'Riwayat masih kosong',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Sesi parkir yang sudah selesai akan tersimpan di sini beserta fotonya. Menghapus riwayat otomatis membersihkan file foto di perangkat.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: semantic.inkMuted,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        FilledButton.tonalIcon(
                          onPressed: controller.openHomeForNewParking,
                          icon: const Icon(
                            Icons.add_location_alt_rounded,
                            size: 18,
                          ),
                          label: const Text('Catat Parkir di Beranda'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return AppResponsiveBody(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                child: Column(
                  children: [
                    TextField(
                      controller: controller.searchController,
                      onChanged: controller.onSearchChanged,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        labelText: 'Cari riwayat parkir',
                        hintText: 'Catatan, alamat, atau kendaraan',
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
                    const SizedBox(height: 10),
                    _PeriodSegmentedBar(
                      selected: activePeriod,
                      onChanged: controller.setPeriod,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: groups.isEmpty
                    ? ListView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        children: [
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.xl),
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
                                  const SizedBox(height: AppSpacing.sm),
                                  Text(
                                    'Tidak ada sesi parkir yang cocok dengan "${controller.debouncedQuery.value.trim()}".',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: semantic.inkMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  OutlinedButton.icon(
                                    onPressed: controller.clearSearch,
                                    icon: const Icon(
                                      Icons.clear_rounded,
                                      size: 18,
                                    ),
                                    label: const Text('Reset Pencarian'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        itemCount: groups.length,
                        itemBuilder: (context, groupIndex) {
                          final group = groups[groupIndex];
                          return Padding(
                            padding: EdgeInsets.only(
                              top: groupIndex == 0 ? 4 : 16,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _HistoryGroupHeader(group: group),
                                const SizedBox(height: 10),
                                for (var i = 0;
                                    i < group.sessions.length;
                                    i++) ...[
                                  if (i > 0) const SizedBox(height: 10),
                                  _buildDismissibleCard(
                                    context,
                                    group.sessions[i],
                                  ),
                                ],
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildDismissibleCard(BuildContext context, ParkingSession session) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final fee = controller.resolveEstimatedFee(session);

    return Dismissible(
      key: ValueKey('history-${session.id}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => _confirmDeleteDialog(context, session),
      onDismissed: (_) => controller.deleteSession(session),
      background: Container(
        decoration: BoxDecoration(
          color: semantic.dangerBg,
          borderRadius: AppRadii.brMd,
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.delete_rounded,
              color: semantic.dangerInk,
            ),
            const SizedBox(width: 6),
            Text(
              'Hapus',
              style: theme.textTheme.labelLarge?.copyWith(
                color: semantic.dangerInk,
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
          final ok = await _confirmDeleteDialog(context, session);
          if (ok) {
            await controller.deleteSession(session);
          }
        },
      ),
    );
  }
}

class _PeriodSegmentedBar extends StatelessWidget {
  const _PeriodSegmentedBar({
    required this.selected,
    required this.onChanged,
  });

  final HistoryPeriod selected;
  final ValueChanged<HistoryPeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;

    const options = [
      (HistoryPeriod.daily, 'Harian'),
      (HistoryPeriod.weekly, 'Mingguan'),
      (HistoryPeriod.monthly, 'Bulanan'),
    ];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: semantic.surfaceTonal,
        borderRadius: AppRadii.brMd,
      ),
      child: Row(
        children: [
          for (var i = 0; i < options.length; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: _PeriodSegmentButton(
                label: options[i].$2,
                isSelected: selected == options[i].$1,
                theme: theme,
                semantic: semantic,
                onTap: () => onChanged(options[i].$1),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PeriodSegmentButton extends StatelessWidget {
  const _PeriodSegmentButton({
    required this.label,
    required this.isSelected,
    required this.theme,
    required this.semantic,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final ThemeData theme;
  final AppSemanticColors semantic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: 'Tampilkan riwayat $label',
      child: Material(
        type: isSelected ? MaterialType.canvas : MaterialType.transparency,
        color: isSelected ? theme.colorScheme.primary : null,
        borderRadius: AppRadii.brSm,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadii.brSm,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppBreakpoints.minTouchTarget,
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: isSelected
                        ? theme.colorScheme.onPrimary
                        : semantic.inkMuted,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HistoryGroupHeader extends StatelessWidget {
  const _HistoryGroupHeader({required this.group});

  final HistoryGroup group;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final summaryText =
        '${group.sessions.length} sesi · ${AppFormatters.formatRupiah(group.totalFee)}';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Wrap(
        spacing: 8,
        runSpacing: 6,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                group.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (group.subtitle != null)
                Text(
                  group.subtitle!,
                  style: theme.textTheme.bodySmall,
                ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: semantic.primaryTint,
              borderRadius: AppRadii.brPill,
            ),
            child: Text(
              summaryText,
              style: theme.textTheme.labelSmall?.copyWith(
                color: semantic.primaryTintInk,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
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
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final hasFile =
        session.hasPhoto && File(session.photoPath!).existsSync();
    final vehicleLabel = session.vehicleType == 'mobil' ? 'Mobil' : 'Motor';
    final title = session.note?.isNotEmpty == true
        ? session.note!
        : 'Lokasi parkir';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Hero(
                tag: 'history-photo-${session.id}',
                child: ClipRRect(
                  borderRadius: AppRadii.brSm,
                  child: hasFile
                      ? SafeLocalImage(
                          path: session.photoPath!,
                          semanticLabel: 'Miniatur foto $title',
                          width: 66,
                          height: 66,
                          fallbackIconSize: 22,
                        )
                      : Container(
                          width: 66,
                          height: 66,
                          color: semantic.surfaceTonal,
                          child: Icon(
                            Icons.no_photography_rounded,
                            size: 22,
                            color: semantic.inkMuted,
                          ),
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
                      style: theme.textTheme.bodyLarge?.copyWith(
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
                      style: theme.textTheme.bodySmall?.copyWith(fontSize: 13),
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
                            borderRadius: AppRadii.brXs,
                          ),
                          child: Text(
                            vehicleLabel,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                        Text(
                          '${AppFormatters.formatDateTime(session.startAt)} (${AppFormatters.formatDurationShort(session.elapsed)})',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        Text(
                          AppFormatters.formatRupiah(estimatedFee),
                          style: theme.textTheme.labelMedium?.copyWith(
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
                icon: Icon(
                  Icons.delete_rounded,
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
