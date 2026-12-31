import 'package:material_ui/material_ui.dart';

import '../models/reminder.dart';
import '../theme/app_spacing.dart';
import '../theme/remindme_theme.dart';
import '../utils/date_formatter.dart';
import 'priority_chip.dart';

/// Card widget displaying a single reminder summary with completion toggle.
class ReminderCard extends StatelessWidget {
  const ReminderCard({
    super.key,
    required this.reminder,
    required this.onToggleComplete,
    this.onTap,
    this.onDelete,
  });

  final Reminder reminder;
  final VoidCallback onToggleComplete;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: RemindMeTheme.cardDecoration(context),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          onTap: onTap,
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  onPressed: onToggleComplete,
                  icon: Icon(
                    reminder.isCompleted
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color: reminder.isCompleted
                        ? colors.primary
                        : colors.onSurfaceVariant,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              reminder.title,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    decoration: reminder.isCompleted
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          PriorityChip(priority: reminder.priority),
                        ],
                      ),
                      if (reminder.note.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          reminder.note,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                      if (reminder.placeName != null ||
                          reminder.scheduledAt != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          spacing: AppSpacing.md,
                          runSpacing: AppSpacing.xs,
                          children: [
                            if (reminder.placeName != null)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.location_on_outlined,
                                    size: 16,
                                    color: colors.primary,
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  Text(
                                    '${reminder.placeName} (${reminder.radiusMeters}m)',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            if (reminder.scheduledAt != null)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.schedule_outlined,
                                    size: 16,
                                    color: colors.secondary,
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  Text(
                                    DateFormatter.formatDateTime(
                                      reminder.scheduledAt!,
                                    ),
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                if (onDelete != null)
                  IconButton(
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline),
                    tooltip: 'Delete reminder',
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
