import 'package:material_ui/material_ui.dart';

import '../models/reminder.dart';
import '../theme/app_colors.dart';

/// Compact semantic badge showing a reminder's priority level.
class PriorityChip extends StatelessWidget {
  const PriorityChip({super.key, required this.priority});

  final ReminderPriority priority;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (priority) {
      ReminderPriority.low => ('Low', AppColors.priorityLow),
      ReminderPriority.medium => ('Medium', AppColors.priorityMedium),
      ReminderPriority.high => ('High', AppColors.priorityHigh),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
