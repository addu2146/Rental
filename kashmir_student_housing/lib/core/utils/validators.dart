class Validators {
  const Validators._();

  static String? requiredField(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    return null;
  }

  static String? indianPhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }

    final normalized = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (normalized.length != 10) {
      return 'Enter a valid 10-digit number';
    }
    return null;
  }

  static String? currency(String? value, {int min = 1000, int max = 100000}) {
    if (value == null || value.trim().isEmpty) {
      return 'Amount is required';
    }

    final parsed = int.tryParse(value);
    if (parsed == null) {
      return 'Enter a valid number';
    }
    if (parsed < min || parsed > max) {
      return 'Amount must be between $min and $max';
    }
    return null;
  }
}
