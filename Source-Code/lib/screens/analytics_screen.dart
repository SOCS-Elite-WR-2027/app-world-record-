import 'package:material_ui/material_ui.dart';

import '../models/reminder.dart';
import '../models/reminder_category.dart';
import '../providers/reminder_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/remindme_theme.dart';
import '../widgets/analytics_charts.dart';
import '../widgets/section_header.dart';

/// Analytics dashboard showing total reminders, completed vs pending tasks,
/// completion donut chart, priority counts, and category statistics bar chart.
class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({
    super.key,
    required this.reminderProvider,
  });

  final ReminderProvider reminderProvider;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final all = reminderProvider.reminders;
    final total = all.length;
    final completed = all.where((r) => r.isCompleted).length;
    final pending = total - completed;
    final rate = total == 0 ? 0 : ((completed / total) * 100).round();

    final highCount =
        all.where((r) => r.priority == ReminderPriority.high).length;
    final mediumCount =
        all.where((r) => r.priority == ReminderPriority.medium).length;
    final lowCount =
        all.where((r) => r.priority == ReminderPriority.low).length;

    final countsByCategory = <ReminderCategory, int>{
      for (final category in ReminderCategory.values)
        category: all.where((r) => r.category == category).length,
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Analytics')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: ListView(
              padding: AppSpacing.screenPadding,
              children: [
                // Hero summary banner
                Container(
                  padding: AppSpacing.cardPaddingLarge,
                  decoration: RemindMeTheme.heroDecoration(context),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PRODUCTIVITY OVERVIEW',
                        style: textTheme.labelMedium?.copyWith(
                          color: AppColors.pureWhite.withValues(alpha: 0.8),
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        total == 0
                            ? 'Add reminders to see your insights'
                            : '$rate% of your reminders completed',
                        style: textTheme.headlineSmall?.copyWith(
                          color: AppColors.pureWhite,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '$completed completed • $pending pending across ${ReminderCategory.values.length} categories',
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.pureWhite.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                // 2x2 Summary Stat Cards
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: AppSpacing.md,
                  crossAxisSpacing: AppSpacing.md,
                  childAspectRatio: 1.75,
                  children: [
                    _MetricCard(
                      label: 'Total Reminders',
                      value: '$total',
                      icon: Icons.layers_outlined,
                      color: AppColors.secondaryPurple,
                    ),
                    _MetricCard(
                      label: 'Completed Tasks',
                      value: '$completed',
                      icon: Icons.check_circle_outline_rounded,
                      color: AppColors.success,
                    ),
                    _MetricCard(
                      label: 'Pending Tasks',
                      value: '$pending',
                      icon: Icons.timelapse_rounded,
                      color: AppColors.primaryBlue,
                    ),
                    _MetricCard(
                      label: 'Completion Rate',
                      value: '$rate%',
                      icon: Icons.trending_up_rounded,
                      color: const Color(0xFF06B6D4),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxl),

                // Completion Donut Chart card
                const SectionHeader(title: 'Completion Breakdown'),
                const SizedBox(height: AppSpacing.sm),
                Container(
                  padding: AppSpacing.cardPaddingLarge,
                  decoration: RemindMeTheme.cardDecoration(context),
                  child: Row(
                    children: [
                      CompletionDonutChart(
                        completed: completed,
                        pending: pending,
                      ),
                      const SizedBox(width: AppSpacing.xl),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _LegendRow(
                              label: 'Completed',
                              count: completed,
                              color: AppColors.success,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            _LegendRow(
                              label: 'Pending',
                              count: pending,
                              color:
                                  AppColors.primaryBlue.withValues(alpha: 0.45),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            const Divider(),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              'Total: $total',
                              style: textTheme.titleSmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),

                // Category Statistics Bar Chart card
                const SectionHeader(title: 'Category Statistics'),
                const SizedBox(height: AppSpacing.sm),
                Container(
                  padding: AppSpacing.cardPaddingLarge,
                  decoration: RemindMeTheme.cardDecoration(context),
                  child: CategoryBarChart(
                    countsByCategory: countsByCategory,
                    totalReminders: total,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),

                // Priority Breakdown row
                const SectionHeader(title: 'Priority Distribution'),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: _PrioritySummaryTile(
                        label: 'High',
                        count: highCount,
                        color: AppColors.priorityHigh,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _PrioritySummaryTile(
                        label: 'Medium',
                        count: mediumCount,
                        color: AppColors.priorityMedium,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _PrioritySummaryTile(
                        label: 'Low',
                        count: lowCount,
                        color: AppColors.priorityLow,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: AppSpacing.cardPadding,
      decoration: RemindMeTheme.cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              Text(value, style: textTheme.headlineSmall),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ),
        Text(
          '$count',
          style: Theme.of(context).textTheme.titleSmall,
        ),
      ],
    );
  }
}

class _PrioritySummaryTile extends StatelessWidget {
  const _PrioritySummaryTile({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.lg,
        horizontal: AppSpacing.sm,
      ),
      decoration: RemindMeTheme.cardDecoration(context),
      child: Column(
        children: [
          Text(
            '$count',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: color,
                ),
          ),
          const SizedBox(height: 2),
          Text(label, style: Theme.of(context).textTheme.labelMedium),
        ],
      ),
    );
  }
}
