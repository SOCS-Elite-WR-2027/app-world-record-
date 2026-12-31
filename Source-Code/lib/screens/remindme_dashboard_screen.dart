import 'package:material_ui/material_ui.dart';

import '../providers/reminder_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/remindme_theme.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/reminder_card.dart';
import '../widgets/section_header.dart';

/// Main overview dashboard for RemindMeThere.
class RemindMeDashboardScreen extends StatelessWidget {
  const RemindMeDashboardScreen({
    super.key,
    required this.reminderProvider,
    required this.onNavigateTab,
    required this.onQuickAdd,
  });

  final ReminderProvider reminderProvider;
  final ValueChanged<int> onNavigateTab;
  final VoidCallback onQuickAdd;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final active = reminderProvider.activeReminders;
    final completed = reminderProvider.completedReminders;
    final places = reminderProvider.places;

    return SafeArea(
      child: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('RemindMeThere', style: textTheme.headlineMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Smart reminders at the right place & time',
                      style: textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  boxShadow: AppColors.primaryGlowShadow,
                ),
                child: IconButton(
                  onPressed: onQuickAdd,
                  icon: const Icon(Icons.add, color: AppColors.pureWhite),
                  tooltip: 'Add reminder',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),

          // Hero gradient card
          Container(
            padding: AppSpacing.cardPaddingLarge,
            decoration: RemindMeTheme.heroDecoration(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'READY FOR TODAY',
                  style: textTheme.labelMedium?.copyWith(
                    color: AppColors.pureWhite.withValues(alpha: 0.8),
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  active.isEmpty
                      ? 'Stay on top of your day effortlessly'
                      : '${active.length} active reminder${active.length == 1 ? '' : 's'} waiting',
                  style: textTheme.headlineSmall?.copyWith(
                    color: AppColors.pureWhite,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    FilledButton.icon(
                      onPressed: onQuickAdd,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.pureWhite,
                        foregroundColor: AppColors.primaryBlue,
                      ),
                      icon: const Icon(Icons.add_alert_outlined, size: 18),
                      label: const Text('New reminder'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => onNavigateTab(2),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.pureWhite,
                        side: BorderSide(
                          color: AppColors.pureWhite.withValues(alpha: 0.45),
                        ),
                      ),
                      icon: const Icon(Icons.map_outlined, size: 18),
                      label: const Text('Open map'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          // Stats row
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.notifications_active_outlined,
                  label: 'Active',
                  value: '${active.length}',
                  accent: AppColors.primaryBlue,
                  onTap: () => onNavigateTab(1),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: _StatCard(
                  icon: Icons.place_outlined,
                  label: 'Places',
                  value: '${places.length}',
                  accent: AppColors.secondaryPurple,
                  onTap: () => onNavigateTab(2),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: _StatCard(
                  icon: Icons.check_circle_outline,
                  label: 'Done',
                  value: '${completed.length}',
                  accent: AppColors.success,
                  onTap: () => onNavigateTab(1),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),

          SectionHeader(
            title: 'Upcoming Reminders',
            trailing: TextButton(
              onPressed: () => onNavigateTab(1),
              child: const Text('View all'),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),

          if (active.isEmpty)
            Container(
              decoration: RemindMeTheme.cardDecoration(context),
              child: EmptyStateView(
                icon: Icons.inbox_outlined,
                title: 'All clear!',
                subtitle:
                    'Tap "New reminder" to add a time or place-based reminder.',
                action: FilledButton.icon(
                  onPressed: onQuickAdd,
                  icon: const Icon(Icons.add),
                  label: const Text('Add reminder'),
                ),
              ),
            )
          else
            ...active.take(3).map(
                  (reminder) => ReminderCard(
                    reminder: reminder,
                    onToggleComplete: () =>
                        reminderProvider.toggleComplete(reminder.id),
                    onDelete: () =>
                        reminderProvider.deleteReminder(reminder.id),
                  ),
                ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      decoration: RemindMeTheme.cardDecoration(context),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                  child: Icon(icon, size: 18, color: accent),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(value, style: textTheme.headlineSmall),
                const SizedBox(height: 2),
                Text(label, style: textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
