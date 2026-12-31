import 'package:material_ui/material_ui.dart';

import '../models/reminder.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/remindme_theme.dart';
import '../utils/date_formatter.dart';
import 'category_badge.dart';
import 'priority_chip.dart';

/// Attractive reminder card displaying title, description, location, date,
/// time, priority badge, and interactive completion status.
class ReminderCard extends StatelessWidget {
  const ReminderCard({
    super.key,
    required this.reminder,
    required this.onToggleComplete,
    this.onTap,
    this.onEdit,
    this.onRestore,
    this.onDelete,
  });

  final Reminder reminder;
  final VoidCallback onToggleComplete;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onRestore;
  final VoidCallback? onDelete;

  Color _priorityAccent() => switch (reminder.priority) {
        ReminderPriority.low => AppColors.priorityLow,
        ReminderPriority.medium => AppColors.priorityMedium,
        ReminderPriority.high => AppColors.priorityHigh,
      };

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final isDone = reminder.isCompleted;
    final accent = isDone ? AppColors.success : _priorityAccent();

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: RemindMeTheme.cardDecoration(context),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Priority / completion color stripe
                Container(width: 5, color: accent),
                Expanded(
                  child: Padding(
                    padding: AppSpacing.cardPadding,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            InkWell(
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusPill,
                              ),
                              onTap: onToggleComplete,
                              child: Padding(
                                padding: const EdgeInsets.only(
                                  top: 2,
                                  right: AppSpacing.sm,
                                  bottom: 2,
                                ),
                                child: Icon(
                                  isDone
                                      ? Icons.check_circle_rounded
                                      : Icons.radio_button_unchecked_rounded,
                                  size: 24,
                                  color: isDone
                                      ? AppColors.success
                                      : colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    reminder.title,
                                    style: textTheme.titleMedium?.copyWith(
                                      decoration: isDone
                                          ? TextDecoration.lineThrough
                                          : null,
                                      color: isDone
                                          ? colors.onSurfaceVariant
                                          : colors.onSurface,
                                    ),
                                  ),
                                  if (reminder.note.isNotEmpty) ...[
                                    const SizedBox(height: 3),
                                    Text(
                                      reminder.note,
                                      style: textTheme.bodySmall,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            if (isDone && onRestore != null)
                              IconButton(
                                onPressed: onRestore,
                                icon: Icon(
                                  Icons.restore_rounded,
                                  size: 20,
                                  color: colors.primary,
                                ),
                                tooltip: 'Restore reminder',
                                visualDensity: VisualDensity.compact,
                              ),
                            if (onEdit != null)
                              IconButton(
                                onPressed: onEdit,
                                icon: Icon(
                                  Icons.edit_outlined,
                                  size: 20,
                                  color: colors.onSurfaceVariant,
                                ),
                                tooltip: 'Edit reminder',
                                visualDensity: VisualDensity.compact,
                              ),
                            if (onDelete != null)
                              IconButton(
                                onPressed: onDelete,
                                icon: Icon(
                                  Icons.delete_outline_rounded,
                                  size: 20,
                                  color: colors.error,
                                ),
                                tooltip: 'Delete reminder',
                                visualDensity: VisualDensity.compact,
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),

                        // Category, Status, Priority, and Geofence Trigger badges
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.xs,
                          children: [
                            CategoryBadge(category: reminder.category),
                            _StatusBadge(isCompleted: isDone),
                            PriorityChip(priority: reminder.priority),
                            if (reminder.geofenceTrigger !=
                                GeofenceTrigger.none)
                              _TriggerBadge(trigger: reminder.geofenceTrigger),
                          ],
                        ),

                        if (reminder.placeName != null ||
                            reminder.scheduledAt != null) ...[
                          const SizedBox(height: AppSpacing.md),
                          const Divider(),
                          const SizedBox(height: AppSpacing.sm),
                          Wrap(
                            spacing: AppSpacing.md,
                            runSpacing: AppSpacing.xs,
                            children: [
                              if (reminder.placeName != null)
                                _MetaPill(
                                  icon: Icons.location_on_outlined,
                                  label:
                                      '${reminder.placeName} (${reminder.radiusMeters}m)',
                                  color: colors.primary,
                                ),
                              if (reminder.scheduledAt != null) ...[
                                _MetaPill(
                                  icon: Icons.calendar_today_outlined,
                                  label: DateFormatter.formatShortDate(
                                    reminder.scheduledAt!,
                                  ),
                                  color: colors.secondary,
                                ),
                                _MetaPill(
                                  icon: Icons.schedule_outlined,
                                  label: DateFormatter.formatTime(
                                    reminder.scheduledAt!,
                                  ),
                                  color: colors.primary,
                                ),
                              ],
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.isCompleted});

  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    final color = isCompleted ? AppColors.success : AppColors.primaryBlue;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isCompleted ? Icons.check_rounded : Icons.timelapse_rounded,
            size: 13,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            isCompleted ? 'Completed' : 'Pending',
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

class _TriggerBadge extends StatelessWidget {
  const _TriggerBadge({required this.trigger});

  final GeofenceTrigger trigger;

  @override
  Widget build(BuildContext context) {
    final (label, icon) = switch (trigger) {
      GeofenceTrigger.arrival => ('On arrival', Icons.login_rounded),
      GeofenceTrigger.departure => ('On departure', Icons.logout_rounded),
      GeofenceTrigger.both => ('Arrive & leave', Icons.swap_horiz_rounded),
      GeofenceTrigger.none => ('', Icons.location_off_outlined),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.secondaryPurple.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.secondaryPurple),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.secondaryPurple,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w500,
              ),
        ),
      ],
    );
  }
}
