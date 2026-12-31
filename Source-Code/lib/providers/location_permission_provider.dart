import 'package:flutter/foundation.dart';

import '../services/location_permission_service.dart';

/// State controller for location permission checks, requests, and status UI.
class LocationPermissionProvider extends ChangeNotifier {
  LocationPermissionProvider({LocationPermissionService? service})
      : _service = service ?? LocalLocationPermissionService();

  final LocationPermissionService _service;

  LocationPermissionStatus _status = LocationPermissionStatus.denied;
  bool _isChecking = false;
  bool _openedSettingsNotice = false;

  LocationPermissionStatus get status => _status;
  bool get isChecking => _isChecking;
  bool get isGranted => _status == LocationPermissionStatus.granted;
  bool get isPermanentlyDenied =>
      _status == LocationPermissionStatus.permanentlyDenied;
  bool get openedSettingsNotice => _openedSettingsNotice;

  String get statusLabel => LocalLocationPermissionService.statusLabel(_status);
  String get statusMessage =>
      LocalLocationPermissionService.statusMessage(_status);

  Future<void> checkPermission() async {
    _isChecking = true;
    notifyListeners();
    try {
      _status = await _service.checkStatus();
    } catch (_) {
      _status = LocationPermissionStatus.unsupported;
    } finally {
      _isChecking = false;
      notifyListeners();
    }
  }

  Future<LocationPermissionStatus> requestPermission() async {
    _isChecking = true;
    _openedSettingsNotice = false;
    notifyListeners();
    try {
      _status = await _service.requestPermission();
    } catch (_) {
      _status = LocationPermissionStatus.denied;
    } finally {
      _isChecking = false;
      notifyListeners();
    }
    return _status;
  }

  Future<bool> openAppSettings() async {
    try {
      final opened = await _service.openAppSettings();
      _openedSettingsNotice = opened;
      notifyListeners();
      return opened;
    } catch (_) {
      return false;
    }
  }
}
