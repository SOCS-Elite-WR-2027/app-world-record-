import 'package:material_ui/material_ui.dart';

import '../models/reminder.dart';
import '../providers/auth_provider.dart';
import '../providers/reminder_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/remindme_theme.dart';
import '../utils/date_formatter.dart';
import '../widgets/app_feedback_widgets.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/reminder_actions.dart';
import '../widgets/reminder_card.dart';
import '../widgets/section_header.dart';
import 'analytics_screen.dart';
import 'calendar_screen.dart';

/// Responsive overview dashboard for RemindMeThere featuring greeting,
/// current date, location status, reminder statistics, quick actions,
/// and upcoming reminders preview.
class RemindMeDashboardScreen extends StatelessWidget {
  const RemindMeDashboardScreen({
    super.key,
    required this.reminderProvider,
    required this.onNavigateTab,
    required this.onQuickAdd,
    this.authProvider,
  });

  final ReminderProvider reminderProvider;
  final ValueChanged<int> onNavigateTab;
  final VoidCallback onQuickAdd;
  final AuthProvider? authProvider;

  static const _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  String _greeting(DateTime now) {
    final hour = now.hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String _displayFirstName() {
    final fullName = authProvider?.user?.fullName.trim() ?? '';
    if (fullName.isEmpty) return 'there';
    return fullName.split(' ').first;
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dateLabel =
        '${_weekdays[now.weekday - 1]}, ${DateFormatter.formatShortDate(now)}';
    final active = reminderProvider.activeReminders;
    final completed = reminderProvider.completedReminders;
    final places = reminderProvider.places;
    final highPriorityCount =
        active.where((r) => r.priority == ReminderPriority.high).length;

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 720;

          final header = _DashboardHeader(
            greeting: '${_greeting(now)}, ${_displayFirstName()}',
            dateLabel: dateLabel,
            onQuickAdd: onQuickAdd,
            onOpenCalendar: () {
              Navigator.of(context).push(
                PageRouteBuilder<void>(
                  transitionDuration: const Duration(milliseconds: 320),
                  pageBuilder: (ctx, animation, secondaryAnimation) =>
                      CalendarScreen(reminderProvider: reminderProvider),
                  transitionsBuilder:
                      (ctx, animation, secondaryAnimation, child) =>
                          FadeTransition(opacity: animation, child: child),
                ),
              );
            },
            onOpenAnalytics: () {
              Navigator.of(context).push(
                PageRouteBuilder<void>(
                  transitionDuration: const Duration(milliseconds: 320),
                  pageBuilder: (ctx, animation, secondaryAnimation) =>
                      AnalyticsScreen(reminderProvider: reminderProvider),
                  transitionsBuilder:
                      (ctx, animation, secondaryAnimation, child) =>
                          FadeTransition(opacity: animation, child: child),
                ),
              );
            },
          );

          final heroCard = _HeroStatusCard(
            activeCount: active.length,
            placesCount: places.length,
            onQuickAdd: onQuickAdd,
            onOpenMap: () => onNavigateTab(2),
          );

          final statsGrid = _StatsGrid(
            isWide: isWide,
            activeCount: active.length,
            highPriorityCount: highPriorityCount,
            placesCount: places.length,
            completedCount: completed.length,
            onNavigateTab: onNavigateTab,
          );

          final quickActions = _QuickActionsRow(
            onQuickAdd: onQuickAdd,
            onNavigateTab: onNavigateTab,
          );

          final upcomingSection = _UpcomingSection(
            activeReminders: active,
            reminderProvider: reminderProvider,
            onQuickAdd: onQuickAdd,
            onViewAll: () => onNavigateTab(1),
          );

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: ListView(
                padding: AppSpacing.screenPadding,
                children: [
                  header,
                  const SizedBox(height: AppSpacing.xl),
                  if (isWide)
                    AnimatedEntrance(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 5,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                heroCard,
                                const SizedBox(height: AppSpacing.xl),
                                statsGrid,
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xl),
                          Expanded(
                            flex: 6,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                quickActions,
                                const SizedBox(height: AppSpacing.xl),
                                upcomingSection,
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    AnimatedEntrance(child: heroCard),
                    const SizedBox(height: AppSpacing.xl),
                    AnimatedEntrance(
                      duration: const Duration(milliseconds: 420),
                      child: statsGrid,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AnimatedEntrance(
                      duration: const Duration(milliseconds: 480),
                      child: quickActions,
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    upcomingSection,
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({
    required this.greeting,
    required this.dateLabel,
    required this.onQuickAdd,
    required this.onOpenCalendar,
    required this.onOpenAnalytics,
  });

  final String greeting;
  final String dateLabel;
  final VoidCallback onQuickAdd;
  final VoidCallback onOpenCalendar;
  final VoidCallback onOpenAnalytics;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(greeting, style: textTheme.headlineMedium),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 14,
                    color: AppColors.primaryBlue,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      dateLabel,
                      style: textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Container(
          decoration: RemindMeTheme.cardDecoration(
            context,
            radius: AppSpacing.radiusMd,
          ),
          child: IconButton(
            onPressed: onOpenCalendar,
            icon: const Icon(
              Icons.calendar_month_rounded,
              color: AppColors.primaryBlue,
            ),
            tooltip: 'Open calendar',
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Container(
          decoration: RemindMeTheme.cardDecoration(
            context,
            radius: AppSpacing.radiusMd,
          ),
          child: IconButton(
            onPressed: onOpenAnalytics,
            icon: const Icon(
              Icons.bar_chart_rounded,
              color: AppColors.secondaryPurple,
            ),
            tooltip: 'View analytics',
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Container(
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            boxShadow: AppColors.primaryGlowShadow,
          ),
          child: IconButton(
            onPressed: onQuickAdd,
            icon: const Icon(Icons.add_rounded, color: AppColors.pureWhite),
            tooltip: 'Add reminder',
          ),
        ),
      ],
    );
  }
}

class _HeroStatusCard extends StatelessWidget {
  const _HeroStatusCard({
    required this.activeCount,
    required this.placesCount,
    required this.onQuickAdd,
    required this.onOpenMap,
  });

  final int activeCount;
  final int placesCount;
  final VoidCallback onQuickAdd;
  final VoidCallback onOpenMap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final locationLabel = placesCount == 0
        ? 'Offline location mode • No zones saved yet'
        : 'Offline location mode • $placesCount saved zone${placesCount == 1 ? '' : 's'}';

    return Container(
      padding: AppSpacing.cardPaddingLarge,
      decoration: RemindMeTheme.heroDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Location status pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.pureWhite.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.my_location_rounded,
                  size: 14,
                  color: AppColors.pureWhite,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    locationLabel,
                    style: textTheme.labelSmall?.copyWith(
                      color: AppColors.pureWhite,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            activeCount == 0
                ? 'You are all caught up today'
                : '$activeCount active reminder${activeCount == 1 ? '' : 's'} ready',
            style: textTheme.headlineSmall?.copyWith(
              color: AppColors.pureWhite,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Stay organized with smart time and place-tagged reminders.',
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.pureWhite.withValues(alpha: 0.85),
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
                onPressed: onOpenMap,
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
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({
    required this.isWide,
    required this.activeCount,
    required this.highPriorityCount,
    required this.placesCount,
    required this.completedCount,
    required this.onNavigateTab,
  });

  final bool isWide;
  final int activeCount;
  final int highPriorityCount;
  final int placesCount;
  final int completedCount;
  final ValueChanged<int> onNavigateTab;

  @override
  Widget build(BuildContext context) {
    final cards = [
      _StatCard(
        icon: Icons.notifications_active_outlined,
        label: 'Active',
        value: '$activeCount',
        accent: AppColors.primaryBlue,
        onTap: () => onNavigateTab(1),
      ),
      _StatCard(
        icon: Icons.priority_high_rounded,
        label: 'High Priority',
        value: '$highPriorityCount',
        accent: AppColors.priorityHigh,
        onTap: () => onNavigateTab(1),
      ),
      _StatCard(
        icon: Icons.place_outlined,
        label: 'Saved Places',
        value: '$placesCount',
        accent: AppColors.secondaryPurple,
        onTap: () => onNavigateTab(2),
      ),
      _StatCard(
        icon: Icons.check_circle_outline,
        label: 'Completed',
        value: '$completedCount',
        accent: AppColors.success,
        onTap: () => onNavigateTab(1),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Reminder Statistics'),
        const SizedBox(height: AppSpacing.sm),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: AppSpacing.md,
          crossAxisSpacing: AppSpacing.md,
          childAspectRatio: isWide ? 1.7 : 1.55,
          children: cards,
        ),
      ],
    );
  }
}

class _QuickActionsRow extends StatelessWidget {
  const _QuickActionsRow({
    required this.onQuickAdd,
    required this.onNavigateTab,
  });

  final VoidCallback onQuickAdd;
  final ValueChanged<int> onNavigateTab;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Quick Actions'),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: _QuickActionTile(
                icon: Icons.add_alert_rounded,
                label: 'Add',
                color: AppColors.primaryBlue,
                onTap: onQuickAdd,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _QuickActionTile(
                icon: Icons.location_on_rounded,
                label: 'Places',
                color: AppColors.secondaryPurple,
                onTap: () => onNavigateTab(2),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _QuickActionTile(
                icon: Icons.people_rounded,
                label: 'Shared',
                color: AppColors.info,
                onTap: () => onNavigateTab(3),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _QuickActionTile(
                icon: Icons.person_rounded,
                label: 'Profile',
                color: AppColors.success,
                onTap: () => onNavigateTab(4),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: RemindMeTheme.cardDecoration(context),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: AppSpacing.md,
              horizontal: AppSpacing.xs,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: Icon(icon, size: 20, color: color),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _UpcomingSection extends StatelessWidget {
  const _UpcomingSection({
    required this.activeReminders,
    required this.reminderProvider,
    required this.onQuickAdd,
    required this.onViewAll,
  });

  final List<Reminder> activeReminders;
  final ReminderProvider reminderProvider;
  final VoidCallback onQuickAdd;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Upcoming Reminders',
          trailing: TextButton(
            onPressed: onViewAll,
            child: const Text('View all'),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (activeReminders.isEmpty)
          Container(
            decoration: RemindMeTheme.cardDecoration(context),
            child: EmptyStateView(
              icon: Icons.inbox_outlined,
              title: 'All clear!',
              subtitle:
                  'Tap "New reminder" to create a time or place-based reminder.',
              action: FilledButton.icon(
                onPressed: onQuickAdd,
                icon: const Icon(Icons.add),
                label: const Text('Add reminder'),
              ),
            ),
          )
        else
          ...activeReminders.take(3).map(
                (reminder) => ReminderCard(
                  reminder: reminder,
                  onToggleComplete: () =>
                      reminderProvider.toggleComplete(reminder.id),
                  onRestore: () =>
                      reminderProvider.restoreReminder(reminder.id),
                  onEdit: () => openEditReminderScreen(
                    context,
                    reminderProvider,
                    reminder,
                  ),
                  onDelete: () => confirmAndDeleteReminder(
                    context,
                    reminderProvider,
                    reminder,
                  ),
                ),
              ),
      ],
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
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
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
                        color: accent.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                      ),
                      child: Icon(icon, size: 18, color: accent),
                    ),
                    Text(value, style: textTheme.headlineSmall),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  label,
                  style: textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
