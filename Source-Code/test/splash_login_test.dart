import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/remindme_app.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Splash screen renders brand logo, tagline, and transitions to Login',
      (tester) async {
    await tester.pumpWidget(const RemindMeThereApp());

    // Splash renders app name and tagline immediately
    expect(find.text('RemindMeThere'), findsOneWidget);
    expect(find.text('Never miss a task at the right place'), findsOneWidget);

    // Advance past splash delay to verify smooth transition to LoginScreen
    await tester.pump(const Duration(milliseconds: 2500));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to RemindMeThere'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Continue as guest'), findsOneWidget);

    // Continue as guest navigates into the 5-tab RemindMeShell
    await tester.tap(find.text('Continue as guest'));
    await tester.pumpAndSettle();

    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Reminders'), findsOneWidget);
    expect(find.text('Map'), findsOneWidget);
    expect(find.text('Shared'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });
}
