import 'package:material_ui/material_ui.dart';

import 'models/reminder.dart';
import 'providers/reminder_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/login_screen.dart';
import 'screens/map_reminders_screen.dart';
import 'screens/my_reminders_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/register_screen.dart';
import 'screens/remindme_dashboard_screen.dart';
import 'screens/shared_reminders_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/app_spacing.dart';
import 'theme/remindme_theme.dart';
import 'utils/constants.dart';
import 'widgets/remindme_bottom_nav.dart';

/// Root widget for RemindMeThere featuring animated Splash -> Login -> 5-tab shell.
class RemindMeThereApp extends StatefulWidget {
  const RemindMeThereApp({
    super.key,
    this.reminderProvider,
    this.themeProvider,
    this.showSplash = true,
  });

  final ReminderProvider? reminderProvider;
  final ThemeProvider? themeProvider;
  final bool showSplash;

  @override
  State<RemindMeThereApp> createState() => _RemindMeThereAppState();
}

class _RemindMeThereAppState extends State<RemindMeThereApp> {
  late final ReminderProvider _reminderProvider;
  late final ThemeProvider _themeProvider;

  @override
  void initState() {
    super.initState();
    _reminderProvider = widget.reminderProvider ?? ReminderProvider();
    _themeProvider = widget.themeProvider ?? ThemeProvider();
    _reminderProvider.loadAll();
    _themeProvider.load();
  }

  @override
  void dispose() {
    if (widget.reminderProvider == null) _reminderProvider.dispose();
    if (widget.themeProvider == null) _themeProvider.dispose();
    super.dispose();
  }

  Widget _buildShell() {
    return RemindMeShell(
      reminderProvider: _reminderProvider,
      themeProvider: _themeProvider,
    );
  }

  void _enterShell(BuildContext context) {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 520),
        pageBuilder: (context, animation, secondaryAnimation) => _buildShell(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.04),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  Widget _buildLogin(BuildContext context) {
    return LoginScreen(
      onAuthenticated: () => _enterShell(context),
      onOpenRegister: () {
        Navigator.of(context).push(
          PageRouteBuilder<void>(
            transitionDuration: const Duration(milliseconds: 420),
            pageBuilder: (ctx, animation, secondaryAnimation) => RegisterScreen(
              onRegistered: () {
                Navigator.of(ctx).popUntil((route) => route.isFirst);
                _enterShell(ctx);
              },
              onBackToLogin: () => Navigator.of(ctx).pop(),
            ),
            transitionsBuilder: (ctx, animation, secondaryAnimation, child) {
              final curved = CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              );
              return FadeTransition(
                opacity: curved,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.06, 0),
                    end: Offset.zero,
                  ).animate(curved),
                  child: child,
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_reminderProvider, _themeProvider]),
      builder: (context, _) {
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: RemindMeTheme.light,
          darkTheme: RemindMeTheme.dark,
          themeMode: _themeProvider.themeMode,
          home: widget.showSplash
              ? SplashScreen(nextScreenBuilder: _buildLogin)
              : _buildShell(),
        );
      },
    );
  }
}

/// Main 5-tab application shell with animated bottom navigation.
class RemindMeShell extends StatefulWidget {
  const RemindMeShell({
    super.key,
    required this.reminderProvider,
    required this.themeProvider,
  });

  final ReminderProvider reminderProvider;
  final ThemeProvider themeProvider;

  @override
  State<RemindMeShell> createState() => _RemindMeShellState();
}

class _RemindMeShellState extends State<RemindMeShell> {
  int _selectedIndex = 0;

  static const _navItems = <NavDestinationItem>[
    NavDestinationItem(
      label: 'Dashboard',
      icon: Icons.dashboard_outlined,
      selectedIcon: Icons.dashboard_rounded,
    ),
    NavDestinationItem(
      label: 'Reminders',
      icon: Icons.notifications_outlined,
      selectedIcon: Icons.notifications_rounded,
    ),
    NavDestinationItem(
      label: 'Map',
      icon: Icons.map_outlined,
      selectedIcon: Icons.map_rounded,
    ),
    NavDestinationItem(
      label: 'Shared',
      icon: Icons.people_outline_rounded,
      selectedIcon: Icons.people_rounded,
    ),
    NavDestinationItem(
      label: 'Profile',
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
    ),
  ];

  void _openQuickAddSheet(BuildContext sheetContext) {
    final titleController = TextEditingController();
    final noteController = TextEditingController();
    final placeController = TextEditingController();
    ReminderPriority selectedPriority = ReminderPriority.medium;

    showModalBottomSheet<void>(
      context: sheetContext,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
          return Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.sm,
              AppSpacing.xl,
              AppSpacing.xl + bottomInset,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'New Reminder',
                  style: Theme.of(ctx).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.lg),
                TextField(
                  controller: titleController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    hintText: 'e.g. Pick up groceries',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: noteController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Note (optional)',
                    hintText: 'Milk, fruit, coffee',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: placeController,
                  decoration: const InputDecoration(
                    labelText: 'Place label (optional)',
                    hintText: 'e.g. Supermarket',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: ReminderPriority.values.map((priority) {
                    return ChoiceChip(
                      label: Text(
                        priority.name[0].toUpperCase() +
                            priority.name.substring(1),
                      ),
                      selected: selectedPriority == priority,
                      onSelected: (_) =>
                          setSheetState(() => selectedPriority = priority),
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSpacing.lg),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      final title = titleController.text.trim();
                      if (title.isEmpty) return;
                      final placeText = placeController.text.trim();
                      widget.reminderProvider.addReminder(
                        Reminder(
                          id: DateTime.now().microsecondsSinceEpoch.toString(),
                          title: title,
                          note: noteController.text.trim(),
                          placeName: placeText.isEmpty ? null : placeText,
                          priority: selectedPriority,
                          createdAt: DateTime.now(),
                        ),
                      );
                      Navigator.of(ctx).pop();
                    },
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Save reminder'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildActiveScreen(BuildContext scaffoldContext) {
    switch (_selectedIndex) {
      case 0:
        return RemindMeDashboardScreen(
          key: const ValueKey('tab_dashboard'),
          reminderProvider: widget.reminderProvider,
          onNavigateTab: (index) => setState(() => _selectedIndex = index),
          onQuickAdd: () => _openQuickAddSheet(scaffoldContext),
        );
      case 1:
        return MyRemindersScreen(
          key: const ValueKey('tab_reminders'),
          reminderProvider: widget.reminderProvider,
          onQuickAdd: () => _openQuickAddSheet(scaffoldContext),
        );
      case 2:
        return MapRemindersScreen(
          key: const ValueKey('tab_map'),
          reminderProvider: widget.reminderProvider,
        );
      case 3:
        return const SharedRemindersScreen(
          key: ValueKey('tab_shared'),
        );
      default:
        return ProfileScreen(
          key: const ValueKey('tab_profile'),
          reminderProvider: widget.reminderProvider,
          themeProvider: widget.themeProvider,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          final offsetAnimation = Tween<Offset>(
            begin: const Offset(0, 0.03),
            end: Offset.zero,
          ).animate(animation);
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: offsetAnimation,
              child: child,
            ),
          );
        },
        child: _buildActiveScreen(context),
      ),
      bottomNavigationBar: RemindMeBottomNav(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        items: _navItems,
      ),
    );
  }
}
