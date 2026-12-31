import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:rainwater_calculator/providers/location_permission_provider.dart';
import 'package:rainwater_calculator/providers/location_provider.dart';
import 'package:rainwater_calculator/services/location_permission_service.dart';
import 'package:rainwater_calculator/services/location_service.dart';
import 'package:rainwater_calculator/widgets/current_location_card.dart';

void main() {
  test('LocalLocationService requires granted permission', () async {
    const service = LocalLocationService();
    final denied = await service.getCurrentLocation(
      LocationPermissionStatus.permanentlyDenied,
    );
    expect(denied.isSuccess, isFalse);
    expect(denied.errorMessage, contains('permanently denied'));

    final granted = await service.getCurrentLocation(
      LocationPermissionStatus.granted,
    );
    expect(granted.isSuccess, isTrue);
    expect(granted.location?.formattedCoordinates, '12.97160, 77.59460');
    expect(granted.location?.isDemoFallback, isTrue);
  });

  testWidgets('CurrentLocationCard renders idle, loading, and loaded states',
      (tester) async {
    final permProvider = LocationPermissionProvider(
      service: LocalLocationPermissionService(
        initialStatus: LocationPermissionStatus.denied,
      ),
    );
    final locProvider = LocationProvider();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListenableBuilder(
            listenable: Listenable.merge([permProvider, locProvider]),
            builder: (context, _) => CurrentLocationCard(
              locationProvider: locProvider,
              permissionProvider: permProvider,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Get current location'), findsOneWidget);

    await tester.tap(find.text('Get current location'));
    await tester.pump();
    expect(find.text('Getting your current location...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(
      find.text('MG Road, Bengaluru (Offline demo address)'),
      findsOneWidget,
    );
    expect(find.text('12.97160, 77.59460'), findsOneWidget);
    expect(find.text('±25m'), findsOneWidget);
  });

  testWidgets('CurrentLocationCard shows clear error state and Retry button',
      (tester) async {
    final permProvider = LocationPermissionProvider(
      service: LocalLocationPermissionService(
        initialStatus: LocationPermissionStatus.permanentlyDenied,
      ),
    );
    await permProvider.checkPermission();
    final locProvider = LocationProvider();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListenableBuilder(
            listenable: Listenable.merge([permProvider, locProvider]),
            builder: (context, _) => CurrentLocationCard(
              locationProvider: locProvider,
              permissionProvider: permProvider,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Get current location'));
    await tester.pumpAndSettle();

    expect(find.text('Retry'), findsOneWidget);
    expect(find.textContaining('permanently denied'), findsOneWidget);
  });
}
