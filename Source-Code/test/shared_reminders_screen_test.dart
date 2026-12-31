import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/providers/shared_reminder_provider.dart';
import 'package:rainwater_calculator/screens/shared_reminders_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
      'SharedRemindersScreen displays ownership, status, and creates shareable invite',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final provider = SharedReminderProvider();
    await provider.loadAll();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListenableBuilder(
            listenable: provider,
            builder: (context, _) => SharedRemindersScreen(
              sharedProvider: provider,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Owner: You'), findsOneWidget);
    expect(find.text('Shared by Priya'), findsOneWidget);
    expect(find.text('Accepted'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);
    expect(find.textContaining('Local Demo Sharing'), findsOneWidget);

    // Create a new shareable invite
    await tester.tap(find.text('Invite'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Bring birthday cake',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Sweet Bakery',
    );
    await tester.enterText(
      find.byType(TextFormField).at(2),
      'Ananya',
    );
    await tester.tap(find.text('Create & get invite link'));
    await tester.pumpAndSettle();

    expect(find.text('Shareable Invitation'), findsOneWidget);
    expect(find.text('Copy invite'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    expect(find.text('Bring birthday cake'), findsOneWidget);
  });
}
