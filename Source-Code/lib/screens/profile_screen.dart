import 'package:material_ui/material_ui.dart';

import '../providers/auth_provider.dart';
import '../providers/reminder_provider.dart';
import '../providers/theme_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/remindme_theme.dart';
import '../widgets/section_header.dart';

/// User profile, live stats, and Light / Dark / System theme settings.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.reminderProvider,
    required this.themeProvider,
    this.authProvider,
    this.onSignOut,
  });

  final ReminderProvider reminderProvider;
  final ThemeProvider themeProvider;
  final AuthProvider? authProvider;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      child: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          Text('Profile', style: textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Preferences, appearance, and local data',
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.xl),

          // Profile summary card
          Container(
            padding: AppSpacing.cardPaddingLarge,
            decoration: RemindMeTheme.cardDecoration(context),
            child: Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    boxShadow: AppColors.primaryGlowShadow,
                  ),
                  child: const Icon(
                    Icons.person_outline_rounded,
                    size: 30,
                    color: AppColors.pureWhite,
                  ),
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        authProvider?.user?.fullName ?? 'RemindMeThere User',
                        style: textTheme.titleLarge,
                      ),
                      const SizedBox(height: 2),
                      if (authProvider?.user?.email.isNotEmpty ?? false)
                        Text(
                          authProvider!.user!.email,
                          style: textTheme.bodySmall,
                        ),
                      Text(
                        '${reminderProvider.activeReminders.length} active • ${reminderProvider.places.length} saved places',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (authProvider?.isDemoMode ?? false) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: colors.secondaryContainer,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: colors.onSecondaryContainer,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'Demo Authentication Mode • No real passwords stored',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onSecondaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xxl),

          const SectionHeader(title: 'Appearance'),
          const SizedBox(height: AppSpacing.sm),

          Container(
            padding: AppSpacing.cardPadding,
            decoration: RemindMeTheme.cardDecoration(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Theme mode', style: textTheme.titleMedium),
                const SizedBox(height: AppSpacing.md),
                SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.light,
                      icon: Icon(Icons.light_mode_outlined),
                      label: Text('Light'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      icon: Icon(Icons.dark_mode_outlined),
                      label: Text('Dark'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.system,
                      icon: Icon(Icons.brightness_auto_outlined),
                      label: Text('System'),
                    ),
                  ],
                  selected: {themeProvider.themeMode},
                  onSelectionChanged: (selection) =>
                      themeProvider.setThemeMode(selection.first),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),

          const SectionHeader(title: 'Storage & Data'),
          const SizedBox(height: AppSpacing.sm),

          Container(
            decoration: RemindMeTheme.cardDecoration(context),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  ListTile(
                    leading:
                        Icon(Icons.storage_outlined, color: colors.primary),
                    title: const Text('Offline-first storage'),
                    subtitle: const Text(
                      'All reminders and places are stored locally on your device.',
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    leading: Icon(
                      Icons.delete_sweep_outlined,
                      color: colors.error,
                    ),
                    title: Text(
                      'Clear all local data',
                      style: TextStyle(color: colors.error),
                    ),
                    onTap: () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Clear all data?'),
                          content: const Text(
                            'This removes all locally saved reminders and places.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(ctx).pop(false),
                              child: const Text('Cancel'),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.of(ctx).pop(true),
                              child: const Text('Clear'),
                            ),
                          ],
                        ),
                      );
                      if (confirmed == true) {
                        await reminderProvider.clearAllData();
                      }
                    },
                  ),
                  if (onSignOut != null) ...[
                    const Divider(),
                    ListTile(
                      leading: Icon(
                        Icons.logout_rounded,
                        color: colors.primary,
                      ),
                      title: const Text('Sign out'),
                      onTap: onSignOut,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
