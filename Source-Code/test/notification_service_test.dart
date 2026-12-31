import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:rainwater_calculator/models/reminder.dart';
import 'package:rainwater_calculator/providers/notification_provider.dart';
import 'package:rainwater_calculator/services/geofence_service.dart';
import 'package:rainwater_calculator/services/notification_service.dart';
import 'package:rainwater_calculator/widgets/notification_alerts_card.dart';

void main() {
  test(
      'NotificationService gates on permission, formats arrival/departure, and emits taps',
      () async {
    final service = NotificationService();
    final tappedIds = <String>[];
    final sub = service.onNotificationTap.listen(tappedIds.add);
    addTearDown(() async {
      await sub.cancel();
      service.dispose();
    });

    final arrivalEvent = GeofenceEvent(
      reminderId: 'rem_arrival',
      reminderTitle: 'Buy milk',
      placeName: 'Market',
      trigger: GeofenceTrigger.arrival,
      distanceMeters: 42,
      triggeredAt: DateTime(2027, 5, 1, 9, 0),
    );

    // Denied by default -> blocked
    final blocked = await service.showGeofenceNotification(arrivalEvent);
    expect(blocked, isNull);

    // Grant permission -> arrival & departure delivered
    final status = await service.requestPermission();
    expect(status, NotificationPermissionStatus.granted);

    final arrivalNotif = await service.showGeofenceNotification(arrivalEvent);
    expect(arrivalNotif?.title, 'Arrived at Market');
    expect(arrivalNotif?.body, 'Buy milk');

    final departureNotif = await service.showGeofenceNotification(
      GeofenceEvent(
        reminderId: 'rem_dep',
        reminderTitle: 'Lock door',
        placeName: 'Home',
        trigger: GeofenceTrigger.departure,
        distanceMeters: 260,
        triggeredAt: DateTime(2027, 5, 1, 9, 15),
      ),
    );
    expect(departureNotif?.title, 'Left Home');
    expect(departureNotif?.body, 'Lock door');

    // Notification tap emits reminderId
    service.handleNotificationTap('rem_arrival');
    await Future<void>.delayed(Duration.zero);
    expect(tappedIds, ['rem_arrival']);
  });

  testWidgets('NotificationAlertsCard requests permission and handles taps',
      (tester) async {
    String? openedId;
    final provider = NotificationProvider(
      onOpenReminder: (id) => openedId = id,
    );
    addTearDown(provider.dispose);
    await provider.initialize();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListenableBuilder(
            listenable: provider,
            builder: (context, _) => NotificationAlertsCard(provider: provider),
          ),
        ),
      ),
    );

    expect(find.text('Allow notifications'), findsOneWidget);
    await tester.tap(find.text('Allow notifications'));
    await tester.pumpAndSettle();

    expect(find.text('Notifications enabled'), findsOneWidget);

    await provider.notifyGeofenceEvent(
      GeofenceEvent(
        reminderId: 'rem_42',
        reminderTitle: 'Pick up prescription',
        placeName: 'Pharmacy',
        trigger: GeofenceTrigger.arrival,
        distanceMeters: 30,
        triggeredAt: DateTime(2027, 5, 2, 10, 0),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Arrived at Pharmacy'), findsOneWidget);
    expect(provider.unreadCount, 1);

    await tester.tap(find.text('Arrived at Pharmacy'));
    await tester.pumpAndSettle();

    expect(provider.unreadCount, 0);
    expect(openedId, 'rem_42');
  });
}
