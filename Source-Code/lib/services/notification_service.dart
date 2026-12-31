import '../models/reminder.dart';

/// Abstraction for scheduling and canceling reminder alerts.
/// Replace or extend with platform notifications when ready.
class NotificationService {
  const NotificationService();

  Future<void> initialize() async {
    // Platform notification setup will be wired in a future milestone.
  }

  Future<void> scheduleReminder(Reminder reminder) async {
    // No-op stub for offline/web preview until notification plugin is added.
  }

  Future<void> cancelReminder(String reminderId) async {
    // No-op stub.
  }
}
