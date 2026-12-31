import 'package:material_ui/material_ui.dart';

/// Categories for organizing RemindMeThere tasks.
enum ReminderCategory {
  shopping,
  college,
  work,
  health,
  personal,
  travel,
}

/// Visual metadata (label, unique icon, and attractive color) for each category.
extension ReminderCategoryX on ReminderCategory {
  String get label => switch (this) {
        ReminderCategory.shopping => 'Shopping',
        ReminderCategory.college => 'College',
        ReminderCategory.work => 'Work',
        ReminderCategory.health => 'Health',
        ReminderCategory.personal => 'Personal',
        ReminderCategory.travel => 'Travel',
      };

  IconData get icon => switch (this) {
        ReminderCategory.shopping => Icons.shopping_bag_rounded,
        ReminderCategory.college => Icons.school_rounded,
        ReminderCategory.work => Icons.work_rounded,
        ReminderCategory.health => Icons.favorite_rounded,
        ReminderCategory.personal => Icons.person_rounded,
        ReminderCategory.travel => Icons.flight_takeoff_rounded,
      };

  Color get color => switch (this) {
        ReminderCategory.shopping => const Color(0xFFEC4899), // Rose Pink
        ReminderCategory.college => const Color(0xFF7C3AED), // Vibrant Purple
        ReminderCategory.work => const Color(0xFF2563EB), // Royal Blue
        ReminderCategory.health => const Color(0xFF10B981), // Emerald Green
        ReminderCategory.personal => const Color(0xFFF59E0B), // Warm Amber
        ReminderCategory.travel => const Color(0xFF06B6D4), // Sky Cyan
      };
}
