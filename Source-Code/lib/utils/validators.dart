/// Reusable form validation helpers for RemindMeThere.
abstract final class Validators {
  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  static String? requiredField(String? value, {String label = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    return null;
  }

  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Email is required';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? fullName(String? value, {int minLength = 2}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Full name is required';
    }
    if (trimmed.length < minLength) {
      return 'Full name must be at least $minLength characters';
    }
    return null;
  }

  static String? password(String? value, {int minLength = 6}) {
    final raw = value ?? '';
    if (raw.isEmpty) {
      return 'Password is required';
    }
    if (raw.length < minLength) {
      return 'Password must be at least $minLength characters';
    }
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    final raw = value ?? '';
    if (raw.isEmpty) {
      return 'Please confirm your password';
    }
    if (raw != password) {
      return 'Passwords do not match';
    }
    return null;
  }

  static String? radiusMeters(
    String? value, {
    int min = 50,
    int max = 5000,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Radius is required';
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null) {
      return 'Enter a whole number in meters';
    }
    if (parsed < min || parsed > max) {
      return 'Radius must be between ${min}m and ${max}m';
    }
    return null;
  }

  static String? maxLength(
    String? value,
    int max, {
    String label = 'This field',
  }) {
    if (value != null && value.trim().length > max) {
      return '$label must be $max characters or fewer';
    }
    return null;
  }
}
