import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../logic/dates.dart';
import '../logic/formats.dart';
import '../logic/period.dart';
import '../theme/paper.dart';
import 'basics.dart';
import 'forms.dart';

/// A date in words with arrows for a day back and forward; the date itself opens the calendar.
/// An optional date shows the placeholder while empty and can be cleared.
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.date,
    required this.today,
    required this.onChanged,
    this.min,
    this.max,
    this.placeholder,
    this.isClearable = false,
  });

  final String date;
  final String today;
  final ValueChanged<String> onChanged;
  final String? min;
  final String? max;
  final String? placeholder;
  final bool isClearable;

  String _label(BuildContext context) {
    final texts = context.texts;
    final locale = context.localeCode;
    if (!isIsoDate(date)) {
      return placeholder ?? texts.appDateFieldChoose;
    }
    final hasYear = date.substring(0, 4) != today.substring(0, 4);
    // "Today" already names the day, so the weekday is dropped to fit a phone row.
    final shortText = formatWorkDate(locale, date, hasDay: true, month: MonthStyle.short, hasYear: hasYear);
    if (date == today) {
      return '${texts.appDateFieldToday}, $shortText';
    }
    if (date == addDays(today, -1)) {
      return '${texts.appDateFieldYesterday}, $shortText';
    }
    return formatWorkDate(locale, date, weekday: WeekdayStyle.short, hasDay: true, month: MonthStyle.short, hasYear: hasYear);
  }

  Future<void> _openCalendar(BuildContext context) async {
    final initial = isIsoDate(date) ? date : today;
    final first = min ?? '2000-01-01';
    final last = max ?? addDays(today, 3650);
    final clamped = initial.compareTo(first) < 0 ? first : (initial.compareTo(last) > 0 ? last : initial);
    final picked = await showDatePicker(
      context: context,
      initialDate: _localDate(clamped),
      firstDate: _localDate(first),
      lastDate: _localDate(last),
    );
    if (picked != null) {
      onChanged(toIsoDate(DateTime.utc(picked.year, picked.month, picked.day)));
    }
  }

  // The calendar works with local dates; only the day numbers are taken from it.
  DateTime _localDate(String isoDate) {
    final date = parseIsoDate(isoDate);
    return DateTime(date.year, date.month, date.day);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    final isValid = isIsoDate(date);
    final canGoBack = isValid && (min == null || date.compareTo(min!) > 0);
    final canGoForward = isValid && (max == null || date.compareTo(max!) < 0);

    Widget arrow({required IconData icon, required String label, required bool isEnabled, required int step}) {
      return Tap(
        onTap: isEnabled ? () => onChanged(addDays(date, step)) : null,
        label: label,
        radius: PaperSize.fieldRadius,
        minSize: 40,
        child: Center(
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(border: Border.all(color: colors.line), borderRadius: BorderRadius.circular(PaperSize.fieldRadius)),
            child: Icon(icon, size: 20, color: isEnabled ? colors.ink : colors.faint),
          ),
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: Tap(
            onTap: () => _openCalendar(context),
            minSize: 40,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(_label(context), maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.value.copyWith(color: isValid ? colors.ink : colors.faint)),
            ),
          ),
        ),
        if (isClearable && isValid)
          Tap(onTap: () => onChanged(''), label: texts.appDateFieldClear, minSize: 40, child: Icon(LucideIcons.x, size: 20, color: colors.muted)),
        arrow(icon: LucideIcons.chevronLeft, label: texts.appDateFieldPreviousDay, isEnabled: canGoBack, step: -1),
        arrow(icon: LucideIcons.chevronRight, label: texts.appDateFieldNextDay, isEnabled: canGoForward, step: 1),
      ],
    );
  }
}

/// The shown week with arrows and a way back to the current one; a later week than the current is not offered.
class WeekNav extends StatelessWidget {
  const WeekNav({super.key, required this.period, required this.onChanged});

