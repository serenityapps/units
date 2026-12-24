import 'package:intl/intl.dart';

/// Parses what the user typed, accepting `.` or `,` as the decimal mark.
double? parseUserNumber(String text) {
  final t = text.trim().replaceAll(',', '.');
  if (t.isEmpty || t == '-' || t == '.' || t == '-.') return null;
  return double.tryParse(t);
}

/// Formats a result for [locale]: grouping, the locale's decimal mark and
/// up to 6 decimals, without trailing zeros. Very large or tiny values use
/// scientific notation.
String formatResult(double value, String locale) {
  final abs = value.abs();
  if (abs != 0 && (abs >= 1e15 || abs < 1e-6)) {
    return NumberFormat.scientificPattern(locale).format(value);
  }
  final f = NumberFormat.decimalPattern(locale)
    ..minimumFractionDigits = 0
    ..maximumFractionDigits = 6;
  return f.format(value);
}
