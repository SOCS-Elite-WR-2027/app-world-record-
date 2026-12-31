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
      'MyRemindersScreen renders title, location, date, time, priority, and status',
      (tester) async {
    final provider = ReminderProvider();
    await provider.addReminder(
      Reminder(
        id: 'r1',
        title: 'Submit project report',
        note: 'Upload PDF before deadline',
        placeName: 'University Lab',
        radiusMeters: 200,
        scheduledAt: DateTime(2027, 2, 10, 14, 30),
        priority: ReminderPriority.high,
        createdAt: DateTime(2027, 2, 1),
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

    expect(find.text('Submit project report'), findsOneWidget);
    expect(find.text('University Lab (200m)'), findsOneWidget);
    expect(find.text('Feb 10, 2027'), findsOneWidget);
    expect(find.text('2:30 PM'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);
    expect(find.text('High'), findsWidgets);

    // Toggle completion and verify Completed tab shows Completed status
    await tester.tap(find.byIcon(Icons.radio_button_unchecked_rounded));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Completed (1)'));
    await tester.pumpAndSettle();

    expect(find.text('Submit project report'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
  });
}
