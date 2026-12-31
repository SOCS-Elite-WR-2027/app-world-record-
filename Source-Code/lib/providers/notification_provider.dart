import 'dart:async';

import 'package:flutter/foundation.dart';

import '../services/geofence_service.dart';
import '../services/notification_service.dart';

/// State controller managing notification permission, delivered arrival and
/// departure alerts, unread badges, and notification tap routing.
class NotificationProvider extends ChangeNotifier {
  NotificationProvider({
    NotificationService? service,
    this.onOpenReminder,
  }) : _service = service ?? NotificationService() {
    _tapSub = _service.onNotificationTap.listen((reminderId) {
      _lastTappedReminderId = reminderId;
      onOpenReminder?.call(reminderId);
      notifyListeners();
    });
  }

  final NotificationService _service;
  final ValueChanged<String>? onOpenReminder;
  StreamSubscription<String>? _tapSub;

  NotificationPermissionStatus _permissionStatus =
      NotificationPermissionStatus.denied;
  final List<LocalNotificationMessage> _notifications = [];
  String? _lastTappedReminderId;

  NotificationPermissionStatus get permissionStatus => _permissionStatus;
  bool get isGranted =>
      _permissionStatus == NotificationPermissionStatus.granted;
  bool get isPermanentlyDenied =>
      _permissionStatus == NotificationPermissionStatus.permanentlyDenied;
  List<LocalNotificationMessage> get notifications =>
      List.unmodifiable(_notifications);
  int get unreadCount => _notifications.where((n) => !n.isRead).length;
  String? get lastTappedReminderId => _lastTappedReminderId;

  Future<void> initialize() async {
    await _service.initialize();
    _permissionStatus = await _service.checkPermission();
    notifyListeners();
  }

  Future<NotificationPermissionStatus> requestPermission() async {
    _permissionStatus = await _service.requestPermission();
    notifyListeners();
    return _permissionStatus;
  }

  Future<LocalNotificationMessage?> notifyGeofenceEvent(
    GeofenceEvent event,
  ) async {
    final msg = await _service.showGeofenceNotification(event);
    if (msg != null) {
      _notifications.insert(0, msg);
      notifyListeners();
    }
    return msg;
  }

  void tapNotification(LocalNotificationMessage item) {
    final index = _notifications.indexWhere((n) => n.id == item.id);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
    }
    _service.handleNotificationTap(item.reminderId);
    notifyListeners();
  }

  void markAllRead() {
    for (var i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _tapSub?.cancel();
    _service.dispose();
    super.dispose();
  }
}
