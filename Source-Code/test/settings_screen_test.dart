import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/providers/theme_provider.dart';
import 'package:rainwater_calculator/screens/settings_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
      'SettingsScreen renders all 5 sections, theme switch, and privacy dialog',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final themeProvider = ThemeProvider();

    await tester.pumpWidget(
      MaterialApp(
        home: SettingsScreen(themeProvider: themeProvider),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Notification Preferences'), findsOneWidget);
    expect(find.text('Location Settings'), findsOneWidget);
    expect(find.text('Theme Selection'), findsOneWidget);
    expect(find.text('Privacy Information'), findsOneWidget);
    expect(find.text('App Information'), findsOneWidget);
    expect(find.text('1.0.0'), findsOneWidget);

    // Theme switching updates ThemeProvider
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(themeProvider.themeMode, ThemeMode.dark);

    // Privacy summary dialog opens cleanly
    await tester.tap(find.text('Data & privacy summary'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Offline-first storage'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
  });
}
