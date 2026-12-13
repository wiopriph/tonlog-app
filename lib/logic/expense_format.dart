import '../l10n/l10n.dart';
import 'expenses.dart';
import 'formats.dart';

String formatLiters(AppLocalizations texts, double liters) => texts.unitsLiters(formatNumber(texts.localeName, liters));

/// '10 Nov - 12 Nov 2026 · 3 days'; an open repair shows only its start.
String formatRepairPeriod(AppLocalizations texts, Repair repair, String today) {
  final locale = texts.localeName;
  final dayCount = repairDays(repair, today);
  final days = unitsDaysText(texts, dayCount, '$dayCount');
  final completedOn = repair.completedOn;
  if (completedOn == null) {
    final start = formatWorkDate(locale, repair.startedOn, hasDay: true, month: MonthStyle.short, hasYear: true);
    return '${texts.repairsSince(start)} · $days';
  }
  final firstDay = formatWorkDate(locale, repair.startedOn, hasDay: true, month: MonthStyle.short);
  final lastDay = formatWorkDate(locale, completedOn, hasDay: true, month: MonthStyle.short, hasYear: true);
  return '${repair.startedOn == completedOn ? lastDay : '$firstDay - $lastDay'} · $days';
}
