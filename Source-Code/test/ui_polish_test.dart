import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:rainwater_calculator/widgets/app_feedback_widgets.dart';

void main() {
  testWidgets('AppLoadingView, AppErrorBanner, and AnimatedEntrance work cleanly',
      (tester) async {
    bool retried = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              const AppLoadingView(message: 'Syncing reminders...'),
              AppErrorBanner(
                message: 'Could not load items',
                onRetry: () => retried = true,
              ),
              const AnimatedEntrance(
                child: Text('Smooth card'),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Syncing reminders...'), findsOneWidget);
    expect(find.text('Could not load items'), findsOneWidget);
    expect(find.text('Smooth card'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(retried, isTrue);
  });
}
