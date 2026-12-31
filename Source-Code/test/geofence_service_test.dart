import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/models/reminder.dart';
import 'package:rainwater_calculator/models/saved_place.dart';
import 'package:rainwater_calculator/services/geofence_service.dart';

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
}
