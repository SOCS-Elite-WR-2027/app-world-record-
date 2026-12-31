import 'package:material_ui/material_ui.dart';

import '../providers/location_permission_provider.dart';
import '../providers/location_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/remindme_theme.dart';

/// Displays the user's current address and coordinates with clear loading,
/// error, and retry states.
class CurrentLocationCard extends StatelessWidget {
  const CurrentLocationCard({
    super.key,
    required this.locationProvider,
    required this.permissionProvider,
  });

  final LocationProvider locationProvider;
  final LocationPermissionProvider permissionProvider;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final loc = locationProvider.currentLocation;
    final error = locationProvider.errorMessage;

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
                  color: AppColors.primaryBlue.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: const Icon(
                  Icons.my_location_rounded,
                  size: 22,
                  color: AppColors.primaryBlue,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Current Location', style: textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      'Address & GPS coordinates',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (!locationProvider.isLoading && loc != null)
                IconButton(
                  onPressed: () =>
                      locationProvider.fetchCurrentLocation(permissionProvider),
                  icon: const Icon(Icons.refresh_rounded),
                  tooltip: 'Refresh location',
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          if (locationProvider.isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: Row(
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.2),
                  ),
                  SizedBox(width: AppSpacing.md),
                  Expanded(child: Text('Getting your current location...')),
                ],
              ),
            )
          else if (error != null) ...[
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: colors.error.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                border: Border.all(color: colors.error.withValues(alpha: 0.35)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    size: 20,
                    color: colors.error,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      error,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton.icon(
              onPressed: () =>
                  locationProvider.fetchCurrentLocation(permissionProvider),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Retry'),
            ),
          ] else if (loc != null) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.place_outlined,
                  size: 18,
                  color: colors.secondary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    loc.address,
                    style: textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                Chip(
                  avatar: const Icon(Icons.explore_outlined, size: 16),
                  label: Text(loc.formattedCoordinates),
                ),
                if (loc.accuracyMeters != null)
                  Chip(
                    avatar: const Icon(Icons.gps_fixed_rounded, size: 15),
                    label: Text('±${loc.accuracyMeters!.round()}m'),
                  ),
              ],
            ),
            if (loc.isDemoFallback) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Demo location fallback • Add geolocator + geocoding for live GPS.',
                style: textTheme.bodySmall,
              ),
            ],
          ] else ...[
            Text(
              'Fetch your current address and coordinates to tag reminders accurately.',
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton.icon(
              onPressed: () =>
                  locationProvider.fetchCurrentLocation(permissionProvider),
              icon: const Icon(Icons.my_location_rounded, size: 18),
              label: const Text('Get current location'),
            ),
          ],
        ],
      ),
    );
  }
}
