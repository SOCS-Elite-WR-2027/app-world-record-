import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/remindme_app.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('RemindMeThere navigates smoothly across all 5 tabs',
      (tester) async {
    await tester.pumpWidget(const RemindMeThereApp(showSplash: false));
    await tester.pumpAndSettle();

    expect(find.text('RemindMeThere'), findsOneWidget);
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Reminders'), findsOneWidget);
    expect(find.text('Map'), findsOneWidget);
    expect(find.text('Shared'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    await tester.tap(find.text('Reminders'));
    await tester.pumpAndSettle();
    expect(find.text('My Reminders'), findsOneWidget);

    await tester.tap(find.text('Map'));
    await tester.pumpAndSettle();
    expect(find.text('Map & Places'), findsOneWidget);

    await tester.tap(find.text('Shared'));
    await tester.pumpAndSettle();
    expect(find.text('Shared Reminders'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);
  });
}
