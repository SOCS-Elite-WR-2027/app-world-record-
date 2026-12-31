import 'package:material_ui/material_ui.dart';

import '../models/reminder.dart';
import '../providers/reminder_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/remindme_theme.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/reminder_actions.dart';
import '../widgets/reminder_card.dart';

enum _StatusFilter { all, active, completed }

/// Full reminder list screen with search, status & priority filters,
/// live summary banner, and attractive reminder cards.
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
  _StatusFilter _statusFilter = _StatusFilter.active;
  ReminderPriority? _priorityFilter;

  List<Reminder> _filteredReminders() {
    final query = widget.reminderProvider.searchQuery.trim().toLowerCase();
    return widget.reminderProvider.reminders.where((r) {
      final matchesStatus = switch (_statusFilter) {
        _StatusFilter.all => true,
        _StatusFilter.active => !r.isCompleted,
        _StatusFilter.completed => r.isCompleted,
      };
      if (!matchesStatus) return false;

      if (_priorityFilter != null && r.priority != _priorityFilter) {
        return false;
      }

      if (query.isEmpty) return true;
      return r.title.toLowerCase().contains(query) ||
          r.note.toLowerCase().contains(query) ||
          (r.placeName?.toLowerCase().contains(query) ?? false);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final items = _filteredReminders();
    final total = widget.reminderProvider.reminders.length;
    final activeCount = widget.reminderProvider.activeReminders.length;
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
                            '$activeCount pending • $completedCount completed • $total total',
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
                  onChanged: widget.reminderProvider.setSearchQuery,
                  decoration: const InputDecoration(
                    hintText: 'Search reminders or places...',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: Text('All ($total)'),
                        selected: _statusFilter == _StatusFilter.all,
                        onSelected: (_) =>
                            setState(() => _statusFilter = _StatusFilter.all),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      ChoiceChip(
                        label: Text('Active ($activeCount)'),
                        selected: _statusFilter == _StatusFilter.active,
                        onSelected: (_) => setState(
                          () => _statusFilter = _StatusFilter.active,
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
                      const SizedBox(width: AppSpacing.md),
                      ...ReminderPriority.values.map((priority) {
                        final selected = _priorityFilter == priority;
                        final label = priority.name[0].toUpperCase() +
                            priority.name.substring(1);
                        return Padding(
                          padding: const EdgeInsets.only(right: AppSpacing.sm),
                          child: FilterChip(
                            label: Text(label),
                            selected: selected,
                            onSelected: (value) => setState(
                              () => _priorityFilter = value ? priority : null,
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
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
                        icon: _statusFilter == _StatusFilter.completed
                            ? Icons.history_outlined
                            : Icons.notifications_none_outlined,
                        title: _statusFilter == _StatusFilter.completed
                            ? 'No completed reminders yet'
                            : 'No reminders found',
                        subtitle: _statusFilter == _StatusFilter.completed
                            ? 'Mark a reminder done to see it listed here.'
                            : 'Tap Add to create a new location or time reminder.',
                        action: _statusFilter != _StatusFilter.completed
                            ? FilledButton.icon(
                                onPressed: widget.onQuickAdd,
                                icon: const Icon(Icons.add_rounded),
                                label: const Text('Add reminder'),
                              )
                            : null,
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
