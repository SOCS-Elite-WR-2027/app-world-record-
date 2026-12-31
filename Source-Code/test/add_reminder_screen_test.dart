import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/models/reminder.dart';
import 'package:rainwater_calculator/providers/reminder_provider.dart';
import 'package:rainwater_calculator/screens/add_reminder_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('AddReminderScreen validates required fields', (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final provider = ReminderProvider();

    await tester.pumpWidget(
      MaterialApp(
        home: AddReminderScreen(reminderProvider: provider),
      ),
    );

    await tester.tap(find.text('Save reminder'));
    await tester.pumpAndSettle();

    expect(find.text('Task title is required'), findsOneWidget);
    expect(find.text('Date is required'), findsOneWidget);
    expect(find.text('Time is required'), findsOneWidget);
    expect(find.text('Location is required'), findsOneWidget);
    expect(provider.reminders, isEmpty);
  });

  testWidgets('AddReminderScreen saves complete reminder to provider',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final provider = ReminderProvider();

    await tester.pumpWidget(
      MaterialApp(
        home: AddReminderScreen(
          reminderProvider: provider,
          initialDate: DateTime(2027, 1, 15),
          initialTime: const TimeOfDay(hour: 9, minute: 30),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Buy medicine');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Vitamin D and cold pack',
    );
    await tester.enterText(find.byType(TextFormField).at(2), 'City Pharmacy');
    await tester.tap(find.text('High'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save reminder'));
    await tester.pumpAndSettle();

    expect(provider.reminders.length, 1);
    final saved = provider.reminders.first;
    expect(saved.title, 'Buy medicine');
    expect(saved.note, 'Vitamin D and cold pack');
    expect(saved.placeName, 'City Pharmacy');
    expect(saved.priority, ReminderPriority.high);
    expect(saved.scheduledAt, DateTime(2027, 1, 15, 9, 30));
  });
}
