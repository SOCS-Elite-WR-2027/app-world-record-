import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/auth_user.dart';

/// Result returned by [AuthService] operations.
class AuthResult {
  const AuthResult._({this.user, this.errorMessage});

  const AuthResult.success(AuthUser user) : this._(user: user);
  const AuthResult.failure(String message) : this._(errorMessage: message);

  final AuthUser? user;
  final String? errorMessage;

  bool get isSuccess => user != null && errorMessage == null;
}

/// Authentication contract for RemindMeThere.
///
/// Swap [DemoAuthService] with a Firebase implementation once `firebase_core`,
/// `firebase_auth`, `google-services.json`, and `firebase_options.dart` are
/// configured in this project.
abstract class AuthService {
  bool get isDemoMode;

  Future<AuthUser?> restoreSession();

  Future<AuthResult> signIn({
    required String email,
    required String password,
  });

  Future<AuthResult> register({
    required String fullName,
    required String email,
    required String password,
  });

  Future<AuthResult> continueAsGuest();

  Future<String> sendPasswordReset(String email);

  Future<void> signOut();
}

/// Offline demo authentication service used when Firebase is not configured.
///
/// Security note: passwords are **never** stored, cached, or logged. Only
/// non-sensitive session metadata (`id`, `fullName`, `email`, `isGuest`) is
/// persisted locally in [SharedPreferences].
class DemoAuthService implements AuthService {
  const DemoAuthService();

  static const String sessionStorageKey = 'remindmethere_demo_session_v1';

  @override
  bool get isDemoMode => true;

  @override
  Future<AuthUser?> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(sessionStorageKey);
    if (raw == null || raw.isEmpty) return null;

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return AuthUser.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty || password.length < 6) {
      return const AuthResult.failure(
        'Enter a valid email and a password of at least 6 characters.',
      );
    }

    // Password is validated in memory only and intentionally discarded.
    final fallbackName = _nameFromEmail(normalizedEmail);
    final user = AuthUser(
      id: 'demo_${normalizedEmail.hashCode.abs()}',
      fullName: fallbackName,
      email: normalizedEmail,
      isGuest: false,
      isDemoMode: true,
    );
    await _saveSession(user);
    return AuthResult.success(user);
  }

  @override
  Future<AuthResult> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final trimmedName = fullName.trim();
    final normalizedEmail = email.trim().toLowerCase();
    if (trimmedName.length < 2 ||
        normalizedEmail.isEmpty ||
        password.length < 6) {
      return const AuthResult.failure(
        'Please complete all fields with valid values.',
      );
    }

    // Password is never persisted to disk.
    final user = AuthUser(
      id: 'demo_${normalizedEmail.hashCode.abs()}',
      fullName: trimmedName,
      email: normalizedEmail,
      isGuest: false,
      isDemoMode: true,
    );
    await _saveSession(user);
    return AuthResult.success(user);
  }

  @override
  Future<AuthResult> continueAsGuest() async {
    const guest = AuthUser(
      id: 'demo_guest',
      fullName: 'Guest User',
      email: 'guest@local.demo',
      isGuest: true,
      isDemoMode: true,
    );
    await _saveSession(guest);
    return const AuthResult.success(guest);
  }

  @override
  Future<String> sendPasswordReset(String email) async {
    final normalizedEmail = email.trim().toLowerCase();
    return 'Demo mode: no email sent. Reset instructions would go to $normalizedEmail.';
  }

  @override
  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(sessionStorageKey);
  }

  Future<void> _saveSession(AuthUser user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(sessionStorageKey, jsonEncode(user.toJson()));
  }

  String _nameFromEmail(String email) {
    final localPart = email.split('@').first;
    final cleaned = localPart.replaceAll(RegExp(r'[._-]+'), ' ').trim();
    if (cleaned.isEmpty) return 'RemindMeThere User';
    return cleaned
        .split(' ')
        .where((part) => part.isNotEmpty)
        .map((part) => part[0].toUpperCase() + part.substring(1))
        .join(' ');
  }
}
