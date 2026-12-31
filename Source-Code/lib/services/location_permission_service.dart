/// Normalized location permission states handled safely across platforms.
enum LocationPermissionStatus {
  granted,
  denied,
  permanentlyDenied,
  serviceDisabled,
  unsupported,
}

/// Contract for checking, requesting, and managing Android location permissions.
///
/// Swap [LocalLocationPermissionService] with a `permission_handler` or
/// `geolocator` implementation once native location plugins are added.
abstract class LocationPermissionService {
  Future<LocationPermissionStatus> checkStatus();

  Future<LocationPermissionStatus> requestPermission();

  Future<bool> openAppSettings();
}

/// Safe offline-ready permission service used when no native permission plugin
/// is installed in `pubspec.yaml`. Handles granted, denied, and permanently
/// denied states without crashing on Android, Web, or Desktop.
class LocalLocationPermissionService implements LocationPermissionService {
  LocalLocationPermissionService({
    LocationPermissionStatus initialStatus = LocationPermissionStatus.denied,
  }) : _status = initialStatus;

  static const String rationaleTitle = 'Why RemindMeThere needs location';
  static const String rationaleMessage =
      'Location lets RemindMeThere alert you when you arrive at saved places '
      'like Home, Work, or a Pharmacy. Your location stays private on your '
      'device and is only used for reminders you choose.';

  LocationPermissionStatus _status;

  static String statusLabel(LocationPermissionStatus status) => switch (status) {
        LocationPermissionStatus.granted => 'Location allowed',
        LocationPermissionStatus.denied => 'Permission denied',
        LocationPermissionStatus.permanentlyDenied => 'Permanently denied',
        LocationPermissionStatus.serviceDisabled => 'Location services off',
        LocationPermissionStatus.unsupported => 'Not available on this device',
      };

  static String statusMessage(LocationPermissionStatus status) =>
      switch (status) {
        LocationPermissionStatus.granted =>
          'Location access is enabled. Place-based reminders are ready to use.',
        LocationPermissionStatus.denied =>
          'Location permission is currently denied. You can still use time-based reminders or tap Allow location to enable place triggers.',
        LocationPermissionStatus.permanentlyDenied =>
          'Location permission was permanently denied. Open Android app settings to allow location access manually.',
        LocationPermissionStatus.serviceDisabled =>
          'Device location services (GPS) are turned off. Enable location services in your device settings for place triggers.',
        LocationPermissionStatus.unsupported =>
          'Live GPS permissions are unavailable in this environment. You can continue using saved place labels offline.',
      };

  @override
  Future<LocationPermissionStatus> checkStatus() async => _status;

  @override
  Future<LocationPermissionStatus> requestPermission() async {
    if (_status == LocationPermissionStatus.permanentlyDenied ||
        _status == LocationPermissionStatus.serviceDisabled) {
      return _status;
    }
    _status = LocationPermissionStatus.granted;
    return _status;
  }

  @override
  Future<bool> openAppSettings() async {
    // Native settings intent will be wired once permission_handler is added.
    return true;
  }
}
