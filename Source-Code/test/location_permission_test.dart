import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:rainwater_calculator/providers/location_permission_provider.dart';
import 'package:rainwater_calculator/services/location_permission_service.dart';
import 'package:rainwater_calculator/widgets/location_permission_card.dart';

void main() {
  testWidgets(
      'LocationPermissionCard explains rationale and handles denied -> granted',
      (tester) async {
    final provider = LocationPermissionProvider(
      service: LocalLocationPermissionService(
        initialStatus: LocationPermissionStatus.denied,
      ),
    );
    await provider.checkPermission();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListenableBuilder(
            listenable: provider,
            builder: (context, _) => LocationPermissionCard(provider: provider),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Permission denied'), findsOneWidget);
    expect(find.text('Allow location'), findsOneWidget);

    // Open rationale dialog
    await tester.tap(find.text('Why needed?'));
    await tester.pumpAndSettle();
    expect(
      find.text(LocalLocationPermissionService.rationaleTitle),
      findsOneWidget,
    );
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();

    // Grant permission
    await tester.tap(find.text('Allow location'));
    await tester.pumpAndSettle();
    expect(provider.isGranted, isTrue);
    expect(find.text('Location allowed'), findsOneWidget);
  });

  testWidgets(
      'LocationPermissionCard handles permanently denied state safely with settings button',
      (tester) async {
    final provider = LocationPermissionProvider(
      service: LocalLocationPermissionService(
        initialStatus: LocationPermissionStatus.permanentlyDenied,
      ),
    );
    await provider.checkPermission();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListenableBuilder(
            listenable: provider,
            builder: (context, _) => LocationPermissionCard(provider: provider),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Permanently denied'), findsOneWidget);
    expect(find.text('Open app settings'), findsOneWidget);
    expect(find.text('Allow location'), findsNothing);

    await tester.tap(find.text('Open app settings'));
    await tester.pumpAndSettle();
    expect(provider.openedSettingsNotice, isTrue);
    expect(
      find.textContaining('Open Android Settings'),
      findsOneWidget,
    );
  });
}
