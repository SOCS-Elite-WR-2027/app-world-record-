import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/remindme_app.dart';
import 'package:rainwater_calculator/widgets/remindme_bottom_nav.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('RemindMeThere navigates smoothly across all 5 tabs',
      (tester) async {
    await tester.pumpWidget(const RemindMeThereApp(showSplash: false));
    await tester.pumpAndSettle();

    final nav = find.byType(RemindMeBottomNav);
    expect(find.text('Reminder Statistics'), findsOneWidget);
    expect(find.text('Quick Actions'), findsOneWidget);
    expect(find.descendant(of: nav, matching: find.text('Dashboard')), findsOneWidget);
    expect(find.descendant(of: nav, matching: find.text('Reminders')), findsOneWidget);
    expect(find.descendant(of: nav, matching: find.text('Map')), findsOneWidget);
    expect(find.descendant(of: nav, matching: find.text('Shared')), findsOneWidget);
    expect(find.descendant(of: nav, matching: find.text('Profile')), findsOneWidget);

    await tester.tap(find.descendant(of: nav, matching: find.text('Reminders')));
    await tester.pumpAndSettle();
    expect(find.text('My Reminders'), findsOneWidget);

    await tester.tap(find.descendant(of: nav, matching: find.text('Map')));
    await tester.pumpAndSettle();
    expect(find.text('Map & Places'), findsOneWidget);

    await tester.tap(find.descendant(of: nav, matching: find.text('Shared')));
    await tester.pumpAndSettle();
    expect(find.text('Shared Reminders'), findsOneWidget);

    await tester.tap(find.descendant(of: nav, matching: find.text('Profile')));
    await tester.pumpAndSettle();
    expect(find.text('Theme Selection'), findsOneWidget);
  });
}
