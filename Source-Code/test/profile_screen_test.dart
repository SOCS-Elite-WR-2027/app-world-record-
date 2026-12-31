import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/providers/auth_provider.dart';
import 'package:rainwater_calculator/providers/reminder_provider.dart';
import 'package:rainwater_calculator/providers/theme_provider.dart';
import 'package:rainwater_calculator/screens/profile_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
      'ProfileScreen renders user info, preferences, theme selector, and logout',
      (tester) async {
    final authProvider = AuthProvider();
    await authProvider.register(
      fullName: 'Alex Morgan',
      email: 'alex@remindmethere.app',
      password: 'Password123',
    );
    bool loggedOut = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProfileScreen(
            authProvider: authProvider,
            reminderProvider: ReminderProvider(),
            themeProvider: ThemeProvider(),
            onSignOut: () => loggedOut = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Alex Morgan'), findsOneWidget);
    expect(find.text('alex@remindmethere.app'), findsOneWidget);
    expect(find.text('Demo Auth Mode'), findsOneWidget);
    expect(find.text('Theme Selection'), findsOneWidget);
    expect(find.text('Notification Preferences'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Account Settings'), 200);
    expect(find.text('Account Settings'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Logout'), 200);
    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();

    // Confirm logout dialog
    await tester.tap(find.widgetWithText(FilledButton, 'Logout'));
    await tester.pumpAndSettle();
    expect(loggedOut, isTrue);
  });
}
