import 'package:material_ui/material_ui.dart';

import '../models/saved_place.dart';
import '../providers/location_permission_provider.dart';
import '../providers/location_provider.dart';
import '../providers/reminder_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/remindme_theme.dart';
import '../widgets/current_location_card.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/location_permission_card.dart';
import '../widgets/section_header.dart';

/// Map & saved places section for location-tagged reminders.
class MapRemindersScreen extends StatelessWidget {
  const MapRemindersScreen({
    super.key,
    required this.reminderProvider,
    this.locationPermissionProvider,
    this.locationProvider,
  });

  final ReminderProvider reminderProvider;
  final LocationPermissionProvider? locationPermissionProvider;
  final LocationProvider? locationProvider;

  void _showAddPlaceDialog(BuildContext context) {
    final nameController = TextEditingController();
    final addressController = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add saved place'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Place name',
                hintText: 'e.g. Home, Campus, Market',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: addressController,
              decoration: const InputDecoration(
                labelText: 'Address or note (optional)',
                hintText: 'e.g. Main Street entrance',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final name = nameController.text.trim();
              if (name.isEmpty) return;
              reminderProvider.addPlace(
                SavedPlace(
                  id: DateTime.now().microsecondsSinceEpoch.toString(),
                  name: name,
                  address: addressController.text.trim(),
                ),
              );
              Navigator.of(ctx).pop();
            },
            child: const Text('Save place'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final places = reminderProvider.places;

    return SafeArea(
      child: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Map & Places', style: textTheme.headlineMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Manage geofence zones and saved locations',
                      style: textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: () => _showAddPlaceDialog(context),
                icon: const Icon(Icons.add_location_alt_outlined, size: 18),
                label: const Text('Add'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),

          if (locationPermissionProvider != null) ...[
            LocationPermissionCard(provider: locationPermissionProvider!),
            const SizedBox(height: AppSpacing.lg),
          ],

          if (locationProvider != null &&
              locationPermissionProvider != null) ...[
            CurrentLocationCard(
              locationProvider: locationProvider!,
              permissionProvider: locationPermissionProvider!,
            ),
            const SizedBox(height: AppSpacing.xl),
          ],

          // Offline map preview canvas
          Container(
            height: 200,
            decoration: RemindMeTheme.heroDecoration(context),
            child: Stack(
              children: [
                Center(
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.pureWhite.withValues(alpha: 0.16),
                      border: Border.all(
                        color: AppColors.pureWhite.withValues(alpha: 0.45),
                        width: 2,
                      ),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.location_on,
                        size: 42,
                        color: AppColors.pureWhite,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: AppSpacing.lg,
                  right: AppSpacing.lg,
                  bottom: AppSpacing.lg,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.pureWhite.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.layers_outlined,
                          size: 18,
                          color: AppColors.pureWhite,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            'Offline map preview • ${places.length} saved zone${places.length == 1 ? '' : 's'}',
                            style: textTheme.labelMedium?.copyWith(
                              color: AppColors.pureWhite,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),

          SectionHeader(title: 'Saved Places (${places.length})'),
          const SizedBox(height: AppSpacing.sm),

          if (places.isEmpty)
            Container(
              decoration: RemindMeTheme.cardDecoration(context),
              child: EmptyStateView(
                icon: Icons.place_outlined,
                title: 'No saved places yet',
                subtitle:
                    'Add Home, Work, or your favorite store to tag reminders.',
                action: FilledButton.icon(
                  onPressed: () => _showAddPlaceDialog(context),
                  icon: const Icon(Icons.add_location_alt_outlined),
                  label: const Text('Save first place'),
                ),
              ),
            )
          else
            ...places.map(
              (place) => Container(
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                decoration: RemindMeTheme.cardDecoration(context),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.sm,
                    ),
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: colors.secondaryContainer,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusMd),
                      ),
                      child: Icon(
                        Icons.location_on_outlined,
                        color: colors.secondary,
                      ),
                    ),
                    title: Text(place.name, style: textTheme.titleMedium),
                    subtitle: Text(
                      place.address.isEmpty
                          ? '${place.defaultRadiusMeters}m radius'
                          : '${place.address} • ${place.defaultRadiusMeters}m',
                      style: textTheme.bodySmall,
                    ),
                    trailing: IconButton(
                      onPressed: () => reminderProvider.deletePlace(place.id),
                      icon: const Icon(Icons.delete_outline),
                      tooltip: 'Delete place',
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
