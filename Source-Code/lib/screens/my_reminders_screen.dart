import 'package:material_ui/material_ui.dart';

import '../models/reminder.dart';
import '../models/reminder_category.dart';
import '../providers/reminder_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/remindme_theme.dart';
import '../utils/date_formatter.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/reminder_actions.dart';
import '../widgets/reminder_card.dart';

enum _StatusFilter { all, pending, completed }

/// Full reminder list screen with live search and combined filters for
/// Completed, Pending, High Priority, Location, and Date.
class MyRemindersScreen extends StatefulWidget {
  const MyRemindersScreen({
    super.key,
    required this.reminderProvider,
    required this.onQuickAdd,
  });

  final ReminderProvider reminderProvider;
  final VoidCallback onQuickAdd;

  @override
  State<MyRemindersScreen> createState() => _MyRemindersScreenState();
}

class _MyRemindersScreenState extends State<MyRemindersScreen> {
  final _searchController = TextEditingController();

  _StatusFilter _statusFilter = _StatusFilter.all;
  bool _highPriorityOnly = false;
  ReminderCategory? _categoryFilter;
  String? _locationFilter;
  DateTime? _dateFilter;

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.reminderProvider.searchQuery;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _hasActiveFilters =>
      _searchController.text.trim().isNotEmpty ||
      _statusFilter != _StatusFilter.all ||
      _highPriorityOnly ||
      _categoryFilter != null ||
      _locationFilter != null ||
      _dateFilter != null;

  List<String> _availableLocations() {
    final seen = <String, String>{};
    for (final place in widget.reminderProvider.places) {
      final key = place.name.trim().toLowerCase();
      if (key.isNotEmpty) seen.putIfAbsent(key, () => place.name.trim());
    }
    for (final reminder in widget.reminderProvider.reminders) {
      final name = reminder.placeName?.trim() ?? '';
      final key = name.toLowerCase();
      if (key.isNotEmpty) seen.putIfAbsent(key, () => name);
    }
    final list = seen.values.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return list;
  }

  List<Reminder> _filteredReminders() {
    final query = _searchController.text.trim().toLowerCase();
    final locationKey = _locationFilter?.trim().toLowerCase();
    final dateFilter = _dateFilter;

    return widget.reminderProvider.reminders.where((r) {
      // Status filter
      final matchesStatus = switch (_statusFilter) {
        _StatusFilter.all => true,
        _StatusFilter.pending => !r.isCompleted,
        _StatusFilter.completed => r.isCompleted,
      };
      if (!matchesStatus) return false;

      // High priority filter
      if (_highPriorityOnly && r.priority != ReminderPriority.high) {
        return false;
      }

      // Category filter
      if (_categoryFilter != null && r.category != _categoryFilter) {
        return false;
      }

      // Location filter
      if (locationKey != null && locationKey.isNotEmpty) {
        final placeKey = r.placeName?.trim().toLowerCase() ?? '';
        if (placeKey != locationKey) return false;
      }

      // Date filter (exact year-month-day match)
      if (dateFilter != null) {
        final scheduled = r.scheduledAt;
        if (scheduled == null) return false;
        if (scheduled.year != dateFilter.year ||
            scheduled.month != dateFilter.month ||
            scheduled.day != dateFilter.day) {
          return false;
        }
      }

      // Search query
      if (query.isEmpty) return true;
      return r.title.toLowerCase().contains(query) ||
          r.note.toLowerCase().contains(query) ||
          (r.placeName?.toLowerCase().contains(query) ?? false);
    }).toList();
  }

