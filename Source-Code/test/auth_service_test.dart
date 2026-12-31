import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/services/auth_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('DemoAuthService registers and signs in without storing passwords',
      () async {
    const service = DemoAuthService();
    const rawPassword = 'SuperSecretPassword!99';

    expect(service.isDemoMode, isTrue);

    final regResult = await service.register(
      fullName: 'Alex Morgan',
      email: 'Alex@RemindMeThere.app',
      password: rawPassword,
    );
    expect(regResult.isSuccess, isTrue);
    expect(regResult.user?.fullName, 'Alex Morgan');
    expect(regResult.user?.email, 'alex@remindmethere.app');
    expect(regResult.user?.isDemoMode, isTrue);

    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(DemoAuthService.sessionStorageKey) ?? '';
    expect(stored, isNotEmpty);
    expect(stored.contains(rawPassword), isFalse);
    expect(stored.contains('password'), isFalse);

    final restored = await service.restoreSession();
    expect(restored?.email, 'alex@remindmethere.app');

    await service.signOut();
    expect(await service.restoreSession(), isNull);
  });

  test('DemoAuthService supports guest mode and password reset notice',
      () async {
    const service = DemoAuthService();
    final guest = await service.continueAsGuest();
    expect(guest.isSuccess, isTrue);
    expect(guest.user?.isGuest, isTrue);

    final resetMsg = await service.sendPasswordReset('test@example.com');
    expect(resetMsg, contains('Demo mode'));
    expect(resetMsg, contains('test@example.com'));
  });
}
