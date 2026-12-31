import 'package:material_ui/material_ui.dart';

import '../models/reminder.dart';
import '../providers/reminder_provider.dart';
import '../screens/add_reminder_screen.dart';

/// Shared UI helpers for editing and confirmed deletion of reminders.
Future<void> openEditReminderScreen(
  BuildContext context,
  ReminderProvider reminderProvider,
  Reminder reminder,
) {
  return Navigator.of(context).push(
    PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 320),
      pageBuilder: (ctx, animation, secondaryAnimation) => AddReminderScreen(
        reminderProvider: reminderProvider,
        existingReminder: reminder,
      ),
      transitionsBuilder: (ctx, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.04),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    ),
  );
}

/// Shows a confirmation dialog before deleting a reminder.
Future<bool> confirmAndDeleteReminder(
  BuildContext context,
  ReminderProvider reminderProvider,
  Reminder reminder,
) async {
  final colors = Theme.of(context).colorScheme;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Delete reminder?'),
      content: Text(
        'Are you sure you want to delete "${reminder.title}"? This action cannot be undone.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: colors.error,
            foregroundColor: colors.onError,
          ),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );

  if (confirmed == true) {
    await reminderProvider.deleteReminder(reminder.id);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Deleted "${reminder.title}"')),
      );
    }
    return true;
  }
  return false;
}
