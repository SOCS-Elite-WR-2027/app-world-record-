import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/providers/auth_provider.dart';
import 'package:rainwater_calculator/providers/reminder_provider.dart';
import 'package:rainwater_calculator/screens/remindme_dashboard_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Dashboard renders greeting, status, stats, and quick actions',
      (tester) async {
    final authProvider = AuthProvider();
    await authProvider.register(
      fullName: 'Alex Morgan',
      email: 'alex@remindmethere.app',
      password: 'Password123',
    );
    bool addTriggered = false;

    // Phone layout (390x844)
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RemindMeDashboardScreen(
            authProvider: authProvider,
            reminderProvider: ReminderProvider(),
            onNavigateTab: (_) {},
            onQuickAdd: () => addTriggered = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Alex'), findsOneWidget);
    expect(find.textContaining('Offline location mode'), findsOneWidget);
    expect(find.text('Reminder Statistics'), findsOneWidget);
    expect(find.text('High Priority'), findsOneWidget);
    expect(find.text('Saved Places'), findsOneWidget);

    await tester.tap(find.text('New reminder'));
    await tester.pumpAndSettle();
    expect(addTriggered, isTrue);

    await tester.scrollUntilVisible(
      find.text('Quick Actions'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Quick Actions'), findsOneWidget);
  });

  testWidgets('Dashboard adapts cleanly to wide tablet/desktop layout',
      (tester) async {
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RemindMeDashboardScreen(
            reminderProvider: ReminderProvider(),
            onNavigateTab: (_) {},
            onQuickAdd: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Reminder Statistics'), findsOneWidget);
    expect(find.text('Quick Actions'), findsOneWidget);
    expect(find.text('Upcoming Reminders'), findsOneWidget);
  });
}
