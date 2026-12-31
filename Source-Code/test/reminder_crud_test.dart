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

  testWidgets('Supports edit, complete, restore, and confirmed delete',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1750);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final provider = ReminderProvider();
    await provider.addReminder(
      Reminder(
        id: 'crud-1',
        title: 'Pick up parcel',
        note: 'Post office counter 2',
        placeName: 'Post Office',
        scheduledAt: DateTime(2027, 3, 5, 11, 0),
        priority: ReminderPriority.medium,
        createdAt: DateTime(2027, 3, 1),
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

    // 1. Edit reminder
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Edit Reminder'), findsOneWidget);
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Pick up express parcel',
    );
    await tester.tap(find.text('Update reminder'));
    await tester.pumpAndSettle();
    expect(find.text('Pick up express parcel'), findsOneWidget);

    // 2. Complete reminder
    await tester.tap(find.byIcon(Icons.radio_button_unchecked_rounded));
    await tester.pumpAndSettle();
    expect(provider.reminders.first.isCompleted, isTrue);

    // Switch to Completed tab & Restore reminder
    await tester.tap(find.text('Completed (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Completed'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.restore_rounded));
    await tester.pumpAndSettle();
    expect(provider.reminders.first.isCompleted, isFalse);

    // Switch back to Pending tab
    await tester.tap(find.text('Pending (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Pick up express parcel'), findsOneWidget);

    // 3. Delete confirmation: Cancel keeps reminder
    await tester.tap(find.byIcon(Icons.delete_outline_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Delete reminder?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(provider.reminders.length, 1);

    // 4. Delete confirmation: Confirm removes reminder
    await tester.tap(find.byIcon(Icons.delete_outline_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(provider.reminders, isEmpty);
  });
}
