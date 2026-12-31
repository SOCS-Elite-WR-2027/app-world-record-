import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/shared_reminder.dart';

/// Storage & invite contract for shared reminders.
///
/// Swap [LocalSharedReminderService] with a Cloud Firestore implementation
/// once `firebase_core` and `cloud_firestore` are configured.
abstract class SharedReminderService {
  bool get isDemoMode;

  Future<List<SharedReminder>> loadAll();

  Future<void> saveAll(List<SharedReminder> items);

  String generateInviteCode(String seed);
}

/// Offline-first demo implementation backed by [SharedPreferences].
class LocalSharedReminderService implements SharedReminderService {
  const LocalSharedReminderService();

  static const String storageKey = 'remindmethere_shared_reminders_v1';

  @override
  bool get isDemoMode => true;

  @override
  String generateInviteCode(String seed) {
    final code = (seed.hashCode.abs() % 9000) + 1000;
    return 'RMT-$code';
  }

  @override
  Future<List<SharedReminder>> loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) {
      return _seedDemoItems();
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => SharedReminder.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return _seedDemoItems();
    }
  }

  @override
  Future<void> saveAll(List<SharedReminder> items) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
    await prefs.setString(storageKey, encoded);
  }

  List<SharedReminder> _seedDemoItems() {
    return [
      SharedReminder(
        id: 'shared_demo_1',
        title: 'Pick up family groceries',
        placeName: 'Fresh Market',
        ownerName: 'You',
        ownerEmail: 'you@remindmethere.local',
        inviteCode: 'RMT-4821',
        collaborators: const ['Maya', 'Rohan'],
        status: SharedReminderStatus.accepted,
        isOwnedByCurrentUser: true,
        createdAt: DateTime(2027, 1, 1, 9, 0),
      ),
      SharedReminder(
        id: 'shared_demo_2',
        title: 'Bring printed slides',
        placeName: 'Project Room B',
        ownerName: 'Priya',
        ownerEmail: 'priya@team.demo',
        inviteCode: 'RMT-7319',
        collaborators: const ['Priya', 'You', 'Arjun'],
        status: SharedReminderStatus.pending,
        isOwnedByCurrentUser: false,
        createdAt: DateTime(2027, 1, 2, 14, 0),
      ),
    ];
  }
}
