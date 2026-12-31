import 'package:material_ui/material_ui.dart';

import '../models/reminder.dart';
import '../models/reminder_category.dart';
import '../providers/reminder_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/remindme_theme.dart';
import '../utils/constants.dart';
import '../utils/date_formatter.dart';
import '../utils/validators.dart';
import '../widgets/section_header.dart';

/// Full Add Reminder screen featuring task title, description, date & time
/// pickers, location selection with radius presets, priority chips, complete
/// form validation, and Save button.
class AddReminderScreen extends StatefulWidget {
  const AddReminderScreen({
    super.key,
    required this.reminderProvider,
    this.existingReminder,
    this.initialDate,
    this.initialTime,
  });

  final ReminderProvider reminderProvider;
  final Reminder? existingReminder;
  final DateTime? initialDate;
  final TimeOfDay? initialTime;

  @override
  State<AddReminderScreen> createState() => _AddReminderScreenState();
}

class _AddReminderScreenState extends State<AddReminderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _customLocationController = TextEditingController();
  late final TextEditingController _radiusController;

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  String? _selectedPlaceId;
  int _selectedRadius = AppConstants.defaultRadiusMeters;
  GeofenceTrigger _selectedTrigger = GeofenceTrigger.none;
  ReminderCategory _selectedCategory = ReminderCategory.personal;
  ReminderPriority _selectedPriority = ReminderPriority.medium;

  bool _dateError = false;
  bool _timeError = false;
  bool _isSaving = false;

  bool get _isEditing => widget.existingReminder != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingReminder;
    if (existing != null) {
      _titleController.text = existing.title;
      _descriptionController.text = existing.note;
      _customLocationController.text = existing.placeName ?? '';
      _selectedPlaceId = existing.placeId;
      _selectedRadius = existing.radiusMeters;
      _selectedTrigger = existing.geofenceTrigger;
      _selectedCategory = existing.category;
      _selectedPriority = existing.priority;
      if (existing.scheduledAt != null) {
        _selectedDate = existing.scheduledAt;
        _selectedTime = TimeOfDay.fromDateTime(existing.scheduledAt!);
      }
    } else {
      _selectedDate = widget.initialDate;
      _selectedTime = widget.initialTime;
    }
    _radiusController = TextEditingController(text: '$_selectedRadius');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _customLocationController.dispose();
    _radiusController.dispose();
    super.dispose();
  }

  void _setRadius(int value) {
    final clamped = value.clamp(
      AppConstants.minRadiusMeters,
      AppConstants.maxRadiusMeters,
    );
    setState(() {
      _selectedRadius = clamped;
      _radiusController.text = '$clamped';
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = picked;
        _dateError = false;
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedTime = picked;
        _timeError = false;
      });
    }
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final dt = DateTime(2000, 1, 1, time.hour, time.minute);
    return DateFormatter.formatTime(dt);
  }

  Future<void> _handleSave() async {
    final formValid = _formKey.currentState?.validate() ?? false;
    final missingDate = _selectedDate == null;
    final missingTime = _selectedTime == null;

    setState(() {
      _dateError = missingDate;
      _timeError = missingTime;
    });

    if (!formValid || missingDate || missingTime) return;

    setState(() => _isSaving = true);

    final scheduledAt = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );

    String placeName = _customLocationController.text.trim();
    if (_selectedPlaceId != null) {
      final matches = widget.reminderProvider.places
          .where((p) => p.id == _selectedPlaceId)
          .toList();
      if (matches.isNotEmpty) {
        placeName = matches.first.name;
      }
    }

    final existing = widget.existingReminder;
    final reminder = Reminder(
      id: existing?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      note: _descriptionController.text.trim(),
      placeId: _selectedPlaceId,
      placeName: placeName.isEmpty ? null : placeName,
      radiusMeters: _selectedRadius,
      geofenceTrigger: _selectedTrigger,
      category: _selectedCategory,
      scheduledAt: scheduledAt,
      priority: _selectedPriority,
      repeatRule: existing?.repeatRule ?? RepeatRule.none,
      isCompleted: existing?.isCompleted ?? false,
      isSnoozed: existing?.isSnoozed ?? false,
      createdAt: existing?.createdAt ?? DateTime.now(),
      completedAt: existing?.completedAt,
    );

    if (_isEditing) {
      await widget.reminderProvider.updateReminder(reminder);
    } else {
      await widget.reminderProvider.addReminder(reminder);
    }
    if (!mounted) return;

    setState(() => _isSaving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isEditing
              ? 'Reminder "${reminder.title}" updated'
              : 'Reminder "${reminder.title}" saved',
        ),
      ),
    );
    Navigator.of(context).pop(reminder);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final savedPlaces = widget.reminderProvider.places;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Reminder' : 'Add Reminder'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: ListView(
                padding: AppSpacing.screenPadding,
                children: [
                  // Task details card
                  const SectionHeader(title: 'Task Details'),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: AppSpacing.cardPaddingLarge,
                    decoration: RemindMeTheme.cardDecoration(context),
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _titleController,
                          textCapitalization: TextCapitalization.sentences,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Task title',
                            hintText: 'e.g. Pick up prescription',
                            prefixIcon: Icon(Icons.task_alt_outlined),
                          ),
                          validator: (value) {
                            final trimmed = value?.trim() ?? '';
                            if (trimmed.isEmpty) {
                              return 'Task title is required';
                            }
                            if (trimmed.length < 3) {
                              return 'Title must be at least 3 characters';
                            }
                            return Validators.maxLength(
                              value,
                              80,
                              label: 'Task title',
                            );
                          },
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        TextFormField(
                          controller: _descriptionController,
                          maxLines: 3,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: const InputDecoration(
                            labelText: 'Description (optional)',
                            hintText: 'Add helpful notes or checklist details',
                            alignLabelWithHint: true,
                            prefixIcon: Icon(Icons.notes_outlined),
                          ),
                          validator: (value) => Validators.maxLength(
                            value,
                            300,
                            label: 'Description',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  // Date & Time card
                  const SectionHeader(title: 'Schedule'),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: AppSpacing.cardPaddingLarge,
                    decoration: RemindMeTheme.cardDecoration(context),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _PickerTile(
                            label: 'Date',
                            value: _selectedDate != null
                                ? DateFormatter.formatShortDate(_selectedDate!)
                                : 'Select date',
                            icon: Icons.calendar_today_outlined,
                            hasError: _dateError,
                            errorText: 'Date is required',
                            onTap: _pickDate,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: _PickerTile(
                            label: 'Time',
                            value: _selectedTime != null
                                ? _formatTimeOfDay(_selectedTime!)
                                : 'Select time',
                            icon: Icons.schedule_outlined,
                            hasError: _timeError,
                            errorText: 'Time is required',
                            onTap: _pickTime,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  // Location selection card
                  const SectionHeader(title: 'Location'),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: AppSpacing.cardPaddingLarge,
                    decoration: RemindMeTheme.cardDecoration(context),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (savedPlaces.isNotEmpty) ...[
                          Text('Saved places', style: textTheme.labelMedium),
                          const SizedBox(height: AppSpacing.sm),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: savedPlaces.map((place) {
                              final selected = _selectedPlaceId == place.id;
                              return ChoiceChip(
                                avatar: Icon(
                                  Icons.place_outlined,
                                  size: 16,
                                  color: selected
                                      ? colors.onSecondaryContainer
                                      : colors.primary,
                                ),
                                label: Text(place.name),
                                selected: selected,
                                onSelected: (isSelected) {
                                  setState(() {
                                    _selectedPlaceId =
                                        isSelected ? place.id : null;
                                    if (isSelected) {
                                      _customLocationController.text =
                                          place.name;
                                      _selectedRadius =
                                          place.defaultRadiusMeters;
                                      _radiusController.text =
                                          '${place.defaultRadiusMeters}';
                                    }
                                  });
                                },
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                        ],
                        TextFormField(
                          controller: _customLocationController,
                          onChanged: (_) {
                            setState(() {
                              if (_selectedPlaceId != null) {
                                _selectedPlaceId = null;
                              }
                            });
                          },
                          decoration: const InputDecoration(
                            labelText: 'Location name',
                            hintText: 'e.g. City Pharmacy, Campus Library',
                            prefixIcon: Icon(Icons.location_on_outlined),
                          ),
                          validator: (value) {
                            if (_selectedPlaceId != null) return null;
                            return Validators.requiredField(
                              value,
                              label: 'Location',
                            );
                          },
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Trigger radius', style: textTheme.labelMedium),
                            Text(
                              '${_selectedRadius}m',
                              style: textTheme.titleSmall?.copyWith(
                                color: colors.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Slider(
                          value: _selectedRadius
                              .clamp(
                                AppConstants.minRadiusMeters,
                                AppConstants.maxRadiusMeters,
                              )
                              .toDouble(),
                          min: AppConstants.minRadiusMeters.toDouble(),
                          max: AppConstants.maxRadiusMeters.toDouble(),
                          divisions: 99,
                          label: '${_selectedRadius}m',
                          onChanged: (val) => _setRadius(val.round()),
                        ),
                        Wrap(
                          spacing: AppSpacing.sm,
                          children: AppConstants.radiusPresetsMeters.map((r) {
                            return ChoiceChip(
                              label: Text('${r}m'),
                              selected: _selectedRadius == r,
                              onSelected: (_) => _setRadius(r),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextFormField(
                          controller: _radiusController,
                          keyboardType: TextInputType.number,
                          onChanged: (val) {
                            final parsed = int.tryParse(val.trim());
                            if (parsed != null &&
                                parsed >= AppConstants.minRadiusMeters &&
                                parsed <= AppConstants.maxRadiusMeters) {
                              setState(() => _selectedRadius = parsed);
                            }
                          },
                          decoration: const InputDecoration(
                            labelText: 'Custom radius (meters)',
                            hintText: '50 - 5000',
                            prefixIcon: Icon(Icons.radar_outlined),
                          ),
                          validator: (value) => Validators.radiusMeters(
                            value,
                            min: AppConstants.minRadiusMeters,
                            max: AppConstants.maxRadiusMeters,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        // Live summary of selected location and radius
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.sm,
                          ),
                          decoration: BoxDecoration(
                            color: colors.primaryContainer.withValues(
                              alpha: 0.45,
                            ),
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusMd,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.track_changes_rounded,
                                size: 18,
                                color: colors.primary,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  _customLocationController.text.trim().isEmpty
                                      ? 'No location selected • ${_selectedRadius}m radius'
                                      : '${_customLocationController.text.trim()} • ${_selectedRadius}m radius',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colors.onPrimaryContainer,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text('Geofence trigger', style: textTheme.labelMedium),
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: GeofenceTrigger.values.map((trigger) {
                            final label = switch (trigger) {
                              GeofenceTrigger.none => 'None',
                              GeofenceTrigger.arrival => 'On Arrival',
                              GeofenceTrigger.departure => 'On Departure',
                              GeofenceTrigger.both => 'Arrival & Departure',
                            };
                            return ChoiceChip(
                              label: Text(label),
                              selected: _selectedTrigger == trigger,
                              onSelected: (_) =>
                                  setState(() => _selectedTrigger = trigger),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  // Category selection card
                  const SectionHeader(title: 'Category'),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: AppSpacing.cardPadding,
                    decoration: RemindMeTheme.cardDecoration(context),
                    child: Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: ReminderCategory.values.map((category) {
                        final isSelected = _selectedCategory == category;
                        return ChoiceChip(
                          avatar: Icon(
                            category.icon,
                            size: 16,
                            color: category.color,
                          ),
                          label: Text(category.label),
                          selected: isSelected,
                          onSelected: (_) =>
                              setState(() => _selectedCategory = category),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  // Priority selection card
                  const SectionHeader(title: 'Priority'),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: AppSpacing.cardPadding,
                    decoration: RemindMeTheme.cardDecoration(context),
                    child: Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: ReminderPriority.values.map((priority) {
                        final (label, color) = switch (priority) {
                          ReminderPriority.low => (
                              'Low',
                              AppColors.priorityLow,
                            ),
                          ReminderPriority.medium => (
                              'Medium',
                              AppColors.priorityMedium,
                            ),
                          ReminderPriority.high => (
                              'High',
                              AppColors.priorityHigh,
                            ),
                        };
                        final isSelected = _selectedPriority == priority;
                        return ChoiceChip(
                          avatar: Icon(
                            Icons.flag_rounded,
                            size: 16,
                            color: color,
                          ),
                          label: Text(label),
                          selected: isSelected,
                          onSelected: (_) =>
                              setState(() => _selectedPriority = priority),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  // Save button
                  Container(
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      boxShadow: AppColors.primaryGlowShadow,
                    ),
                    child: FilledButton.icon(
                      onPressed: _isSaving ? null : _handleSave,
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        disabledBackgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      icon: _isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.pureWhite,
                                ),
                              ),
                            )
                          : const Icon(Icons.check_circle_outline_rounded),
                      label: Text(
                        _isEditing ? 'Update reminder' : 'Save reminder',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PickerTile extends StatelessWidget {
  const _PickerTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.hasError,
    required this.errorText,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final bool hasError;
  final String errorText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final borderColor = hasError ? colors.error : colors.outline;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: textTheme.labelMedium),
        const SizedBox(height: AppSpacing.xs),
        InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(
                color: borderColor,
                width: hasError ? 1.4 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: hasError ? colors.error : colors.primary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    value,
                    style: textTheme.bodyMedium?.copyWith(
                      color: hasError ? colors.error : colors.onSurface,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 6),
          Text(
            errorText,
            style: textTheme.bodySmall?.copyWith(color: colors.error),
          ),
        ],
      ],
    );
  }
}
