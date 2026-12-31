import 'package:material_ui/material_ui.dart';

/// Screen for creating or editing a reminder.
class AddReminderScreen extends StatelessWidget {
  const AddReminderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New reminder')),
      body: const Center(
        child: Text('Reminder form will be implemented here'),
      ),
    );
  }
}
