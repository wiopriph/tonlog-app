import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:tonlog/logic/formats.dart';
import 'package:tonlog/logic/period.dart';

// web_formats.json holds what Intl of the web cabinet prints for the same values (Node 24).
// Kinds of spaces differ between the two CLDR copies and are not compared.
String plainSpaces(String text) => text.replaceAll(RegExp('[   ]'), ' ');

void main() {
  final web = jsonDecode(File('test/logic/web_formats.json').readAsStringSync()) as Map<String, dynamic>;

  setUpAll(() => initializeDateFormatting());

  String format(String locale, String kind, String isoDate) {
    return switch (kind) {
      'dmy' => formatWorkDate(locale, isoDate, hasDay: true, month: MonthStyle.short, hasYear: true),
      'dm' => formatWorkDate(locale, isoDate, hasDay: true, month: MonthStyle.short),
      'wdm' => formatWorkDate(locale, isoDate, weekday: WeekdayStyle.short, hasDay: true, month: MonthStyle.short),
      'wdmy' => formatWorkDate(locale, isoDate, weekday: WeekdayStyle.short, hasDay: true, month: MonthStyle.short, hasYear: true),
      'monthLong' => formatWorkDate(locale, isoDate, month: MonthStyle.long),
      'monthLongYear' => formatWorkDate(locale, isoDate, month: MonthStyle.long, hasYear: true),
      'weekdayShort' => formatWorkDate(locale, isoDate, weekday: WeekdayStyle.short),
      'weekdayNarrow' => formatWorkDate(locale, isoDate, weekday: WeekdayStyle.narrow),
      'day' => formatWorkDate(locale, isoDate, hasDay: true),
      _ => throw ArgumentError(kind),
    };
  }

  test('dates match the web cabinet', () {
    final mismatches = <String>[];
    (web['dates'] as Map<String, dynamic>).forEach((locale, kinds) {
      (kinds as Map<String, dynamic>).forEach((kind, samples) {
        (samples as Map<String, dynamic>).forEach((isoDate, expected) {
          final actual = plainSpaces(format(locale, kind, isoDate));
          if (actual != plainSpaces(expected as String)) {
            mismatches.add('$locale $kind $isoDate: app "$actual", web "$expected"');
          }
        });
      });
    });
    expect(mismatches, isEmpty, reason: mismatches.join('\n'));
  });

  test('money matches the web cabinet', () {
    const minorUnits = {'THB': 2, 'USD': 2, 'RUB': 2, 'JPY': 0, 'EUR': 2, 'VND': 0};
    final mismatches = <String>[];
    (web['money'] as Map<String, dynamic>).forEach((locale, byCurrency) {
      (byCurrency as Map<String, dynamic>).forEach((currencyCode, samples) {
        (samples as Map<String, dynamic>).forEach((amount, expected) {
          final actual = plainSpaces(formatMoney(locale, int.parse(amount), currencyCode: currencyCode, minorUnit: minorUnits[currencyCode]!));
          if (actual != plainSpaces(expected as String)) {
            mismatches.add('$locale $currencyCode $amount: app "$actual", web "$expected"');
          }
        });
      });
    });
    expect(mismatches, isEmpty, reason: mismatches.join('\n'));
  });

  test('numbers match the web cabinet', () {
    final mismatches = <String>[];
    (web['numbers'] as Map<String, dynamic>).forEach((locale, samples) {
      (samples as Map<String, dynamic>).forEach((number, expected) {
        final actual = plainSpaces(formatNumber(locale, num.parse(number)));
        if (actual != plainSpaces(expected as String)) {
          mismatches.add('$locale $number: app "$actual", web "$expected"');
        }
      });
    });
    expect(mismatches, isEmpty, reason: mismatches.join('\n'));
  });

  group('period', () {
    test('week and month around today', () {
      final week = Period(mode: PeriodMode.week, today: '2026-12-10');
      expect([week.from, week.to, week.isCurrent], ['2026-12-07', '2026-12-13', true]);
      final previous = week.shifted(-1);
      expect([previous.from, previous.to, previous.isCurrent], ['2026-11-30', '2026-12-06', false]);
      expect(previous.current().from, '2026-12-07');
      final month = Period(mode: PeriodMode.month, today: '2026-12-10');
      expect([month.from, month.to], ['2026-12-01', '2026-12-31']);
      expect(month.shifted(1).from, '2027-01-01');
    });

    test('switching the mode keeps the period in view', () {
      final oldWeek = Period(mode: PeriodMode.week, today: '2026-12-10', anchor: '2026-10-14');
      expect(oldWeek.withMode(PeriodMode.month).from, '2026-10-01');
      final currentWeek = Period(mode: PeriodMode.week, today: '2026-12-10');
      expect(currentWeek.withMode(PeriodMode.month).from, '2026-12-01');
    });

    test('the year shows only when it is not the current one', () {
      final week = Period(mode: PeriodMode.week, today: '2026-12-10');
      expect(week.label('en'), '7 Dec - 13 Dec');
      expect(Period(mode: PeriodMode.week, today: '2026-12-10', anchor: '2025-12-10').label('en'), '8 Dec - 14 Dec 2025');
      expect(Period(mode: PeriodMode.month, today: '2026-12-10').label('en'), 'December');
      expect(Period(mode: PeriodMode.month, today: '2026-12-10', anchor: '2025-05-01').label('th'), 'พฤษภาคม 2568');
    });
  });
}
