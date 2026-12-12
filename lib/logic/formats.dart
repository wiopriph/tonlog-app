import 'package:intl/intl.dart';

import 'dates.dart';

enum WeekdayStyle { short, long, narrow }

enum MonthStyle { short, long }

const _intlLocales = {'en': 'en_GB', 'th': 'th', 'ru': 'ru'};
const _buddhistEraOffset = 543;

String intlLocale(String locale) => _intlLocales[locale] ?? 'en_GB';

/// A work date in words. Parts that are not asked for are left out, like Intl.DateTimeFormat options in the web cabinet.
String formatWorkDate(
  String locale,
  String isoDate, {
  WeekdayStyle? weekday,
  bool hasDay = false,
  MonthStyle? month,
  bool hasYear = false,
}) {
  final date = parseIsoDate(isoDate);
  final text = DateFormat(_skeleton(weekday, hasDay, month, hasYear), intlLocale(locale)).format(date);
  if (locale != 'th' || !hasYear) {
    return text;
  }
  // Thai interface shows the Buddhist-era year; stored dates stay Gregorian.
  return text.replaceFirst('${date.year}', '${date.year + _buddhistEraOffset}').replaceFirst('ค.ศ. ', '');
}

String _skeleton(WeekdayStyle? weekday, bool hasDay, MonthStyle? month, bool hasYear) {
  if (weekday != null && !hasDay && month == null && !hasYear) {
    return switch (weekday) { WeekdayStyle.short => 'E', WeekdayStyle.long => 'EEEE', WeekdayStyle.narrow => 'EEEEE' };
  }
  if (month != null && !hasDay && weekday == null && !hasYear) {
    return month == MonthStyle.long ? 'LLLL' : 'LLL';
  }
  final monthPart = switch (month) { MonthStyle.long => 'MMMM', MonthStyle.short => 'MMM', null => '' };
  final weekdayPart = switch (weekday) { null => '', WeekdayStyle.long => 'EEEE', _ => 'E' };
  return '${hasYear ? 'y' : ''}$monthPart$weekdayPart${hasDay ? 'd' : ''}';
}

/// 370000 -> '฿3,700'; decimals appear only when the amount has them.
String formatMoney(String locale, int amountMinor, {required String currencyCode, required int minorUnit}) {
  var divisor = 1;
  for (var step = 0; step < minorUnit; step++) {
    divisor *= 10;
  }
  final format = NumberFormat.simpleCurrency(
    locale: intlLocale(locale),
    name: currencyCode,
    decimalDigits: amountMinor % divisor == 0 ? 0 : minorUnit,
  );
  return format.format(amountMinor / divisor);
}

String formatNumber(String locale, num value, {int maximumFractionDigits = 3}) {
  final format = NumberFormat.decimalPattern(intlLocale(locale))..maximumFractionDigits = maximumFractionDigits;
  return format.format(value);
}
