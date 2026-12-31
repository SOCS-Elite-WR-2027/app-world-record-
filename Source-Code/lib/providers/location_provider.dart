import 'package:flutter/foundation.dart';

import '../models/current_location.dart';
import '../services/location_permission_service.dart';
import '../services/location_service.dart';
import 'location_permission_provider.dart';

/// State controller managing current location lookup, loading, and errors.
class LocationProvider extends ChangeNotifier {
  LocationProvider({LocationService? service})
      : _service = service ?? const LocalLocationService();

  final LocationService _service;

  CurrentLocation? _currentLocation;
  bool _isLoading = false;
  String? _errorMessage;

  CurrentLocation? get currentLocation => _currentLocation;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchCurrentLocation(
    LocationPermissionProvider permissionProvider,
  ) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      var status = permissionProvider.status;
      if (status == LocationPermissionStatus.denied) {
        status = await permissionProvider.requestPermission();
      }

      final result = await _service.getCurrentLocation(status);
      if (result.isSuccess) {
        _currentLocation = result.location;
        _errorMessage = null;
      } else {
        _errorMessage = result.errorMessage ?? 'Unable to obtain location.';
      }
    } catch (_) {
      _errorMessage =
          'Could not retrieve your current location. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
