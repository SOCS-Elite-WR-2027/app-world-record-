import 'package:flutter/foundation.dart';

import '../models/shared_reminder.dart';
import '../services/shared_reminder_service.dart';

/// State controller for shared reminders, ownership, status, and invitations.
class SharedReminderProvider extends ChangeNotifier {
  SharedReminderProvider({SharedReminderService? service})
      : _service = service ?? const LocalSharedReminderService();

  final SharedReminderService _service;
  final List<SharedReminder> _items = [];

  bool get isDemoMode => _service.isDemoMode;
  List<SharedReminder> get items => List.unmodifiable(_items);

  Future<void> loadAll() async {
    final loaded = await _service.loadAll();
    _items
      ..clear()
      ..addAll(loaded);
    notifyListeners();
  }

  Future<SharedReminder> createAndInvite({
    required String title,
    String placeName = '',
    required String ownerName,
    required String ownerEmail,
    String invitee = '',
  }) async {
    final now = DateTime.now();
    final id = 'shared_${now.microsecondsSinceEpoch}';
    final code = _service.generateInviteCode('$id$title');
    final collaborators = <String>[
      if (invitee.trim().isNotEmpty) invitee.trim(),
    ];

    final created = SharedReminder(
      id: id,
      title: title.trim(),
      placeName: placeName.trim(),
      ownerName: ownerName.trim().isEmpty ? 'You' : ownerName.trim(),
      ownerEmail: ownerEmail.trim(),
      inviteCode: code,
      collaborators: collaborators,
      status: SharedReminderStatus.pending,
      isOwnedByCurrentUser: true,
      createdAt: now,
    );

    _items.insert(0, created);
    notifyListeners();
    await _service.saveAll(_items);
    return created;
  }

  Future<void> updateStatus(String id, SharedReminderStatus status) async {
    final index = _items.indexWhere((e) => e.id == id);
    if (index == -1) return;
    _items[index] = _items[index].copyWith(status: status);
    notifyListeners();
    await _service.saveAll(_items);
  }

  Future<void> deleteShared(String id) async {
    _items.removeWhere((e) => e.id == id);
    notifyListeners();
    await _service.saveAll(_items);
  }
}
