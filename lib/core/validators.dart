/// Form validators: return an error text, or null when the value is OK.
class Validators {
  static String? required(String? v, [String field = 'This field']) =>
      (v ?? '').trim().isEmpty ? '$field is required' : null;

  static String? email(String? v) =>
      required(v, 'Email') ??
      (RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v!.trim())
          ? null
          : 'Enter a valid email');

  static String? password(String? v) =>
      (v ?? '').length < 6 ? 'Password must be at least 6 characters' : null;

  static String? phone(String? v) =>
      required(v, 'Phone') ??
      (RegExp(r'^\+?[0-9]{8,15}$').hasMatch(v!.trim())
          ? null
          : 'Enter a valid phone number');

  static String? positiveNumber(String? v, [String field = 'Value']) {
    final n = double.tryParse(v?.trim() ?? '');
    return n == null || n <= 0 ? '$field must be a number above 0' : null;
  }

  static String? nonNegativeInt(String? v, [String field = 'Value']) {
    final n = int.tryParse(v?.trim() ?? '');
    return n == null || n < 0
        ? '$field must be a whole number, 0 or more'
        : null;
  }
}
