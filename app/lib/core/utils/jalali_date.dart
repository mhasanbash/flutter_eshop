import 'package:shamsi_date/shamsi_date.dart';

/// Formats a UTC timestamp as a Jalali date plus local time,
/// e.g. `1403/05/09 - 14:30`.
///
/// Empty or malformed input falls back to the current date so reports never
/// show an empty cell.
String formatJalaliDateTime(String? utc) {
  final DateTime local = _parseLocal(utc);
  final Jalali jalali = Jalali.fromDateTime(local);
  final String date =
      '${jalali.year}/${_twoDigits(jalali.month)}/${_twoDigits(jalali.day)}';
  return '$date - ${_twoDigits(local.hour)}:${_twoDigits(local.minute)}';
}

/// Formats a UTC timestamp as a Jalali date only, e.g. `1403/05/09`.
String formatJalaliDate(String? utc) {
  final Jalali jalali = Jalali.fromDateTime(_parseLocal(utc));
  return '${jalali.year}/${_twoDigits(jalali.month)}/${_twoDigits(jalali.day)}';
}

DateTime _parseLocal(String? utc) {
  final String value = utc?.trim() ?? '';
  if (value.isEmpty) return DateTime.now();
  return DateTime.tryParse(value)?.toLocal() ?? DateTime.now();
}

String _twoDigits(int value) => value.toString().padLeft(2, '0');
