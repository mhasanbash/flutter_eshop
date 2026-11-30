String toEnglishDigits(String input) {
  const persian = '۰۱۲۳۴۵۶۷۸۹';
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  var result = input;
  for (var i = 0; i < 10; i++) {
    result = result.replaceAll(persian[i], '$i');
    result = result.replaceAll(arabic[i], '$i');
  }
  return result;
}

/// Parses a number typed on a Persian keyboard. Accepts Persian/Arabic digits,
/// thousands separators and decimal points.
double? parseNumber(String? input) {
  if (input == null) return null;
  final cleaned = toEnglishDigits(input)
      .replaceAll(',', '')
      .replaceAll('٬', '')
      .replaceAll('٫', '.')
      .replaceAll(' ', '')
      .trim();
  if (cleaned.isEmpty) return null;
  return double.tryParse(cleaned);
}

int? parseInteger(String? input) {
  final value = parseNumber(input);
  if (value == null || value.isNaN) return null;
  return value.toInt();
}

/// 1234567 -> "1,234,567"
String formatMoney(num value) {
  final rounded = value.round();
  final negative = rounded < 0;
  final digits = rounded.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return negative ? '-$buffer' : buffer.toString();
}
