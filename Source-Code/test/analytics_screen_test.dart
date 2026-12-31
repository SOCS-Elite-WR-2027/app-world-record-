import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/models/reminder.dart';
import 'package:rainwater_calculator/models/reminder_category.dart';
import 'package:rainwater_calculator/providers/reminder_provider.dart';
import 'package:rainwater_calculator/screens/analytics_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
      'AnalyticsScreen displays totals, completion chart, and category stats',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final provider = ReminderProvider();
    await provider.addReminder(
      Reminder(
        id: 'a1',
        title: 'Buy milk',
        category: ReminderCategory.shopping,
        isCompleted: true,
        createdAt: DateTime(2027, 1, 1),
      ),
    );
    await provider.addReminder(
      Reminder(
        id: 'a2',
        title: 'Study algorithms',
        category: ReminderCategory.college,
        isCompleted: false,
        priority: ReminderPriority.high,
        createdAt: DateTime(2027, 1, 2),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: AnalyticsScreen(reminderProvider: provider),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Analytics'), findsOneWidget);
    expect(find.text('Total Reminders'), findsOneWidget);
    expect(find.text('Completed Tasks'), findsOneWidget);
    expect(find.text('Pending Tasks'), findsOneWidget);
    expect(find.text('50%'), findsWidgets);
    expect(find.text('Shopping'), findsOneWidget);
    expect(find.text('College'), findsOneWidget);
    expect(find.text('Work'), findsOneWidget);
    expect(find.text('Health'), findsOneWidget);
    expect(find.text('Personal'), findsOneWidget);
    expect(find.text('Travel'), findsOneWidget);
  });
}
