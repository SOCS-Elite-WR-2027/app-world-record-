/// Reusable form validation helpers for RemindMeThere.
abstract final class Validators {
  static String? requiredField(String? value, {String label = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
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
