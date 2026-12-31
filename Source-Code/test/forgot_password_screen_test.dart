import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/models/auth_user.dart';
import 'package:rainwater_calculator/providers/auth_provider.dart';
import 'package:rainwater_calculator/screens/forgot_password_screen.dart';
import 'package:rainwater_calculator/services/auth_service.dart';

class _FailingResetAuthService implements AuthService {
  @override
  bool get isDemoMode => true;

  @override
  Future<AuthResult> continueAsGuest() =>
      throw UnimplementedError();

  @override
  Future<AuthResult> register({
    required String fullName,
    required String email,
    required String password,
  }) =>
      throw UnimplementedError();

  @override
  Future<AuthUser?> restoreSession() async => null;

  @override
  Future<String> sendPasswordReset(String email) async {
    throw Exception('Network unavailable');
  }

  @override
  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) =>
      throw UnimplementedError();

  @override
  Future<void> signOut() async {}
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('ForgotPasswordScreen validates email and shows success message',
      (tester) async {
    bool backTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: ForgotPasswordScreen(
          authProvider: AuthProvider(),
          onBackToLogin: () => backTapped = true,
        ),
      ),
    );

    // Empty submit shows error
    await tester.tap(find.text('Send reset link'));
    await tester.pumpAndSettle();
    expect(find.text('Email is required'), findsOneWidget);

    // Invalid email shows error
    await tester.enterText(find.byType(TextFormField), 'bad-email');
    await tester.tap(find.text('Send reset link'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address'), findsOneWidget);

    // Valid email transitions to clear success card
    await tester.enterText(
      find.byType(TextFormField),
      'user@remindmethere.app',
    );
    await tester.tap(find.text('Send reset link'));
    await tester.pumpAndSettle();

    expect(find.text('Check your email'), findsOneWidget);
    expect(
      find.textContaining('user@remindmethere.app'),
      findsOneWidget,
    );

    await tester.tap(find.text('Return to login'));
    await tester.pumpAndSettle();
    expect(backTapped, isTrue);
  });

  testWidgets('ForgotPasswordScreen shows clear error banner on failure',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ForgotPasswordScreen(
          authProvider: AuthProvider(authService: _FailingResetAuthService()),
          initialEmail: 'user@remindmethere.app',
          onBackToLogin: () {},
        ),
      ),
    );

    await tester.tap(find.text('Send reset link'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Could not start password reset. Please check your email and try again.',
      ),
      findsOneWidget,
    );
  });
}
