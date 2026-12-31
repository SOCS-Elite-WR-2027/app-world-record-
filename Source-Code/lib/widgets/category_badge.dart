import 'package:material_ui/material_ui.dart';

import '../models/reminder_category.dart';
import '../theme/app_spacing.dart';

/// Compact rounded badge displaying a reminder category's icon, color, and name.
class CategoryBadge extends StatelessWidget {
  const CategoryBadge({super.key, required this.category});

  final ReminderCategory category;

  @override
  Widget build(BuildContext context) {
    final color = category.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(category.icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            category.label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
