import '../models/current_location.dart';
import 'location_permission_service.dart';

/// Result returned by [LocationService.getCurrentLocation].
class LocationResult {
  const LocationResult._({this.location, this.errorMessage});

  const LocationResult.success(CurrentLocation location)
      : this._(location: location);

  const LocationResult.failure(String message) : this._(errorMessage: message);

  final CurrentLocation? location;
  final String? errorMessage;

  bool get isSuccess => location != null && errorMessage == null;
}

/// Service contract for fetching the user's current location and address.
///
/// Swap [LocalLocationService] with a `geolocator` + `geocoding`
/// implementation once native location plugins are installed in `pubspec.yaml`.
abstract class LocationService {
  Future<LocationResult> getCurrentLocation(
    LocationPermissionStatus permissionStatus,
  );
}

/// Safe offline-ready [LocationService] that respects permission state and
/// clearly marks demo fallback coordinates (never pretends to be live GPS).
class LocalLocationService implements LocationService {
  const LocalLocationService();

  @override
  Future<LocationResult> getCurrentLocation(
    LocationPermissionStatus permissionStatus,
  ) async {
    if (permissionStatus != LocationPermissionStatus.granted) {
      return LocationResult.failure(
        LocalLocationPermissionService.statusMessage(permissionStatus),
      );
    }

    // Small delay so the loading state renders smoothly in the UI.
    await Future<void>.delayed(const Duration(milliseconds: 250));

    return LocationResult.success(
      CurrentLocation(
        latitude: 12.97160,
        longitude: 77.59460,
        address: 'MG Road, Bengaluru (Offline demo address)',
        accuracyMeters: 25.0,
        timestamp: DateTime.now(),
        isDemoFallback: true,
      ),
    );
  }
}
