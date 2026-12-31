import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/reminder_category.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Smooth custom-painted donut chart showing Completed vs Pending reminders.
class CompletionDonutChart extends StatelessWidget {
  const CompletionDonutChart({
    super.key,
    required this.completed,
    required this.pending,
    this.size = 152,
  });

  final int completed;
  final int pending;
  final double size;

  @override
  Widget build(BuildContext context) {
    final total = completed + pending;
    final ratio = total == 0 ? 0.0 : completed / total;
    final percent = (ratio * 100).round();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final trackColor = isDark
        ? AppColors.darkSurfaceVariant
        : AppColors.lightSurfaceVariant;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _DonutPainter(
              completedRatio: ratio,
              hasData: total > 0,
              trackColor: trackColor,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$percent%',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              Text(
                'Complete',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({
    required this.completedRatio,
    required this.hasData,
    required this.trackColor,
  });

  final double completedRatio;
  final bool hasData;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 16.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = hasData ? AppColors.primaryBlue.withValues(alpha: 0.25) : trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    if (hasData && completedRatio > 0) {
      final completedPaint = Paint()
        ..color = AppColors.success
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      final sweep = 2 * math.pi * completedRatio.clamp(0.0, 1.0);
      canvas.drawArc(rect, -math.pi / 2, sweep, false, completedPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.completedRatio != completedRatio ||
      oldDelegate.hasData != hasData ||
      oldDelegate.trackColor != trackColor;
}

/// Horizontal category statistics bar chart using each category's icon & color.
class CategoryBarChart extends StatelessWidget {
  const CategoryBarChart({
    super.key,
    required this.countsByCategory,
    required this.totalReminders,
  });

  final Map<ReminderCategory, int> countsByCategory;
  final int totalReminders;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final trackColor = isDark
        ? AppColors.darkSurfaceVariant
        : AppColors.lightSurfaceVariant;

    return Column(
      children: ReminderCategory.values.map((category) {
        final count = countsByCategory[category] ?? 0;
        final ratio = totalReminders == 0 ? 0.0 : count / totalReminders;
        final percent = (ratio * 100).round();

        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: category.color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    ),
                    child: Icon(category.icon, size: 16, color: category.color),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(category.label, style: textTheme.titleSmall),
                  ),
                  Text(
                    '$count ($percent%)',
                    style: textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 8,
                  backgroundColor: trackColor,
                  valueColor: AlwaysStoppedAnimation<Color>(category.color),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
