/// Domain model representing the user's current position and address.
class CurrentLocation {
  const CurrentLocation({
    required this.latitude,
    required this.longitude,
    required this.address,
    this.accuracyMeters,
    required this.timestamp,
    this.isDemoFallback = false,
  });

  final double latitude;
  final double longitude;
  final String address;
  final double? accuracyMeters;
  final DateTime timestamp;

  /// True when returned by the offline demo provider rather than live GPS.
  final bool isDemoFallback;

  String get formattedCoordinates =>
      '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}';
}
