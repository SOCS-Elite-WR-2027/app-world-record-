import 'package:material_ui/material_ui.dart';

import '../widgets/empty_state_view.dart';

/// Screen for managing saved places used by reminders.
class PlacesScreen extends StatelessWidget {
  const PlacesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Saved places')),
      body: const EmptyStateView(
        icon: Icons.place_outlined,
        title: 'No saved places',
        subtitle: 'Save frequent places like Home, Work, or Grocery Store.',
      ),
    );
  }
}
