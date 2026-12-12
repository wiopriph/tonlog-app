const passwordMinLength = 8;

final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

bool isValidEmail(String value) {
  return value.length <= 254 && _emailPattern.hasMatch(value);
}
