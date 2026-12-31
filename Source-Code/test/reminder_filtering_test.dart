import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/models/reminder.dart';
import 'package:rainwater_calculator/providers/reminder_provider.dart';
import 'package:rainwater_calculator/screens/my_reminders_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
      'MyRemindersScreen filters accurately by search, status, high priority, and location',
      (tester) async {
    tester.view.physicalSize = const Size(1000, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final provider = ReminderProvider();
    await provider.addReminder(
      Reminder(
        id: '1',
        title: 'Buy milk',
        note: 'Organic whole milk',
        placeName: 'Supermarket',
        scheduledAt: DateTime(2027, 4, 10, 9, 0),
        priority: ReminderPriority.low,
        isCompleted: false,
        createdAt: DateTime(2027, 4, 1),
      ),
    );
    await provider.addReminder(
      Reminder(
        id: '2',
        title: 'Submit tax form',
        note: 'Sign final copy',
        placeName: 'Office',
        scheduledAt: DateTime(2027, 4, 11, 14, 0),
        priority: ReminderPriority.high,
        isCompleted: false,
        createdAt: DateTime(2027, 4, 2),
      ),
    );
    await provider.addReminder(
      Reminder(
        id: '3',
        title: 'Return library book',
        note: 'Flutter handbook',
        placeName: 'Library',
        scheduledAt: DateTime(2027, 4, 10, 16, 0),
        priority: ReminderPriority.high,
        isCompleted: true,
        createdAt: DateTime(2027, 4, 3),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListenableBuilder(
            listenable: provider,
            builder: (context, _) => MyRemindersScreen(
              reminderProvider: provider,
              onQuickAdd: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // All 3 visible initially
    expect(find.text('Buy milk'), findsOneWidget);
    expect(find.text('Submit tax form'), findsOneWidget);
    expect(find.text('Return library book'), findsOneWidget);

    // Filter by Pending
    await tester.tap(find.text('Pending (2)'));
    await tester.pumpAndSettle();
    expect(find.text('Buy milk'), findsOneWidget);
    expect(find.text('Submit tax form'), findsOneWidget);
    expect(find.text('Return library book'), findsNothing);

    // Combine with High Priority
    await tester.tap(find.text('High Priority'));
    await tester.pumpAndSettle();
    expect(find.text('Buy milk'), findsNothing);
    expect(find.text('Submit tax form'), findsOneWidget);
    expect(find.text('Return library book'), findsNothing);

    // Clear filters brings all 3 back
    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.text('Buy milk'), findsOneWidget);
    expect(find.text('Submit tax form'), findsOneWidget);
    expect(find.text('Return library book'), findsOneWidget);

    // Filter by Completed
    await tester.tap(find.text('Completed (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Return library book'), findsOneWidget);
    expect(find.text('Buy milk'), findsNothing);

    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();

    // Filter by Location sheet
    await tester.ensureVisible(find.text('Location'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Location'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Office'));
    await tester.pumpAndSettle();
    expect(find.text('Submit tax form'), findsOneWidget);
    expect(find.text('Buy milk'), findsNothing);

    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();

    // Search by note text
    await tester.enterText(find.byType(TextField), 'Organic');
    await tester.pumpAndSettle();
    expect(find.text('Buy milk'), findsOneWidget);
    expect(find.text('Submit tax form'), findsNothing);
    expect(find.text('Return library book'), findsNothing);
  });
}
