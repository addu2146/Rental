extension NullableStringX on String? {
  bool get isBlank => this == null || this!.trim().isEmpty;
}

extension PhoneFormattingX on String {
  String asIndianPhone() {
    final digits = replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('91') && digits.length == 12) {
      return '+$digits';
    }
    return digits.length == 10 ? '+91$digits' : this;
  }
}
