import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/reminder.dart';
import '../models/saved_place.dart';
import '../utils/constants.dart';

/// Snapshot metadata describing the local offline reminder database.
class LocalDatabaseStats {
  const LocalDatabaseStats({
    required this.reminderCount,
    required this.placeCount,
    required this.schemaVersion,
    this.lastUpdatedAt,
  });

  final int reminderCount;
  final int placeCount;
  final int schemaVersion;
  final DateTime? lastUpdatedAt;
}

/// Offline-first local database service backed by [SharedPreferences].
///
/// Works identically on Android and Web without extra native plugins.
/// Preserves existing records under [AppConstants.remindersStorageKey] and
/// [AppConstants.placesStorageKey] with safe per-record migration/decoding.
class ReminderStorageService {
  const ReminderStorageService();

  static const int currentSchemaVersion = 2;
  static const String schemaVersionKey = 'remindmethere_db_schema_version';
  static const String lastUpdatedKey = 'remindmethere_db_last_updated_iso';

  Future<List<Reminder>> loadReminders() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.remindersStorageKey);
    if (raw == null || raw.isEmpty) {
      await _ensureSchemaVersion(prefs);
      return [];
    }

    final reminders = <Reminder>[];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      for (final item in decoded) {
        try {
          if (item is Map<String, dynamic>) {
            reminders.add(Reminder.fromJson(item));
          } else if (item is Map) {
            reminders.add(
              Reminder.fromJson(Map<String, dynamic>.from(item)),
            );
          }
        } catch (_) {
          // Skip a single malformed record without wiping valid existing data.
        }
      }
    } catch (_) {
      return [];
    }

    await _ensureSchemaVersion(prefs);
    return reminders;
  }

  Future<void> saveReminders(List<Reminder> reminders) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(reminders.map((r) => r.toJson()).toList());
    await prefs.setString(AppConstants.remindersStorageKey, encoded);
    await prefs.setInt(schemaVersionKey, currentSchemaVersion);
    await prefs.setString(lastUpdatedKey, DateTime.now().toIso8601String());
  }

  /// Inserts or updates a single reminder while preserving all other records.
  Future<List<Reminder>> upsertReminder(Reminder reminder) async {
    final existing = await loadReminders();
    final index = existing.indexWhere((r) => r.id == reminder.id);
    if (index == -1) {
      existing.insert(0, reminder);
    } else {
      existing[index] = reminder;
    }
    await saveReminders(existing);
    return existing;
  }

  /// Deletes a single reminder by id while preserving all other records.
  Future<List<Reminder>> deleteReminderById(String id) async {
    final existing = await loadReminders();
    existing.removeWhere((r) => r.id == id);
    await saveReminders(existing);
    return existing;
  }

  Future<Reminder?> getReminderById(String id) async {
    final existing = await loadReminders();
    for (final item in existing) {
      if (item.id == id) return item;
    }
    return null;
  }

  Future<List<SavedPlace>> loadPlaces() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.placesStorageKey);
    if (raw == null || raw.isEmpty) return [];

    final places = <SavedPlace>[];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      for (final item in decoded) {
        try {
          if (item is Map<String, dynamic>) {
            places.add(SavedPlace.fromJson(item));
          } else if (item is Map) {
            places.add(
              SavedPlace.fromJson(Map<String, dynamic>.from(item)),
            );
          }
        } catch (_) {
          // Skip malformed record safely.
        }
      }
    } catch (_) {
      return [];
    }
    return places;
  }

  Future<void> savePlaces(List<SavedPlace> places) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(places.map((p) => p.toJson()).toList());
    await prefs.setString(AppConstants.placesStorageKey, encoded);
    await prefs.setInt(schemaVersionKey, currentSchemaVersion);
    await prefs.setString(lastUpdatedKey, DateTime.now().toIso8601String());
  }

  /// Exports reminders and saved places into a single portable JSON backup.
  Future<String> exportJsonBackup() async {
    final reminders = await loadReminders();
    final places = await loadPlaces();
    return jsonEncode({
      'schemaVersion': currentSchemaVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'reminders': reminders.map((r) => r.toJson()).toList(),
      'places': places.map((p) => p.toJson()).toList(),
    });
  }

  /// Imports reminders/places from a JSON backup.
  /// When [merge] is true, existing records are preserved.
  Future<void> importJsonBackup(String rawBackup, {bool merge = true}) async {
    final decoded = jsonDecode(rawBackup) as Map<String, dynamic>;
    final incomingReminders = (decoded['reminders'] as List<dynamic>? ?? [])
        .whereType<Map>()
        .map((e) => Reminder.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    final incomingPlaces = (decoded['places'] as List<dynamic>? ?? [])
        .whereType<Map>()
        .map((e) => SavedPlace.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    if (merge) {
      final existingReminders = await loadReminders();
      final byId = {for (final r in existingReminders) r.id: r};
      for (final incoming in incomingReminders) {
        byId[incoming.id] = incoming;
      }
      await saveReminders(byId.values.toList());

      final existingPlaces = await loadPlaces();
      final placeById = {for (final p in existingPlaces) p.id: p};
      for (final incoming in incomingPlaces) {
        placeById[incoming.id] = incoming;
      }
      await savePlaces(placeById.values.toList());
    } else {
      await saveReminders(incomingReminders);
      await savePlaces(incomingPlaces);
    }
  }

  Future<LocalDatabaseStats> getStats() async {
    final prefs = await SharedPreferences.getInstance();
    final reminders = await loadReminders();
    final places = await loadPlaces();
    final lastUpdatedRaw = prefs.getString(lastUpdatedKey);
    return LocalDatabaseStats(
      reminderCount: reminders.length,
      placeCount: places.length,
      schemaVersion: prefs.getInt(schemaVersionKey) ?? currentSchemaVersion,
      lastUpdatedAt: lastUpdatedRaw != null
          ? DateTime.tryParse(lastUpdatedRaw)
          : null,
    );
  }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.remindersStorageKey);
    await prefs.remove(AppConstants.placesStorageKey);
    await prefs.setString(lastUpdatedKey, DateTime.now().toIso8601String());
  }

  Future<void> _ensureSchemaVersion(SharedPreferences prefs) async {
    if (prefs.getInt(schemaVersionKey) != currentSchemaVersion) {
      await prefs.setInt(schemaVersionKey, currentSchemaVersion);
    }
  }
}
