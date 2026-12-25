import 'dart:math' as math;

import 'package:duevia/models/deadline_stats.dart';
import 'package:material_ui/material_ui.dart';

class DueviaStatusColors {
  DueviaStatusColors._();

  static const completed = Color(0xFF177B56);
  static const completedLightBg = Color(0xFFE3F5ED);
  static const completedDarkBg = Color(0xFF17352A);

  static const dueSoon = Color(0xFFB7791F);
  static const dueSoonLightBg = Color(0xFFFFF4D6);
  static const dueSoonDarkBg = Color(0xFF3A2D15);

  static const overdue = Color(0xFFB54737);
  static const overdueLightBg = Color(0xFFFFECE8);
  static const overdueDarkBg = Color(0xFF3B1F1B);
}

class DeadlineProgressCard extends StatelessWidget {
  const DeadlineProgressCard({super.key, required this.stats});

  final DeadlineDashboardStats stats;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final segments = <(Color, int)>[
      (DueviaStatusColors.completed, stats.completed),
      (colorScheme.secondary, stats.upcoming),
      (DueviaStatusColors.dueSoon, stats.dueSoon),
      (DueviaStatusColors.overdue, stats.overdue),
    ];

    return Card(
      key: const Key('completion_progress_card'),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Completion progress', style: textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        stats.total == 0
                            ? 'No deadlines recorded yet'
                            : '${stats.completed} of ${stats.total} completed',
                        key: const Key('completion_progress_subtitle'),
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${stats.completionPercent}%',
                    key: const Key('completion_progress_percent'),
                    style: textTheme.titleMedium?.copyWith(
                      color: colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                key: const Key('completion_progress_bar'),
                value: stats.completionRate,
                minHeight: 10,
                backgroundColor: colorScheme.surfaceContainerHighest,
                color: DueviaStatusColors.completed,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Status distribution',
              style: textTheme.labelLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: SizedBox(
                height: 10,
                child: stats.total == 0
                    ? ColoredBox(color: colorScheme.surfaceContainerHighest)
                    : Row(
                        children: [
                          for (final segment in segments)
                            if (segment.$2 > 0)
                              Expanded(
                                flex: segment.$2,
                                child: ColoredBox(color: segment.$1),
                              ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StatusDonutChartCard extends StatelessWidget {
  const StatusDonutChartCard({super.key, required this.stats});

  final DeadlineDashboardStats stats;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final entries = [
      (
        label: 'Completed',
        count: stats.completed,
        rate: stats.completionRate,
        color: DueviaStatusColors.completed,
      ),
      (
        label: 'Upcoming',
        count: stats.upcoming,
        rate: stats.upcomingRate,
        color: colorScheme.secondary,
      ),
      (
        label: 'Due Soon',
        count: stats.dueSoon,
        rate: stats.dueSoonRate,
        color: DueviaStatusColors.dueSoon,
      ),
      (
        label: 'Overdue',
        count: stats.overdue,
        rate: stats.overdueRate,
        color: DueviaStatusColors.overdue,
      ),
    ];

    return Card(
      key: const Key('status_donut_chart_card'),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Deadlines by status', style: textTheme.titleMedium),
            const SizedBox(height: 16),
            Row(
              children: [
                SizedBox(
                  width: 124,
                  height: 124,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CustomPaint(
                        size: const Size(124, 124),
                        painter: _StatusDonutPainter(
                          segments: entries
                              .map((entry) => (entry.color, entry.count))
                              .toList(),
                          trackColor: colorScheme.surfaceContainerHighest,
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${stats.total}',
                            key: const Key('donut_total_value'),
                            style: textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'total',
                            style: textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    children: entries.map((entry) {
                      final percent = (entry.rate * 100).round();
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: entry.color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                entry.label,
                                style: textTheme.bodyMedium,
                              ),
                            ),
                            Text(
                              '${entry.count} ($percent%)',
                              style: textTheme.labelLarge?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusDonutPainter extends CustomPainter {
  _StatusDonutPainter({required this.segments, required this.trackColor});

  final List<(Color, int)> segments;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final total = segments.fold<int>(0, (sum, item) => sum + item.$2);
    final strokeWidth = 16.0;
    final rect = Rect.fromLTWH(
      strokeWidth / 2,
      strokeWidth / 2,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = trackColor;

    canvas.drawArc(rect, 0, math.pi * 2, false, trackPaint);
    if (total == 0) return;

    var startAngle = -math.pi / 2;
    for (final segment in segments) {
      if (segment.$2 <= 0) continue;
      final sweep = (segment.$2 / total) * math.pi * 2;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt
        ..color = segment.$1;
      canvas.drawArc(rect, startAngle, sweep, false, paint);
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _StatusDonutPainter oldDelegate) {
    if (oldDelegate.trackColor != trackColor ||
        oldDelegate.segments.length != segments.length) {
      return true;
    }
    for (var i = 0; i < segments.length; i++) {
      if (oldDelegate.segments[i].$1 != segments[i].$1 ||
          oldDelegate.segments[i].$2 != segments[i].$2) {
        return true;
      }
    }
    return false;
  }
}

class CategoryBarChartCard extends StatelessWidget {
  const CategoryBarChartCard({super.key, required this.stats});

  final DeadlineDashboardStats stats;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final maxCount = stats.categoryCounts.isEmpty
        ? 1
        : stats.categoryCounts.first.count;

    return Card(
      key: const Key('category_bar_chart_card'),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Deadlines by category', style: textTheme.titleMedium),
            const SizedBox(height: 14),
            if (stats.categoryCounts.isEmpty)
              Text(
                'Add deadlines to see category breakdown.',
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              )
            else
              ...stats.categoryCounts.map((item) {
                final fraction = item.count / maxCount;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.category,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            '${item.count}',
                            style: textTheme.labelLarge?.copyWith(
                              color: colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: fraction,
                          minHeight: 8,
                          backgroundColor: colorScheme.surfaceContainerHighest,
                          color: colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
