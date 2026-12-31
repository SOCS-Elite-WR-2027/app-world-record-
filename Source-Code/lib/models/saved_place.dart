/// Saved place category used to organize frequent locations.
enum PlaceCategory { home, work, shopping, health, study, other }

/// Domain model representing a saved place for location-tagged reminders.
class SavedPlace {
  const SavedPlace({
    required this.id,
    required this.name,
    this.address = '',
    this.category = PlaceCategory.other,
    this.defaultRadiusMeters = 200,
    this.latitude,
    this.longitude,
  });

  final String id;
  final String name;
  final String address;
  final PlaceCategory category;
  final int defaultRadiusMeters;
  final double? latitude;
  final double? longitude;

  SavedPlace copyWith({
    String? id,
    String? name,
    String? address,
    PlaceCategory? category,
    int? defaultRadiusMeters,
    double? latitude,
    double? longitude,
  }) {
    return SavedPlace(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      category: category ?? this.category,
      defaultRadiusMeters: defaultRadiusMeters ?? this.defaultRadiusMeters,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'address': address,
        'category': category.name,
        'defaultRadiusMeters': defaultRadiusMeters,
        'latitude': latitude,
        'longitude': longitude,
      };

  factory SavedPlace.fromJson(Map<String, dynamic> json) {
    return SavedPlace(
      id: json['id'] as String,
      name: json['name'] as String,
      address: (json['address'] as String?) ?? '',
      category: PlaceCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => PlaceCategory.other,
      ),
      defaultRadiusMeters: (json['defaultRadiusMeters'] as int?) ?? 200,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );
  }
}
