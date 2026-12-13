import 'dates.dart';
import 'formats.dart';

enum PeriodMode { week, month }

/// Week (Monday to Sunday) or month of a section, as usePeriod in the web cabinet.
class Period {
  Period({required this.mode, required this.today, String? anchor})
      : from = mode == PeriodMode.month ? monthStart(anchor ?? today) : weekStart(anchor ?? today);

  final PeriodMode mode;
  final String today;
  final String from;

  String get to => mode == PeriodMode.month ? monthEnd(from) : addDays(from, 6);

  bool get isCurrent => today.compareTo(from) >= 0 && today.compareTo(to) <= 0;

  Period shifted(int steps) {
    final anchor = mode == PeriodMode.month ? addMonths(from, steps) : addDays(from, steps * 7);
    return Period(mode: mode, today: today, anchor: anchor);
  }

  Period current() => Period(mode: mode, today: today);

  /// The same kind of period around another day.
  Period shiftedTo(String isoDate) => Period(mode: mode, today: today, anchor: isoDate);

  // Switching keeps the period in view: the month of the shown week, or the first week of the shown month.
  Period withMode(PeriodMode nextMode) => Period(mode: nextMode, today: today, anchor: isCurrent ? null : from);

  // The year is shown only when it is not the current one: the period row must fit a phone in all three languages.
  String label(String locale) {
    final hasYear = from.substring(0, 4) != today.substring(0, 4);
    if (mode == PeriodMode.month) {
      return formatWorkDate(locale, from, month: MonthStyle.long, hasYear: hasYear);
    }
    final firstDay = formatWorkDate(locale, from, hasDay: true, month: MonthStyle.short);
    final lastDay = formatWorkDate(locale, to, hasDay: true, month: MonthStyle.short, hasYear: hasYear);
    return '$firstDay - $lastDay';
  }
}
