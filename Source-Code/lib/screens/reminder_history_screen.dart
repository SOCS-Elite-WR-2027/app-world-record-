import 'package:material_ui/material_ui.dart';

import '../widgets/empty_state_view.dart';

/// Screen displaying completed and archived reminders.
class ReminderHistoryScreen extends StatelessWidget {
  const ReminderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: const EmptyStateView(
        icon: Icons.history_outlined,
        title: 'No completed reminders',
        subtitle: 'Reminders you mark as done will appear here.',
      ),
    );
  }
}
