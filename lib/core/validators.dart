/// Reusable form validators (used by auth and owner forms).
class Validators {
  Validators._();

  static String? required(String? value, [String field = 'This field']) {
    if (value == null || value.trim().isEmpty) return '$field is required';
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim());
    return ok ? null : 'Enter a valid email';
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return 'Phone is required';
    final ok = RegExp(r'^\+?[0-9]{8,15}$').hasMatch(value.trim());
    return ok ? null : 'Enter a valid phone number';
  }

  static String? positiveNumber(String? value, [String field = 'Value']) {
    final n = double.tryParse(value?.trim() ?? '');
    if (n == null) return '$field must be a number';
    if (n <= 0) return '$field must be greater than 0';
    return null;
  }

  static String? nonNegativeInt(String? value, [String field = 'Value']) {
    final n = int.tryParse(value?.trim() ?? '');
    if (n == null) return '$field must be a whole number';
    if (n < 0) return '$field cannot be negative';
    return null;
  }
}
