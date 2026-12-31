import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/models/reminder.dart';
import 'package:rainwater_calculator/models/reminder_category.dart';
import 'package:rainwater_calculator/providers/reminder_provider.dart';
import 'package:rainwater_calculator/services/reminder_storage_service.dart';
import 'package:rainwater_calculator/utils/constants.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Offline create, view, edit, and delete persist across reloads',
      () async {
    final provider1 = ReminderProvider();
    await provider1.loadAll();

    // Create offline
    await provider1.addReminder(
      Reminder(
        id: 'db_1',
        title: 'Buy laptop charger',
        note: '65W USB-C',
        placeName: 'Tech Store',
        category: ReminderCategory.shopping,
        priority: ReminderPriority.high,
        createdAt: DateTime(2027, 6, 1),
      ),
    );

    // Simulate fresh app restart -> data preserved
    final provider2 = ReminderProvider();
    await provider2.loadAll();
    expect(provider2.reminders.length, 1);
    expect(provider2.reminders.first.title, 'Buy laptop charger');
    expect(provider2.reminders.first.category, ReminderCategory.shopping);

    // Edit offline
    await provider2.updateReminder(
      provider2.reminders.first.copyWith(title: 'Buy 100W laptop charger'),
    );

    final provider3 = ReminderProvider();
    await provider3.loadAll();
    expect(provider3.reminders.first.title, 'Buy 100W laptop charger');

    // Delete offline
    await provider3.deleteReminder('db_1');

    final provider4 = ReminderProvider();
    await provider4.loadAll();
    expect(provider4.reminders, isEmpty);
  });

  test('Legacy records migrate safely and corrupt items are skipped', () async {
    final legacyPayload = jsonEncode([
      {
        'id': 'legacy_1',
        'title': 'Existing legacy reminder',
        'note': 'Saved before categories & triggers existed',
        'createdAt': '2026-12-01T10:00:00.000',
      },
      {
        // Corrupt entry missing required id/title
        'broken': true,
      },
    ]);

    SharedPreferences.setMockInitialValues({
      AppConstants.remindersStorageKey: legacyPayload,
    });

    const storage = ReminderStorageService();
    final loaded = await storage.loadReminders();
    expect(loaded.length, 1);
    expect(loaded.first.id, 'legacy_1');
    expect(loaded.first.title, 'Existing legacy reminder');
    expect(loaded.first.category, ReminderCategory.personal);
    expect(loaded.first.geofenceTrigger, GeofenceTrigger.none);

    final stats = await storage.getStats();
    expect(stats.reminderCount, 1);
    expect(stats.schemaVersion, ReminderStorageService.currentSchemaVersion);
  });

  test('JSON backup export and merge import preserve existing records',
      () async {
    const storage = ReminderStorageService();
    await storage.upsertReminder(
      Reminder(
        id: 'existing_1',
        title: 'Keep me',
        createdAt: DateTime(2027, 1, 1),
      ),
    );
    final backup = await storage.exportJsonBackup();

    await storage.upsertReminder(
      Reminder(
        id: 'new_2',
        title: 'Added later',
        createdAt: DateTime(2027, 1, 2),
      ),
    );

    await storage.importJsonBackup(backup, merge: true);
    final all = await storage.loadReminders();
    expect(all.map((r) => r.id).toSet(), {'existing_1', 'new_2'});
  });
}
