import 'package:material_ui/material_ui.dart';

import '../providers/location_permission_provider.dart';
import '../services/location_permission_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/remindme_theme.dart';

/// User-friendly card explaining why location is needed and safely handling
/// granted, denied, permanently denied, and GPS-disabled states.
class LocationPermissionCard extends StatelessWidget {
  const LocationPermissionCard({
    super.key,
    required this.provider,
  });

  final LocationPermissionProvider provider;

  Future<void> _showRationaleDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.location_on_rounded, color: AppColors.primaryBlue),
            SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Text(LocalLocationPermissionService.rationaleTitle),
            ),
          ],
        ),
        content: const Text(LocalLocationPermissionService.rationaleMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Not now'),
          ),
          if (!provider.isPermanentlyDenied && !provider.isGranted)
            FilledButton(
              onPressed: () async {
                Navigator.of(ctx).pop();
                await provider.requestPermission();
              },
              child: const Text('Allow location'),
            ),
        ],
      ),
    );
  }

  Future<void> _handleOpenSettings(BuildContext context) async {
    final opened = await provider.openAppSettings();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          opened
              ? 'Open Android Settings → Apps → RemindMeThere → Permissions → Location.'
              : 'Unable to open app settings on this device.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final status = provider.status;

    final (icon, accent) = switch (status) {
      LocationPermissionStatus.granted => (
          Icons.check_circle_outline_rounded,
          AppColors.success,
        ),
      LocationPermissionStatus.denied => (
          Icons.location_off_outlined,
          AppColors.priorityMedium,
        ),
      LocationPermissionStatus.permanentlyDenied => (
          Icons.block_rounded,
          AppColors.priorityHigh,
        ),
      LocationPermissionStatus.serviceDisabled => (
          Icons.gps_off_rounded,
          AppColors.priorityMedium,
        ),
      LocationPermissionStatus.unsupported => (
          Icons.info_outline_rounded,
          AppColors.primaryBlue,
        ),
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
                child: Icon(icon, size: 22, color: accent),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      provider.statusLabel,
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Android location permission',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(provider.statusMessage, style: textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              if (status == LocationPermissionStatus.denied)
                FilledButton.icon(
                  onPressed: provider.isChecking
                      ? null
                      : () => provider.requestPermission(),
                  icon: const Icon(Icons.my_location_rounded, size: 18),
                  label: const Text('Allow location'),
                ),
              if (status == LocationPermissionStatus.permanentlyDenied ||
                  status == LocationPermissionStatus.serviceDisabled)
                FilledButton.icon(
                  onPressed: () => _handleOpenSettings(context),
                  icon: const Icon(Icons.settings_outlined, size: 18),
                  label: const Text('Open app settings'),
                ),
              OutlinedButton.icon(
                onPressed: () => _showRationaleDialog(context),
                icon: const Icon(Icons.help_outline_rounded, size: 18),
                label: const Text('Why needed?'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
