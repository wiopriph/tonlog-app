import 'package:timezone/timezone.dart' as tz;

// Work dates are plain 'YYYY-MM-DD' strings; all arithmetic runs in UTC so the device time zone never shifts a day.
final _isoPattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

DateTime parseIsoDate(String isoDate) {
  return DateTime.utc(int.parse(isoDate.substring(0, 4)), int.parse(isoDate.substring(5, 7)), int.parse(isoDate.substring(8, 10)));
}

String toIsoDate(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

bool isIsoDate(Object? value) {
  if (value is! String || !_isoPattern.hasMatch(value)) {
    return false;
  }
  return toIsoDate(parseIsoDate(value)) == value;
}

/// "Today" of the company, not of the phone. An unknown zone falls back to UTC.
String todayInTimeZone(String timeZone, {DateTime? now}) {
  final moment = (now ?? DateTime.now()).toUtc();
  try {
    return toIsoDate(tz.TZDateTime.from(moment, tz.getLocation(timeZone)));
  } on tz.LocationNotFoundException {
    return toIsoDate(moment);
  }
}

String addDays(String isoDate, int days) {
  final date = parseIsoDate(isoDate);
  return toIsoDate(DateTime.utc(date.year, date.month, date.day + days));
}

// Weeks run Monday to Sunday.
String weekStart(String isoDate) {
  return addDays(isoDate, -(parseIsoDate(isoDate).weekday - 1));
}

List<String> weekDates(String mondayIsoDate) {
  return [for (var offset = 0; offset < 7; offset++) addDays(mondayIsoDate, offset)];
}

String monthStart(String isoDate) {
  return '${isoDate.substring(0, 7)}-01';
}

String addMonths(String monthStartIsoDate, int months) {
  final date = parseIsoDate(monthStartIsoDate);
  return toIsoDate(DateTime.utc(date.year, date.month + months, date.day));
}

String monthEnd(String monthStartIsoDate) {
  return addDays(addMonths(monthStartIsoDate, 1), -1);
}

// Both ends inclusive.
int daysBetween(String fromIsoDate, String toIsoDate) {
  return parseIsoDate(toIsoDate).difference(parseIsoDate(fromIsoDate)).inDays + 1;
}
