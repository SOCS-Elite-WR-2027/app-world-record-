import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../providers/theme_provider.dart';
import '../services/geofence_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/remindme_theme.dart';
import '../utils/constants.dart';
import '../widgets/section_header.dart';

/// Complete Settings screen featuring Notification Preferences, Location
/// Settings, Theme Selection, Privacy Information, and App Information.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.themeProvider,
  });

  final ThemeProvider themeProvider;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const _alertsKey = 'remindmethere_pref_alerts_v1';
  static const _geofenceAlertsKey = 'remindmethere_pref_location_alerts_v1';
  static const _soundKey = 'remindmethere_pref_sound_v1';
  static const _batterySaverKey = 'remindmethere_pref_battery_saver_v1';
  static const _defaultRadiusKey = 'remindmethere_pref_default_radius_v1';

  bool _reminderAlerts = true;
  bool _geofenceAlerts = true;
  bool _soundEnabled = true;
  bool _batterySaver = true;
  int _defaultRadius = AppConstants.defaultRadiusMeters;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _reminderAlerts = prefs.getBool(_alertsKey) ?? true;
      _geofenceAlerts = prefs.getBool(_geofenceAlertsKey) ?? true;
      _soundEnabled = prefs.getBool(_soundKey) ?? true;
      _batterySaver = prefs.getBool(_batterySaverKey) ?? true;
      _defaultRadius =
          prefs.getInt(_defaultRadiusKey) ?? AppConstants.defaultRadiusMeters;
    });
  }

  Future<void> _saveBool(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  Future<void> _saveRadius(int radius) async {
    setState(() => _defaultRadius = radius);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_defaultRadiusKey, radius);
  }

  void _showPrivacyDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.shield_outlined, color: AppColors.primaryBlue),
            SizedBox(width: AppSpacing.sm),
            Flexible(child: Text('Privacy Information')),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '• Offline-first storage: your reminders, saved places, and preferences are stored locally on this device.',
            ),
            SizedBox(height: AppSpacing.sm),
            Text(
              '• Demo Auth Mode: passwords are never stored, cached, or transmitted.',
            ),
            SizedBox(height: AppSpacing.sm),
            Text(
              '• Location privacy: location access is used only to trigger reminders at places you choose.',
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showBackgroundLocationDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(BackgroundLocationPolicy.androidGuidanceTitle),
        content: const Text(BackgroundLocationPolicy.androidGuidanceMessage),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: AppSpacing.screenPadding,
              children: [
                // 1. Notification Preferences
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
                          subtitle: const Text('Show local alerts when due'),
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
                          title: const Text('Arrival & departure triggers'),
                          subtitle: const Text(
                            'Alert when entering or leaving a zone',
                          ),
                          value: _geofenceAlerts,
                          onChanged: (val) {
                            setState(() => _geofenceAlerts = val);
                            _saveBool(_geofenceAlertsKey, val);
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

                // 2. Location Settings
                const SectionHeader(title: 'Location Settings'),
                const SizedBox(height: AppSpacing.sm),
                Container(
                  decoration: RemindMeTheme.cardDecoration(context),
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.lg,
                            AppSpacing.lg,
                            AppSpacing.lg,
                            AppSpacing.sm,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Default geofence radius (${_defaultRadius}m)',
                                style: textTheme.titleSmall,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Wrap(
                                spacing: AppSpacing.sm,
                                children:
                                    AppConstants.radiusPresetsMeters.map((r) {
                                  return ChoiceChip(
                                    label: Text('${r}m'),
                                    selected: _defaultRadius == r,
                                    onSelected: (_) => _saveRadius(r),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
                        const Divider(),
                        SwitchListTile(
                          secondary: Icon(
                            Icons.battery_saver_rounded,
                            color: colors.secondary,
                          ),
                          title: const Text('Battery-conscious monitoring'),
                          subtitle: const Text(
                            '50m distance filter • 2m balanced check',
                          ),
                          value: _batterySaver,
                          onChanged: (val) {
                            setState(() => _batterySaver = val);
                            _saveBool(_batterySaverKey, val);
                          },
                        ),
                        const Divider(),
                        ListTile(
                          leading: Icon(
                            Icons.my_location_rounded,
                            color: colors.primary,
                          ),
                          title: const Text('Background location policy'),
                          subtitle: const Text('Android 10+ permission rules'),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: _showBackgroundLocationDialog,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),

                // 3. Theme Selection
                const SectionHeader(title: 'Theme Selection'),
                const SizedBox(height: AppSpacing.sm),
                Container(
                  padding: AppSpacing.cardPadding,
                  decoration: RemindMeTheme.cardDecoration(context),
                  child: ListenableBuilder(
                    listenable: widget.themeProvider,
                    builder: (context, _) => SegmentedButton<ThemeMode>(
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
                ),
                const SizedBox(height: AppSpacing.xxl),

                // 4. Privacy Information
                const SectionHeader(title: 'Privacy Information'),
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
                            Icons.shield_outlined,
                            color: colors.primary,
                          ),
                          title: const Text('Data & privacy summary'),
                          subtitle: const Text(
                            'Offline-first • No passwords stored',
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: _showPrivacyDialog,
                        ),
                        const Divider(),
                        ListTile(
                          leading: Icon(
                            Icons.storage_outlined,
                            color: colors.secondary,
                          ),
                          title: const Text('Local device storage'),
                          subtitle: const Text(
                            'All reminders and saved places stay on this device.',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),

                // 5. App Information
                const SectionHeader(title: 'App Information'),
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
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.radiusSm),
                            ),
                            child: const Icon(
                              Icons.location_on_rounded,
                              size: 20,
                              color: AppColors.pureWhite,
                            ),
                          ),
                          title: const Text(AppConstants.appName),
                          subtitle: const Text(
                            'Never miss a task at the right place',
                          ),
                        ),
                        const Divider(),
                        const ListTile(
                          leading: Icon(Icons.info_outline_rounded),
                          title: Text('Version'),
                          trailing: Text('1.0.0'),
                        ),
                        const Divider(),
                        const ListTile(
                          leading: Icon(Icons.devices_rounded),
                          title: Text('Platform'),
                          trailing: Text('Android & Web'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
