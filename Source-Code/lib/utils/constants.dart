/// App-wide constants and storage keys for RemindMeThere.
abstract final class AppConstants {
  static const String appName = 'RemindMeThere';
  static const String remindersStorageKey = 'remindmethere_reminders_v1';
  static const String placesStorageKey = 'remindmethere_places_v1';
  static const String themeModeStorageKey = 'remindmethere_theme_mode_v1';

  static const int minRadiusMeters = 50;
  static const int maxRadiusMeters = 5000;
  static const int defaultRadiusMeters = 200;
  static const List<int> radiusPresetsMeters = [100, 200, 500, 1000];
}
