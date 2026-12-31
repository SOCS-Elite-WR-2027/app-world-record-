import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/models/reminder.dart';
import 'package:rainwater_calculator/providers/reminder_provider.dart';
import 'package:rainwater_calculator/screens/calendar_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
      'CalendarScreen displays reminders by date, switches days, and opens add/edit',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final provider = ReminderProvider();
    await provider.addReminder(
      Reminder(
        id: 'cal_1',
        title: 'Dentist appointment',
        placeName: 'Smile Clinic',
        scheduledAt: DateTime(2027, 1, 10, 10, 0),
        createdAt: DateTime(2027, 1, 1),
      ),
    );
    await provider.addReminder(
      Reminder(
        id: 'cal_2',
        title: 'Team standup',
        placeName: 'Office',
        scheduledAt: DateTime(2027, 1, 12, 9, 30),
        createdAt: DateTime(2027, 1, 1),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: CalendarScreen(
          reminderProvider: provider,
          initialDate: DateTime(2027, 1, 10),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('January 2027'), findsOneWidget);
    expect(find.text('Jan 10, 2027 (1)'), findsOneWidget);
    expect(find.text('Dentist appointment'), findsOneWidget);
    expect(find.text('Team standup'), findsNothing);

    // Switch to day 12
    await tester.tap(find.text('12'));
    await tester.pumpAndSettle();
    expect(find.text('Jan 12, 2027 (1)'), findsOneWidget);
    expect(find.text('Team standup'), findsOneWidget);
    expect(find.text('Dentist appointment'), findsNothing);

    // Open Edit screen from calendar reminder card
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Edit Reminder'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Open Add screen prefilled with selected date (Jan 12, 2027)
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.text('Add Reminder'), findsOneWidget);
    expect(find.text('Jan 12, 2027'), findsOneWidget);
  });
}
