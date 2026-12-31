import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../providers/auth_provider.dart';
import '../providers/reminder_provider.dart';
import '../providers/theme_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/remindme_theme.dart';
import '../widgets/section_header.dart';
import 'settings_screen.dart';

/// Beautiful user profile screen featuring profile image/avatar picker,
/// name, email, live stats, account settings, notification preferences,
/// Light/Dark/System theme selector, and Logout option.
class ProfileScreen extends StatefulWidget {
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
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const _alertsKey = 'remindmethere_pref_alerts_v1';
  static const _locationAlertsKey = 'remindmethere_pref_location_alerts_v1';
  static const _soundKey = 'remindmethere_pref_sound_v1';
  static const _avatarIndexKey = 'remindmethere_pref_avatar_v1';

  bool _reminderAlerts = true;
  bool _locationAlerts = true;
  bool _soundEnabled = true;
  int _avatarIndex = 0;

  static const _avatarOptions = <({IconData icon, List<Color> colors})>[
    (
      icon: Icons.person_rounded,
      colors: [AppColors.primaryBlue, AppColors.secondaryPurple],
    ),
    (
      icon: Icons.location_on_rounded,
      colors: [Color(0xFF0EA5E9), AppColors.primaryBlue],
    ),
    (
      icon: Icons.notifications_active_rounded,
      colors: [AppColors.secondaryPurple, Color(0xFFEC4899)],
    ),
    (
      icon: Icons.explore_rounded,
      colors: [Color(0xFF10B981), AppColors.primaryBlue],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _reminderAlerts = prefs.getBool(_alertsKey) ?? true;
      _locationAlerts = prefs.getBool(_locationAlertsKey) ?? true;
      _soundEnabled = prefs.getBool(_soundKey) ?? true;
      _avatarIndex = (prefs.getInt(_avatarIndexKey) ?? 0)
          .clamp(0, _avatarOptions.length - 1);
    });
  }

  Future<void> _saveBool(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  Future<void> _pickAvatar() async {
    final selected = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.sm,
          AppSpacing.xl,
          AppSpacing.xxl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Choose profile avatar',
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(_avatarOptions.length, (index) {
                final option = _avatarOptions[index];
                final isSelected = index == _avatarIndex;
                return InkWell(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  onTap: () => Navigator.of(ctx).pop(index),
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: option.colors),
                      border: isSelected
                          ? Border.all(color: AppColors.pureWhite, width: 3)
                          : null,
                      boxShadow: isSelected
                          ? AppColors.primaryGlowShadow
                          : AppColors.lightCardShadow,
                    ),
                    child: Icon(
                      option.icon,
                      color: AppColors.pureWhite,
                      size: 30,
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );

    if (selected != null && mounted) {
      setState(() => _avatarIndex = selected);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_avatarIndexKey, selected);
    }
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout?'),
        content: const Text(
          'You will return to the login screen. Your local reminders stay saved on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      widget.onSignOut?.call();
    }
  }

  Future<void> _confirmClearData() async {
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
      await widget.reminderProvider.clearAllData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All local data cleared')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final user = widget.authProvider?.user;
    final displayName = user?.fullName ?? 'RemindMeThere User';
    final displayEmail = (user?.email.isNotEmpty ?? false)
        ? user!.email
        : 'offline@remindmethere.local';
    final avatar = _avatarOptions[_avatarIndex];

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
                    Text('Profile', style: textTheme.headlineMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Account, notifications, appearance, and local data',
                      style: textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              Container(
                decoration: RemindMeTheme.cardDecoration(
                  context,
                  radius: AppSpacing.radiusMd,
                ),
                child: IconButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      PageRouteBuilder<void>(
                        transitionDuration: const Duration(milliseconds: 300),
                        pageBuilder: (ctx, animation, secondaryAnimation) =>
                            SettingsScreen(themeProvider: widget.themeProvider),
                        transitionsBuilder:
                            (ctx, animation, secondaryAnimation, child) =>
                                FadeTransition(opacity: animation, child: child),
                      ),
                    );
                  },
                  icon: const Icon(
                    Icons.settings_outlined,
                    color: AppColors.primaryBlue,
                  ),
                  tooltip: 'Open settings',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),

          // Hero Profile Card with Avatar, Name, Email, and Stats
          Container(
            padding: AppSpacing.cardPaddingLarge,
            decoration: RemindMeTheme.heroDecoration(context),
            child: Column(
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: _pickAvatar,
                      child: SizedBox(
                        width: 72,
                        height: 72,
                        child: Stack(
                          children: [
                            Container(
                              width: 68,
                              height: 68,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(colors: avatar.colors),
                                border: Border.all(
                                  color: AppColors.pureWhite,
                                  width: 2.5,
                                ),
                              ),
                              child: Icon(
                                avatar.icon,
                                size: 34,
                                color: AppColors.pureWhite,
                              ),
                            ),
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: AppColors.pureWhite,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.2),
                                      blurRadius: 6,
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.edit_rounded,
                                  size: 13,
                                  color: AppColors.primaryBlue,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayName,
                            style: textTheme.titleLarge?.copyWith(
                              color: AppColors.pureWhite,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            displayEmail,
                            style: textTheme.bodySmall?.copyWith(
                              color:
                                  AppColors.pureWhite.withValues(alpha: 0.85),
                            ),
                          ),
                          if (widget.authProvider?.isDemoMode ?? false) ...[
                            const SizedBox(height: AppSpacing.sm),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    AppColors.pureWhite.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusPill,
                                ),
                              ),
                              child: Text(
                                'Demo Auth Mode',
                                style: textTheme.labelSmall?.copyWith(
                                  color: AppColors.pureWhite,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.md,
                    horizontal: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.pureWhite.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _ProfileStat(
                        label: 'Active',
                        value: '${widget.reminderProvider.activeReminders.length}',
                      ),
                      _ProfileStat(
                        label: 'Places',
                        value: '${widget.reminderProvider.places.length}',
                      ),
                      _ProfileStat(
                        label: 'Done',
                        value:
                            '${widget.reminderProvider.completedReminders.length}',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),

          // Theme Selection
          const SectionHeader(title: 'Theme Selection'),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: AppSpacing.cardPadding,
            decoration: RemindMeTheme.cardDecoration(context),
            child: SegmentedButton<ThemeMode>(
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
              selected: {widget.themeProvider.themeMode},
              onSelectionChanged: (selection) =>
                  widget.themeProvider.setThemeMode(selection.first),
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),

          // Notification Preferences
          const SectionHeader(title: 'Notification Preferences'),
          const SizedBox(height: AppSpacing.sm),
          Container(
            decoration: RemindMeTheme.cardDecoration(context),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  SwitchListTile(
                    secondary: Icon(
                      Icons.notifications_active_outlined,
                      color: colors.primary,
                    ),
                    title: const Text('Reminder alerts'),
                    subtitle: const Text('Notify when a reminder is due'),
                    value: _reminderAlerts,
                    onChanged: (val) {
                      setState(() => _reminderAlerts = val);
                      _saveBool(_alertsKey, val);
                    },
                  ),
                  const Divider(),
                  SwitchListTile(
                    secondary: Icon(
                      Icons.location_on_outlined,
                      color: colors.secondary,
                    ),
                    title: const Text('Location triggers'),
                    subtitle: const Text('Alert when entering a saved place'),
                    value: _locationAlerts,
                    onChanged: (val) {
                      setState(() => _locationAlerts = val);
                      _saveBool(_locationAlertsKey, val);
                    },
                  ),
                  const Divider(),
                  SwitchListTile(
                    secondary: Icon(
                      Icons.volume_up_outlined,
                      color: colors.primary,
                    ),
                    title: const Text('Sound & vibration'),
                    subtitle: const Text('Play alert chime and haptics'),
                    value: _soundEnabled,
                    onChanged: (val) {
                      setState(() => _soundEnabled = val);
                      _saveBool(_soundKey, val);
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),

          // Account Settings
          const SectionHeader(title: 'Account Settings'),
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
                    leading: Icon(
                      Icons.face_retouching_natural_outlined,
                      color: colors.primary,
                    ),
                    title: const Text('Change profile avatar'),
                    subtitle: const Text('Pick a custom gradient badge'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: _pickAvatar,
                  ),
                  const Divider(),
                  ListTile(
                    leading: Icon(
                      Icons.shield_outlined,
                      color: colors.secondary,
                    ),
                    title: const Text('Privacy & security'),
                    subtitle: const Text(
                      'Passwords are never stored in Demo Auth Mode.',
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    leading: Icon(
                      Icons.storage_outlined,
                      color: colors.primary,
                    ),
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
                    onTap: _confirmClearData,
                  ),
                ],
              ),
            ),
          ),

          if (widget.onSignOut != null) ...[
            const SizedBox(height: AppSpacing.xxl),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _confirmLogout,
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.error,
                  side: BorderSide(color: colors.error.withValues(alpha: 0.4)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Logout'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        Text(
          value,
          style: textTheme.titleLarge?.copyWith(color: AppColors.pureWhite),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: textTheme.labelSmall?.copyWith(
            color: AppColors.pureWhite.withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }
}