  final Period period;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final colors = context.colors;
    return SizedBox(
      height: PaperSize.minTap,
      child: Row(
        children: [
          const SizedBox(width: 4),
          Expanded(child: Text(period.label(context.localeCode), maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.listTitleStrong)),
          if (!period.isCurrent) LinkText(label: texts.periodThisWeek, onTap: () => onChanged(period.current().from)),
          Tap(onTap: () => onChanged(period.shifted(-1).from), label: texts.periodPrevious, minSize: 36, child: const Icon(LucideIcons.chevronLeft, size: 20)),
          Tap(
            onTap: period.isCurrent ? null : () => onChanged(period.shifted(1).from),
            label: texts.periodNext,
            minSize: 36,
            child: Icon(LucideIcons.chevronRight, size: 20, color: period.isCurrent ? colors.faint : colors.ink),
          ),
        ],
      ),
    );
  }
}

/// Week or month switch with arrows in one row, and a way back to the current period under it.
class PeriodNav extends StatelessWidget {
  const PeriodNav({super.key, required this.period, required this.onChanged});

  final Period period;
  final ValueChanged<Period> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    final label = period.label(context.localeCode);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: PaperSize.minTap,
          child: Row(
            children: [
              Segmented<PeriodMode>(
                items: {PeriodMode.week: texts.periodWeek, PeriodMode.month: texts.periodMonth},
                value: period.mode,
                onChanged: (mode) => onChanged(period.withMode(mode)),
                isCompact: true,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label.isEmpty ? label : label[0].toUpperCase() + label.substring(1),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: context.text.listTitleStrong,
                ),
              ),
              Tap(onTap: () => onChanged(period.shifted(-1)), label: texts.periodPrevious, minSize: 36, child: const Icon(LucideIcons.chevronLeft, size: 20)),
              Tap(
                onTap: period.isCurrent ? null : () => onChanged(period.shifted(1)),
                label: texts.periodNext,
                minSize: 36,
                child: Icon(LucideIcons.chevronRight, size: 20, color: period.isCurrent ? colors.faint : colors.ink),
              ),
            ],
          ),
        ),
        if (!period.isCurrent)
          Align(
            alignment: Alignment.centerRight,
            child: LinkText(
              label: period.mode == PeriodMode.month ? texts.periodThisMonth : texts.periodThisWeek,
              onTap: () => onChanged(period.current()),
            ),
          ),
      ],
    );
  }
}

enum DayDot { none, filled, review }

/// Seven buttons with the weekday, the day number and a dot: ink when the day has records, yellow when one needs review.
class DayStrip extends StatelessWidget {
  const DayStrip({super.key, required this.monday, required this.selected, required this.today, required this.onChanged, this.dots = const {}});

  final String monday;
  final String selected;
  final String today;
  final ValueChanged<String> onChanged;
  final Map<String, DayDot> dots;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final locale = context.localeCode;
    return Row(
      children: [
        for (final day in weekDates(monday))
          Expanded(
            child: Builder(builder: (context) {
              final isSelected = day == selected;
              final isFuture = day.compareTo(today) > 0;
              final foreground = isSelected ? colors.card : (isFuture ? colors.faint : colors.ink);
              final dot = dots[day] ?? DayDot.none;
              return Tap(
                onTap: isFuture ? null : () => onChanged(day),
                radius: PaperSize.fieldRadius,
                child: Container(
                  height: 56,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(color: isSelected ? colors.ink : null, borderRadius: BorderRadius.circular(PaperSize.fieldRadius)),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        formatWorkDate(locale, day, weekday: locale == 'th' ? WeekdayStyle.narrow : WeekdayStyle.short),
                        style: context.text.tab.copyWith(color: isSelected ? colors.card : (isFuture ? colors.faint : colors.muted)),
                      ),
                      Text('${parseIsoDate(day).day}', style: context.text.numeric(context.text.value).copyWith(color: foreground, fontWeight: FontWeight.w500)),
                      Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: switch (dot) {
                            DayDot.none => Colors.transparent,
                            DayDot.review => colors.review,
                            DayDot.filled => isSelected ? colors.card : colors.ink,
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
      ],
    );
  }
}
