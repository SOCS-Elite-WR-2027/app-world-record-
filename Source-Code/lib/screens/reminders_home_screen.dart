import 'package:material_ui/material_ui.dart';

import '../widgets/empty_state_view.dart';

/// Home screen displaying active RemindMeThere reminders.
class RemindersHomeScreen extends StatelessWidget {
  const RemindersHomeScreen({super.key, this.onAddReminder});

  final VoidCallback? onAddReminder;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('RemindMeThere')),
      body: EmptyStateView(
        icon: Icons.notifications_active_outlined,
        title: 'No active reminders yet',
        subtitle: 'Create a time or place-based reminder to get started.',
        action: onAddReminder != null
            ? FilledButton.icon(
                onPressed: onAddReminder,
                icon: const Icon(Icons.add),
                label: const Text('Add reminder'),
              )
            : null,
      ),
    );
  }
}
