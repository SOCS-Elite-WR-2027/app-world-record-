import 'package:material_ui/material_ui.dart';

import 'providers/auth_provider.dart';
import 'providers/location_permission_provider.dart';
import 'providers/location_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/reminder_provider.dart';
import 'providers/shared_reminder_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/add_reminder_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/login_screen.dart';
import 'screens/map_reminders_screen.dart';
import 'screens/my_reminders_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/register_screen.dart';
import 'screens/remindme_dashboard_screen.dart';
import 'screens/shared_reminders_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/remindme_theme.dart';
import 'utils/constants.dart';
import 'widgets/remindme_bottom_nav.dart';

/// Root widget for RemindMeThere featuring animated Splash -> Login -> 5-tab shell.
class RemindMeThereApp extends StatefulWidget {
  const RemindMeThereApp({
    super.key,
    this.authProvider,
    this.reminderProvider,
    this.themeProvider,
    this.showSplash = true,
  });

  final AuthProvider? authProvider;
  final ReminderProvider? reminderProvider;
  final ThemeProvider? themeProvider;
  final bool showSplash;

  @override
  State<RemindMeThereApp> createState() => _RemindMeThereAppState();
}

class _RemindMeThereAppState extends State<RemindMeThereApp> {
  late final AuthProvider _authProvider;
  late final LocationPermissionProvider _locationPermissionProvider;
  late final LocationProvider _locationProvider;
  late final NotificationProvider _notificationProvider;
  late final ReminderProvider _reminderProvider;
  late final SharedReminderProvider _sharedReminderProvider;
  late final ThemeProvider _themeProvider;

  @override
  void initState() {
    super.initState();
    _authProvider = widget.authProvider ?? AuthProvider();
    _locationPermissionProvider = LocationPermissionProvider();
    _locationProvider = LocationProvider();
    _notificationProvider = NotificationProvider();
    _reminderProvider = widget.reminderProvider ?? ReminderProvider();
    _sharedReminderProvider = SharedReminderProvider();
    _themeProvider = widget.themeProvider ?? ThemeProvider();
    _authProvider.restoreSession();
    _locationPermissionProvider.checkPermission();
    _notificationProvider.initialize();
    _reminderProvider.loadAll();
    _sharedReminderProvider.loadAll();
    _themeProvider.load();
  }

  @override
  void dispose() {
    if (widget.authProvider == null) _authProvider.dispose();
    _locationPermissionProvider.dispose();
    _locationProvider.dispose();
    _notificationProvider.dispose();
    if (widget.reminderProvider == null) _reminderProvider.dispose();
    _sharedReminderProvider.dispose();
    if (widget.themeProvider == null) _themeProvider.dispose();
    super.dispose();
  }

  Widget _buildShell(BuildContext context) {
    return RemindMeShell(
      authProvider: _authProvider,
      locationPermissionProvider: _locationPermissionProvider,
      locationProvider: _locationProvider,
      notificationProvider: _notificationProvider,
      reminderProvider: _reminderProvider,
      sharedReminderProvider: _sharedReminderProvider,
      themeProvider: _themeProvider,
      onSignOut: () async {
        await _authProvider.signOut();
        if (!context.mounted) return;
        Navigator.of(context).pushReplacement(
          PageRouteBuilder<void>(
            transitionDuration: const Duration(milliseconds: 420),
            pageBuilder: (ctx, animation, secondaryAnimation) =>
                _buildLogin(ctx),
            transitionsBuilder: (ctx, animation, secondaryAnimation, child) =>
                FadeTransition(opacity: animation, child: child),
          ),
        );
      },
    );
  }

  void _enterShell(BuildContext context) {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 520),
        pageBuilder: (ctx, animation, secondaryAnimation) => _buildShell(ctx),
        transitionsBuilder: (ctx, animation, secondaryAnimation, child) {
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
      authProvider: _authProvider,
      onAuthenticated: () => _enterShell(context),
      onOpenForgotPassword: (initialEmail) {
        Navigator.of(context).push(
          PageRouteBuilder<void>(
            transitionDuration: const Duration(milliseconds: 420),
            pageBuilder: (ctx, animation, secondaryAnimation) =>
                ForgotPasswordScreen(
              authProvider: _authProvider,
              initialEmail: initialEmail,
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
      onOpenRegister: () {
        Navigator.of(context).push(
          PageRouteBuilder<void>(
            transitionDuration: const Duration(milliseconds: 420),
            pageBuilder: (ctx, animation, secondaryAnimation) => RegisterScreen(
              authProvider: _authProvider,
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
      listenable: Listenable.merge([
        _authProvider,
        _locationPermissionProvider,
        _locationProvider,
        _notificationProvider,
        _reminderProvider,
        _sharedReminderProvider,
        _themeProvider,
      ]),
      builder: (context, _) {
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: RemindMeTheme.light,
          darkTheme: RemindMeTheme.dark,
          themeMode: _themeProvider.themeMode,
          home: Builder(
            builder: (homeContext) => widget.showSplash
                ? SplashScreen(nextScreenBuilder: _buildLogin)
                : _buildShell(homeContext),
          ),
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
    this.authProvider,
    this.locationPermissionProvider,
    this.locationProvider,
    this.notificationProvider,
    this.sharedReminderProvider,
    this.onSignOut,
  });

  final AuthProvider? authProvider;
  final LocationPermissionProvider? locationPermissionProvider;
  final LocationProvider? locationProvider;
  final NotificationProvider? notificationProvider;
  final ReminderProvider reminderProvider;
  final SharedReminderProvider? sharedReminderProvider;
  final ThemeProvider themeProvider;
  final VoidCallback? onSignOut;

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
    Navigator.of(sheetContext).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 340),
        pageBuilder: (ctx, animation, secondaryAnimation) => AddReminderScreen(
          reminderProvider: widget.reminderProvider,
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
                begin: const Offset(0, 0.05),
                end: Offset.zero,
              ).animate(curved),
              child: child,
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
          authProvider: widget.authProvider,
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
          locationPermissionProvider: widget.locationPermissionProvider,
          locationProvider: widget.locationProvider,
          notificationProvider: widget.notificationProvider,
          onOpenReminderList: () => setState(() => _selectedIndex = 1),
        );
      case 3:
        return SharedRemindersScreen(
          key: const ValueKey('tab_shared'),
          sharedProvider: widget.sharedReminderProvider,
          authProvider: widget.authProvider,
        );
      default:
        return ProfileScreen(
          key: const ValueKey('tab_profile'),
          authProvider: widget.authProvider,
          reminderProvider: widget.reminderProvider,
          themeProvider: widget.themeProvider,
          onSignOut: widget.onSignOut,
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
