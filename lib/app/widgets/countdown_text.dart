import 'package:flutter/material.dart';
import 'package:parkir_mana/app/data/models/parking_session.dart';
import 'package:parkir_mana/app/theme/app_colors.dart';
import 'package:parkir_mana/utils/formatters.dart';

class CountdownText extends StatelessWidget {
  const CountdownText({
    super.key,
    required this.session,
    required this.now,
  });

  final ParkingSession session;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;

    if (!session.hasTimer) {
      final elapsed = now.difference(session.startAt);
      final safeElapsed = elapsed.isNegative ? Duration.zero : elapsed;
      return _buildLayout(
        context: context,
        label: 'Durasi terparkir (tanpa timer)',
        value: AppFormatters.formatCountdown(safeElapsed),
        valueColor: theme.colorScheme.onSurface,
        badgeLabel: 'Tanpa batas',
        badgeIcon: Icons.all_inclusive_rounded,
        badgeBg: semantic.primaryTint,
        badgeInk: semantic.primaryTintInk,
        progress: null,
        barColor: theme.colorScheme.primary,
      );
    }

    final endAt = session.endAt!;
    final remaining = endAt.difference(now);
    final totalMs = endAt.difference(session.startAt).inMilliseconds;

    if (remaining <= Duration.zero) {
      return _buildLayout(
        context: context,
        label: 'Batas waktu parkir terlewati',
        value: 'Waktu habis',
        valueColor: theme.colorScheme.error,
        badgeLabel: 'Waktu habis',
        badgeIcon: Icons.warning_amber_rounded,
        badgeBg: semantic.dangerBg,
        badgeInk: semantic.dangerInk,
        progress: 1.0,
        barColor: theme.colorScheme.error,
      );
    }

    final isWarning = remaining.inMinutes < session.reminderMinutes;
    final ratio = totalMs > 0
        ? (remaining.inMilliseconds / totalMs).clamp(0.04, 1.0)
        : 0.5;

    return _buildLayout(
      context: context,
      label: 'Sisa waktu (batas ${AppFormatters.formatClock(endAt)})',
      value: AppFormatters.formatCountdown(remaining),
      valueColor: isWarning ? semantic.amberInk : theme.colorScheme.onSurface,
      badgeLabel: isWarning ? 'Segera habis' : 'Aktif',
      badgeIcon: isWarning ? Icons.notifications_active_outlined : Icons.schedule,
      badgeBg: isWarning ? semantic.amberBg : semantic.primaryTint,
      badgeInk: isWarning ? semantic.amberInk : semantic.primaryTintInk,
      progress: ratio,
      barColor: isWarning ? semantic.amberBorder : theme.colorScheme.primary,
    );
  }

  Widget _buildLayout({
    required BuildContext context,
    required String label,
    required String value,
    required Color valueColor,
    required String badgeLabel,
    required IconData badgeIcon,
    required Color badgeBg,
    required Color badgeInk,
    required double? progress,
    required Color barColor,
  }) {
    final semantic = context.semantic;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: semantic.inkMuted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.8,
                      height: 1.1,
                      color: valueColor,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(badgeIcon, size: 14, color: badgeInk),
                  const SizedBox(width: 5),
                  Text(
                    badgeLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: badgeInk,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (progress != null) ...[
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: semantic.surfaceTonal,
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
          ),
        ],
      ],
    );
  }
}
