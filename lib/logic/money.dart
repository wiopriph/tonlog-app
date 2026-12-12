// Money is kept in minor units of the company currency; text never goes through floating point.
const _maxAmountMinor = 999999999999;

final _thousandsPattern = RegExp(r'^\d{1,3}(,\d{3})+(\.\d+)?$');
final _decimalPattern = RegExp(r'^(\d+)(?:\.(\d*))?$');
final _whitespace = RegExp(r'\s');
final _trailingZeros = RegExp(r'0+$');

/// '3,700', '3700.5', '3 700,50' -> minor units. Null when the text is not a positive amount.
int? parseAmountInput(String text, int minorUnit) {
  final parts = _splitDecimal(text);
  if (parts == null || parts.fraction.length > minorUnit) {
    return null;
  }
  final amountMinor = _toMinor(parts, minorUnit);
  return amountMinor != null && amountMinor > 0 && amountMinor <= _maxAmountMinor ? amountMinor : null;
}

String amountInputText(int? amountMinor, int minorUnit) {
  if (amountMinor == null || amountMinor == 0) {
    return '';
  }
  final digits = amountMinor.toString().padLeft(minorUnit + 1, '0');
  final whole = digits.substring(0, digits.length - minorUnit);
  final fraction = minorUnit > 0 ? digits.substring(digits.length - minorUnit).replaceFirst(_trailingZeros, '') : '';
  return fraction.isEmpty ? whole : '$whole.$fraction';
}

/// Opening amounts may be zero or negative: '0', '-1,500', '1500.50'. Null when the text is not an amount.
int? parseSignedAmountInput(String text, int minorUnit) {
  final trimmed = text.trim();
  final isNegative = trimmed.startsWith('-');
  final parts = _splitDecimal(isNegative ? trimmed.substring(1) : trimmed);
  if (parts == null || parts.fraction.length > minorUnit) {
    return null;
  }
  final amountMinor = _toMinor(parts, minorUnit);
  if (amountMinor == null || amountMinor > _maxAmountMinor) {
    return null;
  }
  return isNegative && amountMinor > 0 ? -amountMinor : amountMinor;
}

// Null stays empty, zero is shown: an empty opening amount means "unknown", not zero.
String signedAmountInputText(int? amountMinor, int minorUnit) {
  if (amountMinor == null) {
    return '';
  }
  if (amountMinor == 0) {
    return '0';
  }
  return (amountMinor < 0 ? '-' : '') + amountInputText(amountMinor.abs(), minorUnit);
}

/// Liters with up to three decimals. Null when the text is not a positive number.
double? parseLitersInput(String text) {
  final parts = _splitDecimal(text);
  if (parts == null || parts.fraction.length > 3 || parts.whole.length > 9) {
    return null;
  }
  final liters = double.parse('${parts.whole}.${parts.fraction.isEmpty ? '0' : parts.fraction}');
  return liters > 0 ? liters : null;
}

int? _toMinor(({String whole, String fraction}) parts, int minorUnit) {
  final digits = parts.whole + parts.fraction.padRight(minorUnit, '0');
  // Longer than any allowed amount: stop before the integer overflows.
  return digits.length > 18 ? null : int.parse(digits);
}

// A comma is a thousands separator in '3,700' and '1,250,000.50', and a decimal mark in '37,5'.
({String whole, String fraction})? _splitDecimal(String text) {
  var cleaned = text.replaceAll(_whitespace, '');
  if (_thousandsPattern.hasMatch(cleaned)) {
    cleaned = cleaned.replaceAll(',', '');
  }
  cleaned = cleaned.replaceFirst(',', '.');
  final match = _decimalPattern.firstMatch(cleaned);
  if (match == null) {
    return null;
  }
  return (whole: match.group(1)!, fraction: match.group(2) ?? '');
}
