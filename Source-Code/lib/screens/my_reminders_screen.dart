import 'package:material_ui/material_ui.dart';

import '../providers/reminder_provider.dart';
import '../theme/app_spacing.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/reminder_card.dart';

/// Filterable list of the user's personal active and completed reminders.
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
  bool _showCompleted = false;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final items = _showCompleted
        ? widget.reminderProvider.completedReminders
        : widget.reminderProvider.activeReminders;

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
                      child:
                          Text('My Reminders', style: textTheme.headlineMedium),
                    ),
                    FilledButton.icon(
                      onPressed: widget.onQuickAdd,
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Add'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  onChanged: widget.reminderProvider.setSearchQuery,
                  decoration: const InputDecoration(
                    hintText: 'Search reminders or places...',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    ChoiceChip(
                      label: Text(
                        'Active (${widget.reminderProvider.activeReminders.length})',
                      ),
                      selected: !_showCompleted,
                      onSelected: (_) =>
                          setState(() => _showCompleted = false),
                    ),
                    ChoiceChip(
                      label: Text(
                        'Completed (${widget.reminderProvider.completedReminders.length})',
                      ),
                      selected: _showCompleted,
                      onSelected: (_) => setState(() => _showCompleted = true),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? EmptyStateView(
                    icon: _showCompleted
                        ? Icons.history_outlined
                        : Icons.notifications_none_outlined,
                    title: _showCompleted
                        ? 'No completed reminders yet'
                        : 'No active reminders',
                    subtitle: _showCompleted
                        ? 'Reminders you mark done will appear here.'
                        : 'Tap Add to create your first reminder.',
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
                        onDelete: () =>
                            widget.reminderProvider.deleteReminder(reminder.id),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
