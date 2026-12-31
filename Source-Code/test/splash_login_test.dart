import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/remindme_app.dart';
import 'package:rainwater_calculator/widgets/remindme_bottom_nav.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
      'Splash transitions to Login with validation, Remember me, and Forgot password',
      (tester) async {
    await tester.pumpWidget(const RemindMeThereApp());

    // Splash renders app name and tagline immediately
    expect(find.text('RemindMeThere'), findsOneWidget);
    expect(find.text('Never miss a task at the right place'), findsOneWidget);

    // Advance past splash delay to verify smooth transition to LoginScreen
    await tester.pump(const Duration(milliseconds: 2500));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to RemindMeThere'), findsOneWidget);
    expect(find.text('Remember me'), findsOneWidget);
    expect(find.text('Forgot password?'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);

    // Empty submit shows inline validation errors
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);

    // Invalid email & short password show proper messages
    await tester.enterText(find.byType(TextFormField).at(0), 'invalid-email');
    await tester.enterText(find.byType(TextFormField).at(1), '123');
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(
      find.text('Password must be at least 6 characters'),
      findsOneWidget,
    );

    // Forgot password navigates to dedicated ForgotPasswordScreen
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    expect(find.text('Send reset link'), findsOneWidget);
    await tester.tap(find.text('Back to login'));
    await tester.pumpAndSettle();

    // Valid credentials + Remember me navigates into the 5-tab RemindMeShell
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'user@remindmethere.app',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
    await tester.tap(find.text('Remember me'));
    await tester.tap(find.text('Login'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    final nav = find.byType(RemindMeBottomNav);
    expect(find.descendant(of: nav, matching: find.text('Dashboard')), findsOneWidget);
    expect(find.descendant(of: nav, matching: find.text('Reminders')), findsOneWidget);
    expect(find.descendant(of: nav, matching: find.text('Map')), findsOneWidget);
    expect(find.descendant(of: nav, matching: find.text('Shared')), findsOneWidget);
    expect(find.descendant(of: nav, matching: find.text('Profile')), findsOneWidget);
  });
}