  Future<void> _pickDateFilter() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateFilter ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null && mounted) {
      setState(() => _dateFilter = picked);
    }
  }

  Future<void> _pickLocationFilter() async {
    final locations = _availableLocations();
    final selected = await showModalBottomSheet<String?>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.xs,
                AppSpacing.xl,
                AppSpacing.sm,
              ),
              child: Text(
                'Filter by location',
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.public_rounded),
              title: const Text('All locations'),
              trailing: _locationFilter == null
                  ? const Icon(Icons.check_rounded)
                  : null,
              onTap: () => Navigator.of(ctx).pop(''),
            ),
            if (locations.isEmpty)
              const Padding(
                padding: EdgeInsets.all(AppSpacing.xl),
                child: Text('No saved or tagged locations yet.'),
              )
            else
              ...locations.map(
                (loc) => ListTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: Text(loc),
                  trailing: _locationFilter?.toLowerCase() == loc.toLowerCase()
                      ? const Icon(Icons.check_rounded)
                      : null,
                  onTap: () => Navigator.of(ctx).pop(loc),
                ),
              ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );

    if (selected != null && mounted) {
      setState(() => _locationFilter = selected.isEmpty ? null : selected);
    }
  }

  Future<void> _pickCategoryFilter() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.xs,
                AppSpacing.xl,
                AppSpacing.sm,
              ),
              child: Text(
                'Filter by category',
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.apps_rounded),
              title: const Text('All categories'),
              trailing: _categoryFilter == null
                  ? const Icon(Icons.check_rounded)
                  : null,
              onTap: () => Navigator.of(ctx).pop(''),
            ),
            ...ReminderCategory.values.map(
              (cat) => ListTile(
                leading: Icon(cat.icon, color: cat.color),
                title: Text(cat.label),
                trailing: _categoryFilter == cat
                    ? const Icon(Icons.check_rounded)
                    : null,
                onTap: () => Navigator.of(ctx).pop(cat.name),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );

    if (selected != null && mounted) {
      setState(() {
        _categoryFilter = selected.isEmpty
            ? null
            : ReminderCategory.values.firstWhere((c) => c.name == selected);
      });
    }
  }

  void _clearAllFilters() {
    _searchController.clear();
    widget.reminderProvider.setSearchQuery('');
    setState(() {
      _statusFilter = _StatusFilter.all;
      _highPriorityOnly = false;
      _categoryFilter = null;
      _locationFilter = null;
      _dateFilter = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final items = _filteredReminders();
    final total = widget.reminderProvider.reminders.length;
    final pendingCount = widget.reminderProvider.activeReminders.length;
    final completedCount = widget.reminderProvider.completedReminders.length;

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.lg,
              AppSpacing.xl,
              AppSpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('My Reminders', style: textTheme.headlineMedium),
                          const SizedBox(height: 2),
                          Text(
                            '$pendingCount pending • $completedCount completed • $total total',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusMd),
                        boxShadow: AppColors.primaryGlowShadow,
                      ),
                      child: FilledButton.icon(
                        onPressed: widget.onQuickAdd,
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                        ),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Add'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    widget.reminderProvider.setSearchQuery(value);
                    setState(() {});
                  },
                  decoration: InputDecoration(
                    hintText: 'Search reminders or places...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              widget.reminderProvider.setSearchQuery('');
                              setState(() {});
                            },
                            icon: const Icon(Icons.close_rounded),
                            tooltip: 'Clear search',
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: const Text('All'),
                        selected: _statusFilter == _StatusFilter.all,
                        onSelected: (_) =>
                            setState(() => _statusFilter = _StatusFilter.all),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      ChoiceChip(
                        label: Text('Pending ($pendingCount)'),
                        selected: _statusFilter == _StatusFilter.pending,
                        onSelected: (_) => setState(
                          () => _statusFilter = _StatusFilter.pending,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      ChoiceChip(
                        label: Text('Completed ($completedCount)'),
                        selected: _statusFilter == _StatusFilter.completed,
                        onSelected: (_) => setState(
                          () => _statusFilter = _StatusFilter.completed,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      FilterChip(
                        avatar: const Icon(
                          Icons.flag_rounded,
                          size: 16,
                          color: AppColors.priorityHigh,
                        ),
                        label: const Text('High Priority'),
                        selected: _highPriorityOnly,
                        onSelected: (value) =>
                            setState(() => _highPriorityOnly = value),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      InputChip(
                        avatar: Icon(
                          _categoryFilter?.icon ?? Icons.category_outlined,
                          size: 16,
                          color: _categoryFilter?.color,
                        ),
                        label: Text(_categoryFilter?.label ?? 'Category'),
                        selected: _categoryFilter != null,
                        onPressed: _pickCategoryFilter,
                        onDeleted: _categoryFilter != null
                            ? () => setState(() => _categoryFilter = null)
                            : null,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      InputChip(
                        avatar: const Icon(Icons.location_on_outlined, size: 16),
                        label: Text(_locationFilter ?? 'Location'),
                        selected: _locationFilter != null,
                        onPressed: _pickLocationFilter,
                        onDeleted: _locationFilter != null
                            ? () => setState(() => _locationFilter = null)
                            : null,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      InputChip(
                        avatar: const Icon(
                          Icons.calendar_today_outlined,
                          size: 15,
                        ),
                        label: Text(
                          _dateFilter != null
                              ? DateFormatter.formatShortDate(_dateFilter!)
                              : 'Date',
                        ),
                        selected: _dateFilter != null,
                        onPressed: _pickDateFilter,
                        onDeleted: _dateFilter != null
                            ? () => setState(() => _dateFilter = null)
                            : null,
                      ),
                    ],
                  ),
                ),
                if (_hasActiveFilters) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Showing ${items.length} of $total reminder${total == 1 ? '' : 's'}',
                        style: textTheme.bodySmall,
                      ),
                      TextButton.icon(
                        onPressed: _clearAllFilters,
                        icon: const Icon(Icons.filter_alt_off_outlined, size: 16),
                        label: const Text('Clear filters'),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Container(
                      decoration: RemindMeTheme.cardDecoration(context),
                      child: EmptyStateView(
                        icon: _hasActiveFilters
                            ? Icons.search_off_rounded
                            : Icons.notifications_none_outlined,
                        title: _hasActiveFilters
                            ? 'No matching reminders'
                            : 'No reminders yet',
                        subtitle: _hasActiveFilters
                            ? 'Try adjusting or clearing your active filters.'
                            : 'Tap Add to create a new location or time reminder.',
                        action: _hasActiveFilters
                            ? OutlinedButton.icon(
                                onPressed: _clearAllFilters,
                                icon: const Icon(Icons.filter_alt_off_outlined),
                                label: const Text('Clear filters'),
                              )
                            : FilledButton.icon(
                                onPressed: widget.onQuickAdd,
                                icon: const Icon(Icons.add_rounded),
                                label: const Text('Add reminder'),
                              ),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.xl,
                      AppSpacing.sm,
                      AppSpacing.xl,
                      AppSpacing.xl,
                    ),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final reminder = items[index];
                      return ReminderCard(
                        reminder: reminder,
                        onToggleComplete: () =>
                            widget.reminderProvider.toggleComplete(reminder.id),
                        onRestore: () => widget.reminderProvider
                            .restoreReminder(reminder.id),
                        onEdit: () => openEditReminderScreen(
                          context,
                          widget.reminderProvider,
                          reminder,
                        ),
                        onDelete: () => confirmAndDeleteReminder(
                          context,
                          widget.reminderProvider,
                          reminder,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
