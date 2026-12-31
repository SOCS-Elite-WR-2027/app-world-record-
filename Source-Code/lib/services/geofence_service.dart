import 'dart:math' as math;

import '../models/reminder.dart';
import '../models/saved_place.dart';

/// Battery-conscious geofence monitoring configuration aligned with Android
/// background location best practices.
class GeofenceConfig {
  const GeofenceConfig({
    this.minDistanceFilterMeters = 50,
    this.balancedCheckInterval = const Duration(minutes: 2),
    this.triggerCooldown = const Duration(minutes: 10),
    this.maxActiveGeofences = 20,
    this.requiresIncrementalBackgroundConsent = true,
  });

  final int minDistanceFilterMeters;
  final Duration balancedCheckInterval;
  final Duration triggerCooldown;
  final int maxActiveGeofences;
  final bool requiresIncrementalBackgroundConsent;

  String get summaryLabel =>
      '${minDistanceFilterMeters}m filter • ${balancedCheckInterval.inMinutes}m check • ${triggerCooldown.inMinutes}m cooldown • max $maxActiveGeofences zones';
}

/// Emitted when a user crosses a reminder's geofence boundary.
class GeofenceEvent {
  const GeofenceEvent({
    required this.reminderId,
    required this.reminderTitle,
    required this.placeName,
    required this.trigger,
    required this.distanceMeters,
    required this.triggeredAt,
  });

  final String reminderId;
  final String reminderTitle;
  final String placeName;

  /// Either [GeofenceTrigger.arrival] or [GeofenceTrigger.departure].
  final GeofenceTrigger trigger;
  final double distanceMeters;
  final DateTime triggeredAt;
}

/// Android 10+ background location restriction policy helpers.
abstract final class BackgroundLocationPolicy {
  static const String androidGuidanceTitle =
      'Android background location policy';
  static const String androidGuidanceMessage =
      'On Android 10+, RemindMeThere requests foreground location first. '
      'Background location ("Allow all the time") is only requested separately '
      'after you opt in to arrival/departure geofence alerts. Without it, '
      'triggers evaluate while the app is open to preserve battery and privacy.';
}

/// Battery-conscious geofence evaluator supporting arrival and departure
/// transitions using Haversine distance and transition deduplication.
class GeofenceService {
  GeofenceService({this.config = const GeofenceConfig()});

  final GeofenceConfig config;

  // Tracks previous inside/outside status per reminder id to prevent spam.
  final Map<String, bool> _wasInsideByReminder = {};

  // Tracks last fired timestamp per (reminderId, trigger) to stop GPS jitter duplicates.
  final Map<String, DateTime> _lastTriggeredAt = {};

  bool _canFire(String reminderId, GeofenceTrigger trigger, DateTime now) {
    final key = '${reminderId}_${trigger.name}';
    final last = _lastTriggeredAt[key];
    if (last != null && now.difference(last) < config.triggerCooldown) {
      return false;
    }
    _lastTriggeredAt[key] = now;
    return true;
  }

  /// Calculates great-circle distance in meters between two WGS84 coordinates.
  static double distanceMeters(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    const earthRadiusMeters = 6371000.0;
    final dLat = _toRadians(lat2 - lat1);
    final dLng = _toRadians(lng2 - lng1);

    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRadians(lat1)) *
            math.cos(_toRadians(lat2)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusMeters * c;
  }

  static double _toRadians(double degrees) => degrees * (math.pi / 180.0);

  /// Evaluates active geofence reminders against the user's current position.
  /// Returns only newly crossed arrival/departure events.
  List<GeofenceEvent> evaluatePosition({
    required double currentLat,
    required double currentLng,
    required List<Reminder> reminders,
    required List<SavedPlace> places,
    DateTime? now,
  }) {
    final timestamp = now ?? DateTime.now();
    final placeById = {for (final p in places) p.id: p};
    final events = <GeofenceEvent>[];

    final candidates = reminders
        .where(
          (r) =>
              !r.isCompleted &&
              r.geofenceTrigger != GeofenceTrigger.none &&
              r.placeId != null,
        )
        .take(config.maxActiveGeofences);

    for (final reminder in candidates) {
      final place = placeById[reminder.placeId];
      if (place == null || place.latitude == null || place.longitude == null) {
        continue;
      }

      final distance = distanceMeters(
        currentLat,
        currentLng,
        place.latitude!,
        place.longitude!,
      );
      final isInside = distance <= reminder.radiusMeters;
      final previous = _wasInsideByReminder[reminder.id];
      _wasInsideByReminder[reminder.id] = isInside;

      // Record initial baseline without firing a spurious event.
      if (previous == null) continue;

      if (!previous && isInside) {
        final wantsArrival = reminder.geofenceTrigger == GeofenceTrigger.arrival ||
            reminder.geofenceTrigger == GeofenceTrigger.both;
        if (wantsArrival &&
            _canFire(reminder.id, GeofenceTrigger.arrival, timestamp)) {
          events.add(
            GeofenceEvent(
              reminderId: reminder.id,
              reminderTitle: reminder.title,
              placeName: place.name,
              trigger: GeofenceTrigger.arrival,
              distanceMeters: distance,
              triggeredAt: timestamp,
            ),
          );
        }
      } else if (previous && !isInside) {
        final wantsDeparture =
            reminder.geofenceTrigger == GeofenceTrigger.departure ||
                reminder.geofenceTrigger == GeofenceTrigger.both;
        if (wantsDeparture &&
            _canFire(reminder.id, GeofenceTrigger.departure, timestamp)) {
          events.add(
            GeofenceEvent(
              reminderId: reminder.id,
              reminderTitle: reminder.title,
              placeName: place.name,
              trigger: GeofenceTrigger.departure,
              distanceMeters: distance,
              triggeredAt: timestamp,
            ),
          );
        }
      }
    }

    return events;
  }

  /// Clears tracked zone states and cooldowns (e.g. when resetting data).
  void resetStates() {
    _wasInsideByReminder.clear();
    _lastTriggeredAt.clear();
  }
}
