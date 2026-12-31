import 'package:material_ui/material_ui.dart';

import '../models/reminder.dart';
import '../services/geofence_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/remindme_theme.dart';

/// Displays battery-conscious geofence monitoring settings, active zone count,
/// and Android 10+ background location restriction guidance.
class GeofenceMonitorCard extends StatelessWidget {
  const GeofenceMonitorCard({
    super.key,
    required this.reminders,
    this.config = const GeofenceConfig(),
  });

  final List<Reminder> reminders;
  final GeofenceConfig config;

  void _showPolicyDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(
              Icons.battery_saver_rounded,
              color: AppColors.primaryBlue,
            ),
            SizedBox(width: AppSpacing.sm),
            Flexible(child: Text(BackgroundLocationPolicy.androidGuidanceTitle)),
          ],
        ),
        content: const Text(BackgroundLocationPolicy.androidGuidanceMessage),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final activeGeofenceCount = reminders
        .where(
          (r) =>
              !r.isCompleted && r.geofenceTrigger != GeofenceTrigger.none,
        )
        .length;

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
                  color: AppColors.secondaryPurple.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: const Icon(
                  Icons.battery_saver_rounded,
                  size: 22,
                  color: AppColors.secondaryPurple,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Geofence Monitoring', style: textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      '$activeGeofenceCount active trigger${activeGeofenceCount == 1 ? '' : 's'} • Battery-conscious mode',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(config.summaryLabel, style: textTheme.bodySmall),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Android background location is restricted unless explicitly enabled after foreground permission.',
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: () => _showPolicyDialog(context),
            icon: const Icon(Icons.shield_outlined, size: 18),
            label: const Text('Background location policy'),
          ),
        ],
      ),
    );
  }
}
