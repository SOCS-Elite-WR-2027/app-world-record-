import 'package:material_ui/material_ui.dart';

import '../models/saved_place.dart';
import '../providers/location_permission_provider.dart';
import '../providers/location_provider.dart';
import '../providers/notification_provider.dart';
import '../providers/reminder_provider.dart';
import '../theme/app_spacing.dart';
import '../theme/remindme_theme.dart';
import '../utils/constants.dart';
import '../widgets/current_location_card.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/geofence_monitor_card.dart';
import '../widgets/location_permission_card.dart';
import '../widgets/notification_alerts_card.dart';
import '../widgets/reminder_map_picker.dart';
import '../widgets/section_header.dart';

/// Map & saved places section featuring interactive tap-to-place reminder
/// markers, current location display, permission controls, and saved places CRUD.
class MapRemindersScreen extends StatefulWidget {
  const MapRemindersScreen({
    super.key,
    required this.reminderProvider,
    this.locationPermissionProvider,
    this.locationProvider,
    this.notificationProvider,
    this.onOpenReminderList,
  });

  final ReminderProvider reminderProvider;
  final LocationPermissionProvider? locationPermissionProvider;
  final LocationProvider? locationProvider;
  final NotificationProvider? notificationProvider;
  final VoidCallback? onOpenReminderList;

  @override
  State<MapRemindersScreen> createState() => _MapRemindersScreenState();
}

class _MapRemindersScreenState extends State<MapRemindersScreen> {
  int _selectedRadius = AppConstants.defaultRadiusMeters;

  void _showAddPlaceDialog(
    BuildContext context, {
    SelectedMapPoint? pinnedPoint,
  }) {
    final nameController = TextEditingController();
    final addressController = TextEditingController(
      text: pinnedPoint != null ? 'Pinned (${pinnedPoint.formatted})' : '',
    );

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          pinnedPoint != null ? 'Save pinned location' : 'Add saved place',
        ),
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
              widget.reminderProvider.addPlace(
                SavedPlace(
                  id: DateTime.now().microsecondsSinceEpoch.toString(),
                  name: name,
                  address: addressController.text.trim(),
                  defaultRadiusMeters: _selectedRadius,
                  latitude: pinnedPoint?.latitude,
                  longitude: pinnedPoint?.longitude,
                ),
              );
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Saved place "$name"')),
              );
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
    final places = widget.reminderProvider.places;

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
                      'Tap the map to drop a reminder location pin',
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

          // Interactive Map Marker Picker
          ReminderMapPicker(
            currentLocation: widget.locationProvider?.currentLocation,
            radiusMeters: _selectedRadius,
            onSaveMarkedPlace: (point) =>
                _showAddPlaceDialog(context, pinnedPoint: point),
          ),
          const SizedBox(height: AppSpacing.md),

          // Geofence radius selector chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Text('Radius:', style: textTheme.labelMedium),
                const SizedBox(width: AppSpacing.sm),
                ...AppConstants.radiusPresetsMeters.map(
                  (radius) => Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: ChoiceChip(
                      label: Text('${radius}m'),
                      selected: _selectedRadius == radius,
                      onSelected: (_) =>
                          setState(() => _selectedRadius = radius),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          if (widget.locationPermissionProvider != null) ...[
            LocationPermissionCard(
              provider: widget.locationPermissionProvider!,
            ),
            const SizedBox(height: AppSpacing.lg),
          ],

          if (widget.locationProvider != null &&
              widget.locationPermissionProvider != null) ...[
            CurrentLocationCard(
              locationProvider: widget.locationProvider!,
              permissionProvider: widget.locationPermissionProvider!,
            ),
            const SizedBox(height: AppSpacing.lg),
          ],

          GeofenceMonitorCard(reminders: widget.reminderProvider.reminders),
          const SizedBox(height: AppSpacing.lg),

          if (widget.notificationProvider != null) ...[
            NotificationAlertsCard(
              provider: widget.notificationProvider!,
              onTapNotification: (item) {
                widget.onOpenReminderList?.call();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Opened reminder: ${item.body}')),
                );
              },
            ),
            const SizedBox(height: AppSpacing.xl),
          ],

          SectionHeader(title: 'Saved Places (${places.length})'),
          const SizedBox(height: AppSpacing.sm),

          if (places.isEmpty)
            Container(
              decoration: RemindMeTheme.cardDecoration(context),
              child: EmptyStateView(
                icon: Icons.place_outlined,
                title: 'No saved places yet',
                subtitle:
                    'Tap the map pin button or Add to save Home, Work, or a store.',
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
                      onPressed: () {
                        widget.reminderProvider.deletePlace(place.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Removed "${place.name}"')),
                        );
                      },
                      icon: const Icon(Icons.delete_outline_rounded),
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
