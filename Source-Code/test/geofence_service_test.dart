import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/models/reminder.dart';
import 'package:rainwater_calculator/models/saved_place.dart';
import 'package:rainwater_calculator/services/geofence_service.dart';
import 'package:rainwater_calculator/utils/validators.dart';

void main() {
  test('GeofenceService fires arrival and departure transitions once', () {
    final service = GeofenceService();
    const office = SavedPlace(
      id: 'place_office',
      name: 'Office',
      latitude: 12.97160,
      longitude: 77.59460,
      defaultRadiusMeters: 200,
    );
    final reminder = Reminder(
      id: 'rem_1',
      title: 'Badge in at desk',
      placeId: office.id,
      placeName: office.name,
      radiusMeters: 200,
      geofenceTrigger: GeofenceTrigger.both,
      createdAt: DateTime(2027, 1, 1),
    );

    // 1. Baseline outside (~1.1 km away): no spurious event
    final initial = service.evaluatePosition(
      currentLat: 12.98160,
      currentLng: 77.59460,
      reminders: [reminder],
      places: const [office],
    );
    expect(initial, isEmpty);

    // 2. Move inside -> Arrival event emitted
    final arrived = service.evaluatePosition(
      currentLat: 12.97165,
      currentLng: 77.59462,
      reminders: [reminder],
      places: const [office],
    );
    expect(arrived.length, 1);
    expect(arrived.first.trigger, GeofenceTrigger.arrival);
    expect(arrived.first.placeName, 'Office');

    // 3. Stay inside -> no duplicate event
    final stillInside = service.evaluatePosition(
      currentLat: 12.97161,
      currentLng: 77.59461,
      reminders: [reminder],
      places: const [office],
    );
    expect(stillInside, isEmpty);

    // 4. Move outside -> Departure event emitted
    final departed = service.evaluatePosition(
      currentLat: 12.98200,
      currentLng: 77.59460,
      reminders: [reminder],
      places: const [office],
    );
    expect(departed.length, 1);
    expect(departed.first.trigger, GeofenceTrigger.departure);
  });

  test('Reminder JSON serialization preserves geofenceTrigger', () {
    final original = Reminder(
      id: 'r_json',
      title: 'Lock garage',
      geofenceTrigger: GeofenceTrigger.departure,
      createdAt: DateTime(2027, 1, 1),
    );
    final restored = Reminder.fromJson(original.toJson());
    expect(restored.geofenceTrigger, GeofenceTrigger.departure);
  });

  test('GeofenceService cooldown blocks duplicate GPS bounce triggers', () {
    final service = GeofenceService(
      config: const GeofenceConfig(
        triggerCooldown: Duration(minutes: 10),
      ),
    );
    const home = SavedPlace(
      id: 'home',
      name: 'Home',
      latitude: 12.97160,
      longitude: 77.59460,
      defaultRadiusMeters: 100,
    );
    final reminder = Reminder(
      id: 'r_cool',
      title: 'Take keys',
      placeId: home.id,
      placeName: home.name,
      radiusMeters: 100,
      geofenceTrigger: GeofenceTrigger.arrival,
      createdAt: DateTime(2027, 1, 1),
    );

    final t0 = DateTime(2027, 1, 1, 10, 0);
    // Baseline outside
    service.evaluatePosition(
      currentLat: 12.9800,
      currentLng: 77.59460,
      reminders: [reminder],
      places: const [home],
      now: t0,
    );

    // First arrival fires
    final first = service.evaluatePosition(
      currentLat: 12.97161,
      currentLng: 77.59460,
      reminders: [reminder],
      places: const [home],
      now: t0.add(const Duration(minutes: 1)),
    );
    expect(first.length, 1);

    // Bounce outside and back inside 2 minutes later -> blocked by cooldown
    service.evaluatePosition(
      currentLat: 12.9800,
      currentLng: 77.59460,
      reminders: [reminder],
      places: const [home],
      now: t0.add(const Duration(minutes: 2)),
    );
    final bounced = service.evaluatePosition(
      currentLat: 12.97161,
      currentLng: 77.59460,
      reminders: [reminder],
      places: const [home],
      now: t0.add(const Duration(minutes: 3)),
    );
    expect(bounced, isEmpty);

    // Bounce outside and back inside after cooldown expires -> fires again
    service.evaluatePosition(
      currentLat: 12.9800,
      currentLng: 77.59460,
      reminders: [reminder],
      places: const [home],
      now: t0.add(const Duration(minutes: 12)),
    );
    final afterCooldown = service.evaluatePosition(
      currentLat: 12.97161,
      currentLng: 77.59460,
      reminders: [reminder],
      places: const [home],
      now: t0.add(const Duration(minutes: 13)),
    );
    expect(afterCooldown.length, 1);
  });

  test('Validators.radiusMeters enforces bounds and whole numbers', () {
    expect(Validators.radiusMeters(''), 'Radius is required');
    expect(Validators.radiusMeters('abc'), 'Enter a whole number in meters');
    expect(Validators.radiusMeters('10'), 'Radius must be between 50m and 5000m');
    expect(Validators.radiusMeters('9000'), 'Radius must be between 50m and 5000m');
    expect(Validators.radiusMeters('250'), isNull);
  });
}
