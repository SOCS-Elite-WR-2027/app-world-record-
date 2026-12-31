import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:rainwater_calculator/models/reminder.dart';
import 'package:rainwater_calculator/models/reminder_category.dart';
import 'package:rainwater_calculator/widgets/category_badge.dart';

void main() {
  test('All 6 reminder categories have unique icons, labels, and colors', () {
    final categories = ReminderCategory.values;
    expect(categories.length, 6);

    final labels = categories.map((c) => c.label).toSet();
    final icons = categories.map((c) => c.icon).toSet();
    final colors = categories.map((c) => c.color.toARGB32()).toSet();

    expect(labels.length, 6);
    expect(icons.length, 6);
    expect(colors.length, 6);
  });

  test('Reminder JSON round-trip preserves category', () {
    final reminder = Reminder(
      id: 'cat_1',
      title: 'Book flight',
      category: ReminderCategory.travel,
      createdAt: DateTime(2027, 1, 1),
    );
    final restored = Reminder.fromJson(reminder.toJson());
    expect(restored.category, ReminderCategory.travel);
  });

  testWidgets('CategoryBadge renders label and unique icon', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CategoryBadge(category: ReminderCategory.college),
        ),
      ),
    );

    expect(find.text('College'), findsOneWidget);
    expect(find.byIcon(Icons.school_rounded), findsOneWidget);
  });
}
