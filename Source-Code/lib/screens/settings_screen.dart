import 'package:material_ui/material_ui.dart';

/// Settings screen for theme mode, defaults, and offline data options.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: const Center(
        child: Text('Theme and reminder preferences'),
      ),
    );
  }
}
