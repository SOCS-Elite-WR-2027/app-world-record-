import 'package:material_ui/material_ui.dart';

import '../models/reminder.dart';
import '../providers/reminder_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/remindme_theme.dart';
import '../utils/date_formatter.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/reminder_actions.dart';
import '../widgets/reminder_card.dart';
import '../widgets/section_header.dart';
import 'add_reminder_screen.dart';

/// Interactive calendar screen displaying reminders grouped by date.
/// Users can select any day to view, add (prefilled date), edit, complete,
/// restore, or delete reminders.
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({
    super.key,
    required this.reminderProvider,
    this.initialDate,
  });

  final ReminderProvider reminderProvider;
  final DateTime? initialDate;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  static const _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  static const _dayLabels = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

  late DateTime _selectedDate;
  late DateTime _displayedMonth;

  @override
  void initState() {
    super.initState();
    final base = widget.initialDate ?? DateTime.now();
    _selectedDate = DateTime(base.year, base.month, base.day);
    _displayedMonth = DateTime(base.year, base.month);
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  List<Reminder> _remindersForDate(DateTime date) {
    return widget.reminderProvider.reminders
        .where((r) => r.scheduledAt != null && _isSameDay(r.scheduledAt!, date))
        .toList();
  }

  bool _hasReminderOnDay(int day) {
    final target = DateTime(_displayedMonth.year, _displayedMonth.month, day);
    return widget.reminderProvider.reminders.any(
      (r) => r.scheduledAt != null && _isSameDay(r.scheduledAt!, target),
    );
  }

  void _previousMonth() {
    setState(() {
      _displayedMonth =
          DateTime(_displayedMonth.year, _displayedMonth.month - 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _displayedMonth =
          DateTime(_displayedMonth.year, _displayedMonth.month + 1);
    });
  }

  void _jumpToToday() {
    final now = DateTime.now();
    setState(() {
      _selectedDate = DateTime(now.year, now.month, now.day);
      _displayedMonth = DateTime(now.year, now.month);
    });
  }

  Future<void> _openAddForSelectedDate() async {
    await Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 320),
        pageBuilder: (ctx, animation, secondaryAnimation) => AddReminderScreen(
          reminderProvider: widget.reminderProvider,
          initialDate: _selectedDate,
        ),
        transitionsBuilder: (ctx, animation, secondaryAnimation, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final firstOfMonth = DateTime(_displayedMonth.year, _displayedMonth.month);
    final daysInMonth =
        DateUtils.getDaysInMonth(_displayedMonth.year, _displayedMonth.month);
    final leadingBlanks = firstOfMonth.weekday % 7; // Sunday = 0

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar'),
        actions: [
          TextButton(
            onPressed: _jumpToToday,
            child: const Text('Today'),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: ListenableBuilder(
        listenable: widget.reminderProvider,
        builder: (context, _) {
          final dayReminders = _remindersForDate(_selectedDate);

          return SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: ListView(
                  padding: AppSpacing.screenPadding,
                  children: [
                    // Monthly calendar card
                    Container(
                      padding: AppSpacing.cardPadding,
                      decoration: RemindMeTheme.cardDecoration(context),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton(
                                onPressed: _previousMonth,
                                icon: const Icon(Icons.chevron_left_rounded),
                                tooltip: 'Previous month',
                              ),
                              Text(
                                '${_monthNames[_displayedMonth.month - 1]} ${_displayedMonth.year}',
                                style: textTheme.titleLarge,
                              ),
                              IconButton(
                                onPressed: _nextMonth,
                                icon: const Icon(Icons.chevron_right_rounded),
                                tooltip: 'Next month',
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Row(
                            children: _dayLabels
                                .map(
                                  (label) => Expanded(
                                    child: Center(
                                      child: Text(
                                        label,
                                        style: textTheme.labelMedium,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 7,
                              mainAxisSpacing: 6,
                              crossAxisSpacing: 4,
                            ),
                            itemCount: leadingBlanks + daysInMonth,
                            itemBuilder: (context, index) {
                              if (index < leadingBlanks) {
                                return const SizedBox.shrink();
                              }
                              final day = index - leadingBlanks + 1;
                              final cellDate = DateTime(
                                _displayedMonth.year,
                                _displayedMonth.month,
                                day,
                              );
                              final isSelected =
                                  _isSameDay(cellDate, _selectedDate);
                              final isToday = _isSameDay(cellDate, today);
                              final hasItems = _hasReminderOnDay(day);

                              return InkWell(
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusPill,
                                ),
                                onTap: () =>
                                    setState(() => _selectedDate = cellDate),
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: isSelected
                                        ? AppColors.primaryGradient
                                        : null,
                                    borderRadius: BorderRadius.circular(
                                      AppSpacing.radiusPill,
                                    ),
                                    border: isToday && !isSelected
                                        ? Border.all(
                                            color: colors.primary,
                                            width: 1.5,
                                          )
                                        : null,
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        '$day',
                                        style: textTheme.bodyMedium?.copyWith(
                                          color: isSelected
                                              ? AppColors.pureWhite
                                              : colors.onSurface,
                                          fontWeight: isSelected || isToday
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                        ),
                                      ),
                                      if (hasItems)
                                        Container(
                                          margin: const EdgeInsets.only(top: 2),
                                          width: 5,
                                          height: 5,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: isSelected
                                                ? AppColors.pureWhite
                                                : AppColors.secondaryPurple,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxl),

                    // Selected date header
                    SectionHeader(
                      title:
                          '${DateFormatter.formatShortDate(_selectedDate)} (${dayReminders.length})',
                      trailing: FilledButton.icon(
                        onPressed: _openAddForSelectedDate,
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Add'),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    if (dayReminders.isEmpty)
                      Container(
                        decoration: RemindMeTheme.cardDecoration(context),
                        child: EmptyStateView(
                          icon: Icons.event_available_outlined,
                          title: 'No reminders on this date',
                          subtitle:
                              'Tap Add to schedule a reminder for ${DateFormatter.formatShortDate(_selectedDate)}.',
                          action: FilledButton.icon(
                            onPressed: _openAddForSelectedDate,
                            icon: const Icon(Icons.add_rounded),
                            label: const Text('Add for this date'),
                          ),
                        ),
                      )
                    else
                      ...dayReminders.map(
                        (reminder) => ReminderCard(
                          reminder: reminder,
                          onToggleComplete: () => widget.reminderProvider
                              .toggleComplete(reminder.id),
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
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
