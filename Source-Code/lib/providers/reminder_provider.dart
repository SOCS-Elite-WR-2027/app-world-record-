import 'package:flutter/foundation.dart';

import '../models/reminder.dart';
import '../models/saved_place.dart';
import '../services/notification_service.dart';
import '../services/reminder_storage_service.dart';

/// State controller for reminders, saved places, search, and filtering.
class ReminderProvider extends ChangeNotifier {
  ReminderProvider({
    ReminderStorageService? storage,
    NotificationService? notifications,
  })  : _storage = storage ?? const ReminderStorageService(),
        _notifications = notifications ?? NotificationService();

  final ReminderStorageService _storage;
  final NotificationService _notifications;

  final List<Reminder> _reminders = [];
  final List<SavedPlace> _places = [];
  String _searchQuery = '';
  bool _isLoading = false;

  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;

  List<Reminder> get reminders => List.unmodifiable(_reminders);
  List<SavedPlace> get places => List.unmodifiable(_places);

  List<Reminder> get activeReminders {
    final query = _searchQuery.trim().toLowerCase();
    return _reminders.where((r) {
      if (r.isCompleted) return false;
      if (query.isEmpty) return true;
      return r.title.toLowerCase().contains(query) ||
          r.note.toLowerCase().contains(query) ||
          (r.placeName?.toLowerCase().contains(query) ?? false);
    }).toList();
  }

  List<Reminder> get completedReminders =>
      _reminders.where((r) => r.isCompleted).toList();

  Future<void> loadAll() async {
    _isLoading = true;
    notifyListeners();

    final loadedReminders = await _storage.loadReminders();
    final loadedPlaces = await _storage.loadPlaces();

    _reminders
      ..clear()
      ..addAll(loadedReminders);
    _places
      ..clear()
      ..addAll(loadedPlaces);

    _isLoading = false;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> addReminder(Reminder reminder) async {
    _reminders.insert(0, reminder);
    notifyListeners();
    await _storage.saveReminders(_reminders);
    await _notifications.scheduleReminder(reminder);
  }

  Future<void> updateReminder(Reminder updated) async {
    final index = _reminders.indexWhere((r) => r.id == updated.id);
    if (index == -1) return;

    _reminders[index] = updated;
    notifyListeners();
    await _storage.saveReminders(_reminders);
    await _notifications.scheduleReminder(updated);
  }

  Future<void> restoreReminder(String id) async {
    final index = _reminders.indexWhere((r) => r.id == id);
    if (index == -1) return;

    final current = _reminders[index];
    final restored = Reminder(
      id: current.id,
      title: current.title,
      note: current.note,
      placeId: current.placeId,
      placeName: current.placeName,
      radiusMeters: current.radiusMeters,
      geofenceTrigger: current.geofenceTrigger,
      category: current.category,
      scheduledAt: current.scheduledAt,
      priority: current.priority,
      repeatRule: current.repeatRule,
      isCompleted: false,
      isSnoozed: false,
      createdAt: current.createdAt,
      completedAt: null,
    );
    _reminders[index] = restored;
    notifyListeners();
    await _storage.saveReminders(_reminders);
    await _notifications.scheduleReminder(restored);
  }

  Future<void> toggleComplete(String id) async {
    final index = _reminders.indexWhere((r) => r.id == id);
    if (index == -1) return;

    final current = _reminders[index];
    if (current.isCompleted) {
      await restoreReminder(id);
      return;
    }

    _reminders[index] = current.copyWith(
      isCompleted: true,
      completedAt: DateTime.now(),
    );
    notifyListeners();
    await _storage.saveReminders(_reminders);
    await _notifications.cancelReminder(id);
  }

  Future<void> deleteReminder(String id) async {
    _reminders.removeWhere((r) => r.id == id);
    notifyListeners();
    await _storage.saveReminders(_reminders);
    await _notifications.cancelReminder(id);
  }

  Future<void> addPlace(SavedPlace place) async {
    _places.add(place);
    notifyListeners();
    await _storage.savePlaces(_places);
  }

  Future<void> deletePlace(String id) async {
    _places.removeWhere((p) => p.id == id);
    notifyListeners();
    await _storage.savePlaces(_places);
  }

  Future<void> clearAllData() async {
    _reminders.clear();
    _places.clear();
    notifyListeners();
    await _storage.clearAll();
  }
}
