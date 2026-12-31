import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/remindme_theme.dart';
import '../widgets/section_header.dart';

/// Shared reminders section for collaborating with family, friends, or teams.
class SharedRemindersScreen extends StatelessWidget {
  const SharedRemindersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    const sampleGroups = [
      (
        title: 'Family Errands',
        members: '3 members',
        count: 'Offline template',
        icon: Icons.home_outlined,
        color: AppColors.primaryBlue,
      ),
      (
        title: 'Project Team',
        members: '5 members',
        count: 'Offline template',
        icon: Icons.groups_outlined,
        color: AppColors.secondaryPurple,
      ),
    ];

    return SafeArea(
      child: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          Text('Shared Reminders', style: textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Coordinate location-based tasks with people you trust',
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.xl),

          Container(
            padding: AppSpacing.cardPaddingLarge,
            decoration: RemindMeTheme.heroDecoration(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.people_alt_outlined,
                  size: 32,
                  color: AppColors.pureWhite,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Share reminders effortlessly',
                  style: textTheme.titleLarge?.copyWith(
                    color: AppColors.pureWhite,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Create shared groups for groceries, trips, or team check-ins. Cloud sync can be connected later.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.pureWhite.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),

          const SectionHeader(title: 'Shared Lists Preview'),
          const SizedBox(height: AppSpacing.sm),

          ...sampleGroups.map(
            (group) => Container(
              margin: const EdgeInsets.only(bottom: AppSpacing.md),
              decoration: RemindMeTheme.cardDecoration(context),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  contentPadding: const EdgeInsets.all(AppSpacing.lg),
                  leading: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: group.color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                    child: Icon(group.icon, color: group.color),
                  ),
                  title: Text(group.title, style: textTheme.titleMedium),
                  subtitle: Text(
                    '${group.members} • ${group.count}',
                    style: textTheme.bodySmall,
                  ),
                  trailing: Icon(
                    Icons.chevron_right_rounded,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
