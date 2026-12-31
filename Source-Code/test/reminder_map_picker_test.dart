import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:rainwater_calculator/widgets/reminder_map_picker.dart';

void main() {
  testWidgets(
      'ReminderMapPicker moves marker on tap and saves selected coordinates',
      (tester) async {
    SelectedMapPoint? savedPoint;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ReminderMapPicker(
            radiusMeters: 200,
            onSaveMarkedPlace: (point) => savedPoint = point,
          ),
        ),
      ),
    );

    expect(find.text('Default reminder marker'), findsOneWidget);
    expect(find.text('Tap map to move pin'), findsOneWidget);

    // Tap the map canvas to drop a custom marker
    await tester.tapAt(const Offset(160, 120));
    await tester.pumpAndSettle();
    expect(find.text('Selected marker coordinates'), findsOneWidget);

    // Save pin callback receives live coordinates
    await tester.tap(find.text('Save pin'));
    await tester.pumpAndSettle();
    expect(savedPoint, isNotNull);
    expect(savedPoint!.formatted, isNotEmpty);
  });
}
