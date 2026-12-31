import 'dart:async';

import '../models/reminder.dart';
import 'geofence_service.dart';

/// Normalized notification permission states for Android 13+ and fallback platforms.
enum NotificationPermissionStatus {
  granted,
  denied,
  permanentlyDenied,
  unsupported,
}

/// Represents a local notification generated for a reminder or geofence event.
class LocalNotificationMessage {
  const LocalNotificationMessage({
    required this.id,
    required this.reminderId,
    required this.title,
    required this.body,
    required this.createdAt,
    this.trigger = GeofenceTrigger.none,
    this.isRead = false,
  });

  final String id;
  final String reminderId;
  final String title;
  final String body;
  final DateTime createdAt;
  final GeofenceTrigger trigger;
  final bool isRead;

  LocalNotificationMessage copyWith({bool? isRead}) {
    return LocalNotificationMessage(
      id: id,
      reminderId: reminderId,
      title: title,
      body: body,
      createdAt: createdAt,
      trigger: trigger,
      isRead: isRead ?? this.isRead,
    );
  }
}

/// Service contract for local reminder & geofence notifications and tap handling.
///
/// Swap the default in-memory/offline dispatch with `flutter_local_notifications`
/// when native notification plugin support is added to `pubspec.yaml`.
class NotificationService {
  NotificationService({
    NotificationPermissionStatus initialPermission =
        NotificationPermissionStatus.denied,
  }) : _permissionStatus = initialPermission;

  NotificationPermissionStatus _permissionStatus;
  final _tapController = StreamController<String>.broadcast();
  final _delivered = <LocalNotificationMessage>[];

  /// Stream emitting the `reminderId` payload whenever a notification is tapped.
  Stream<String> get onNotificationTap => _tapController.stream;

  /// Notifications delivered during the current session.
  List<LocalNotificationMessage> get deliveredNotifications =>
      List.unmodifiable(_delivered);

  NotificationPermissionStatus get permissionStatus => _permissionStatus;

  Future<void> initialize() async {
    // Native plugin channel setup will plug in here when added.
  }

  Future<NotificationPermissionStatus> checkPermission() async =>
      _permissionStatus;

  Future<NotificationPermissionStatus> requestPermission() async {
    if (_permissionStatus == NotificationPermissionStatus.permanentlyDenied) {
      return _permissionStatus;
    }
    _permissionStatus = NotificationPermissionStatus.granted;
    return _permissionStatus;
  }

  /// Displays a local notification when the user arrives at or leaves a place.
  Future<LocalNotificationMessage?> showGeofenceNotification(
    GeofenceEvent event,
  ) async {
    if (_permissionStatus != NotificationPermissionStatus.granted) {
      return null;
    }

    final isArrival = event.trigger == GeofenceTrigger.arrival;
    final title = isArrival
        ? 'Arrived at ${event.placeName}'
        : 'Left ${event.placeName}';
    final body = event.reminderTitle;

    final message = LocalNotificationMessage(
      id: 'notif_${DateTime.now().microsecondsSinceEpoch}',
      reminderId: event.reminderId,
      title: title,
      body: body,
      createdAt: event.triggeredAt,
      trigger: event.trigger,
    );
    _delivered.insert(0, message);
    return message;
  }

  Future<void> scheduleReminder(Reminder reminder) async {
    // Scheduled plugin call plugs in here when flutter_local_notifications is added.
  }

  Future<void> cancelReminder(String reminderId) async {
    _delivered.removeWhere((n) => n.reminderId == reminderId);
  }

  /// Handles a notification tap and broadcasts its `reminderId` payload.
  void handleNotificationTap(String reminderId) {
    if (!_tapController.isClosed) {
      _tapController.add(reminderId);
    }
  }

  void dispose() {
    _tapController.close();
  }
}
