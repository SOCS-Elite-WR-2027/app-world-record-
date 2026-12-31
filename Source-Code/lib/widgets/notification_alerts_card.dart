import 'package:material_ui/material_ui.dart';

import '../models/reminder.dart';
import '../providers/notification_provider.dart';
import '../services/notification_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/remindme_theme.dart';

/// Displays Android 13+ notification permission state and recent arrival/departure
/// alerts. Tapping an alert routes the user straight to the reminder list.
class NotificationAlertsCard extends StatelessWidget {
  const NotificationAlertsCard({
    super.key,
    required this.provider,
    this.onTapNotification,
  });

  final NotificationProvider provider;
  final ValueChanged<LocalNotificationMessage>? onTapNotification;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final status = provider.permissionStatus;
    final isGranted = status == NotificationPermissionStatus.granted;
    final accent = isGranted
        ? AppColors.success
        : status == NotificationPermissionStatus.permanentlyDenied
            ? AppColors.priorityHigh
            : AppColors.priorityMedium;

    final statusLabel = switch (status) {
      NotificationPermissionStatus.granted => 'Notifications enabled',
      NotificationPermissionStatus.denied => 'Notification permission needed',
      NotificationPermissionStatus.permanentlyDenied =>
        'Notifications permanently denied',
      NotificationPermissionStatus.unsupported =>
        'Notifications unavailable here',
    };

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: RemindMeTheme.cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Icon(
                  isGranted
                      ? Icons.notifications_active_rounded
                      : Icons.notifications_off_outlined,
                  size: 22,
                  color: accent,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(statusLabel, style: textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      'Arrival & departure alerts • ${provider.unreadCount} unread',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (!isGranted &&
              status != NotificationPermissionStatus.permanentlyDenied)
            FilledButton.icon(
              onPressed: () => provider.requestPermission(),
              icon: const Icon(Icons.notifications_outlined, size: 18),
              label: const Text('Allow notifications'),
            )
          else if (status == NotificationPermissionStatus.permanentlyDenied)
            Text(
              'Open Android Settings → Apps → RemindMeThere → Notifications to enable alerts manually.',
              style: textTheme.bodySmall,
            ),
          if (provider.notifications.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            const Divider(),
            ...provider.notifications.take(3).map(
                  (item) => Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        item.trigger == GeofenceTrigger.arrival
                            ? Icons.login_rounded
                            : Icons.logout_rounded,
                        color: item.isRead
                            ? Theme.of(context).colorScheme.onSurfaceVariant
                            : AppColors.primaryBlue,
                      ),
                      title: Text(
                        item.title,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight:
                              item.isRead ? FontWeight.w500 : FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(item.body, style: textTheme.bodySmall),
                      trailing: item.isRead
                          ? null
                          : Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.secondaryPurple,
                                shape: BoxShape.circle,
                              ),
                            ),
                      onTap: () {
                        provider.tapNotification(item);
                        onTapNotification?.call(item);
                      },
                    ),
                  ),
                ),
          ],
        ],
      ),
    );
  }
}
