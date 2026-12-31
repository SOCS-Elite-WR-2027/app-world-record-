import 'package:material_ui/material_ui.dart';

import '../models/current_location.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/remindme_theme.dart';

/// Selected map coordinate pair returned by [ReminderMapPicker].
class SelectedMapPoint {
  const SelectedMapPoint({
    required this.latitude,
    required this.longitude,
  });

  final double latitude;
  final double longitude;

  String get formatted =>
      '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}';
}

/// Interactive map picker displaying the user's current location dot and
/// allowing tap-to-place reminder markers with live coordinate updates.
///
/// Uses a clean offline vector canvas until `google_maps_flutter` and a
/// valid `com.google.android.geo.API_KEY` are configured.
class ReminderMapPicker extends StatefulWidget {
  const ReminderMapPicker({
    super.key,
    this.currentLocation,
    required this.radiusMeters,
    required this.onSaveMarkedPlace,
  });

  final CurrentLocation? currentLocation;
  final int radiusMeters;
  final ValueChanged<SelectedMapPoint> onSaveMarkedPlace;

  @override
  State<ReminderMapPicker> createState() => _ReminderMapPickerState();
}

class _ReminderMapPickerState extends State<ReminderMapPicker> {
  // Normalized marker offset inside the interactive map canvas (0..1).
  Offset _markerNormalized = const Offset(0.62, 0.42);
  bool _hasCustomMarker = false;

  double get _baseLat => widget.currentLocation?.latitude ?? 12.97160;
  double get _baseLng => widget.currentLocation?.longitude ?? 77.59460;

  SelectedMapPoint get _selectedPoint {
    final latOffset = (0.5 - _markerNormalized.dy) * 0.02;
    final lngOffset = (_markerNormalized.dx - 0.5) * 0.02;
    return SelectedMapPoint(
      latitude: _baseLat + latOffset,
      longitude: _baseLng + lngOffset,
    );
  }

  void _onTapMap(TapDownDetails details, BoxConstraints constraints) {
    final dx = (details.localPosition.dx / constraints.maxWidth).clamp(0.08, 0.92);
    final dy = (details.localPosition.dy / constraints.maxHeight).clamp(0.12, 0.85);
    setState(() {
      _markerNormalized = Offset(dx, dy);
      _hasCustomMarker = true;
    });
  }

  void _snapToCurrentLocation() {
    setState(() {
      _markerNormalized = const Offset(0.5, 0.5);
      _hasCustomMarker = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final point = _selectedPoint;

    return Container(
      decoration: RemindMeTheme.cardDecoration(context),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Interactive map canvas
          SizedBox(
            height: 240,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final markerX = _markerNormalized.dx * constraints.maxWidth;
                final markerY = _markerNormalized.dy * constraints.maxHeight;
                final ringSize = (widget.radiusMeters / 1000 * 52 + 46)
                    .clamp(48.0, 118.0);

                return GestureDetector(
                  key: const ValueKey('interactive_map_canvas'),
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (details) => _onTapMap(details, constraints),
                  child: Stack(
                    children: [
                      // Stylized vector map background
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _StylizedMapPainter(isDark: isDark),
                        ),
                      ),

                      // User's current location dot (center)
                      Positioned(
                        left: constraints.maxWidth * 0.5 - 18,
                        top: constraints.maxHeight * 0.5 - 18,
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primaryBlue.withValues(alpha: 0.2),
                          ),
                          child: Center(
                            child: Container(
                              width: 14,
                              height: 14,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.primaryBlue,
                                border: Border.all(
                                  color: AppColors.pureWhite,
                                  width: 2.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Selected reminder marker + geofence radius circle
                      Positioned(
                        left: markerX - ringSize / 2,
                        top: markerY - ringSize / 2,
                        child: IgnorePointer(
                          child: Container(
                            width: ringSize,
                            height: ringSize,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.secondaryPurple
                                  .withValues(alpha: 0.16),
                              border: Border.all(
                                color: AppColors.secondaryPurple
                                    .withValues(alpha: 0.55),
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: markerX - 20,
                        top: markerY - 38,
                        child: IgnorePointer(
                          child: Icon(
                            Icons.location_on_rounded,
                            size: 40,
                            color: _hasCustomMarker
                                ? AppColors.secondaryPurple
                                : AppColors.primaryBlue,
                            shadows: [
                              Shadow(
                                color: Colors.black.withValues(alpha: 0.28),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Top badge
                      Positioned(
                        top: AppSpacing.sm,
                        left: AppSpacing.sm,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: (isDark
                                    ? AppColors.darkSurface
                                    : AppColors.pureWhite)
                                .withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusPill,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.touch_app_outlined,
                                size: 14,
                                color: AppColors.secondaryPurple,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Tap map to move pin',
                                style: textTheme.labelSmall,
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Snap to current location button
                      Positioned(
                        right: AppSpacing.sm,
                        bottom: AppSpacing.sm,
                        child: Material(
                          color: isDark
                              ? AppColors.darkSurface
                              : AppColors.pureWhite,
                          shape: const CircleBorder(),
                          elevation: 2,
                          child: IconButton(
                            onPressed: _snapToCurrentLocation,
                            icon: const Icon(
                              Icons.my_location_rounded,
                              size: 20,
                              color: AppColors.primaryBlue,
                            ),
                            tooltip: 'Pin current location',
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          // Footer with marker coordinates and save button
          Padding(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.pin_drop_outlined,
                      size: 18,
                      color: AppColors.secondaryPurple,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _hasCustomMarker
                                ? 'Selected marker coordinates'
                                : 'Default reminder marker',
                            style: textTheme.labelMedium,
                          ),
                          Text(
                            point.formatted,
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: () => widget.onSaveMarkedPlace(point),
                      icon: const Icon(Icons.add_location_alt_outlined, size: 18),
                      label: const Text('Save pin'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Offline map preview • Add google_maps_flutter & API key for live Google Maps tiles.',
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StylizedMapPainter extends CustomPainter {
  const _StylizedMapPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()
      ..color = isDark ? const Color(0xFF182038) : const Color(0xFFEAF1FF);
    canvas.drawRect(Offset.zero & size, bgPaint);

    // Subtle park blocks
    final parkPaint = Paint()
      ..color = isDark
          ? const Color(0xFF1F3438)
          : const Color(0xFFD6F3E8);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.06, size.height * 0.14, 78, 48),
        const Radius.circular(12),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.68, size.height * 0.62, 92, 54),
        const Radius.circular(14),
      ),
      parkPaint,
    );

    // Minor street grid
    final gridPaint = Paint()
      ..color = isDark ? const Color(0xFF283354) : const Color(0xFFD5E2FC)
      ..strokeWidth = 2;
    for (double x = 0.15; x < 1; x += 0.2) {
      canvas.drawLine(
        Offset(size.width * x, 0),
        Offset(size.width * x, size.height),
        gridPaint,
      );
    }
    for (double y = 0.2; y < 1; y += 0.24) {
      canvas.drawLine(
        Offset(0, size.height * y),
        Offset(size.width, size.height * y),
        gridPaint,
      );
    }

    // Main avenues
    final roadPaint = Paint()
      ..color = isDark ? const Color(0xFF33416B) : AppColors.pureWhite
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(0, size.height * 0.48),
      Offset(size.width, size.height * 0.38),
      roadPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.34, 0),
      Offset(size.width * 0.56, size.height),
      roadPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _StylizedMapPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
