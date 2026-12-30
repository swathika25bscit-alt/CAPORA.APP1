class Validators {
  static String? required(String? value, [String label = 'Field']) =>
      (value == null || value.trim().isEmpty) ? '$label is required' : null;

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    final trimmed = value.trim();
    if (!trimmed.contains('@') || !trimmed.contains('.')) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return 'Contact number is required';
    if (value.trim().length < 7) return 'Enter a valid contact number';
    return null;
  }

  static String? capacity(String? value) {
    final n = int.tryParse(value ?? '');
    if (n == null || n <= 0) return 'Enter a positive capacity';
    return null;
  }
}
