import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:tonlog/logic/company_form.dart';
import 'package:tonlog/logic/currencies.dart';
import 'package:tonlog/logic/dates.dart';
import 'package:tonlog/logic/money.dart';
import 'package:tonlog/logic/plural.dart';
import 'package:tonlog/logic/validation.dart';
import 'package:tonlog/logic/work_time.dart';

// Expected values come from docs/mobile/04-logic.md of the web repository, checked there against the web functions.
void main() {
  group('parseTimeInput', () {
    test('reads what people type', () {
      for (final text in ['8.40', '8:40', '0840', '840', ' 8 40 ', '8,40']) {
        expect(parseTimeInput(text), '08:40', reason: text);
      }
      expect(parseTimeInput('13'), '13:00');
      expect(parseTimeInput('0'), '00:00');
    });

    test('24:00 only as an end', () {
      expect(parseTimeInput('24:00', isEnd: true), '24:00');
      expect(parseTimeInput('24:00'), isNull);
      expect(parseTimeInput('24:01', isEnd: true), isNull);
    });

    test('rejects what is not a time', () {
      for (final text in ['25', '8:60', '12345', 'abc', '']) {
        expect(parseTimeInput(text), isNull, reason: text);
      }
    });
  });

  group('intervals', () {
    test('minutes skip an interval without an end', () {
      const intervals = [
        WorkInterval(start: '08:00', end: '12:00'),
        WorkInterval(start: '13:00', end: '14:30'),
        WorkInterval(start: '15:00'),
      ];
      expect(intervalsMinutes(intervals), 330);
    });

    test('overlap', () {
      const morning = [WorkInterval(start: '08:00', end: '12:00')];
      expect(hasOverlap(morning, const [WorkInterval(start: '11:59', end: '13:00')]), isTrue);
      expect(hasOverlap(morning, const [WorkInterval(start: '12:00', end: '13:00')]), isFalse);
      expect(hasOverlap(morning, const [WorkInterval(start: '09:00')]), isFalse);
    });

    test('readIntervals keeps only well-formed items', () {
      final intervals = readIntervals([
        {'start': '08:00', 'end': '12:00'},
        {'start': '13:00', 'end': null},
        {'end': '15:00'},
        'text',
        null,
      ]);
      expect(intervals.map((interval) => '${interval.start}-${interval.end}'), ['08:00-12:00', '13:00-null']);
      expect(readIntervals('text'), isEmpty);
    });

    test('formatClock', () {
      expect(formatClock(170), '2:50');
      expect(formatClock(60), '1:00');
      expect(formatClock(5), '0:05');
    });
  });

  group('parseAmountInput', () {
    test('examples', () {
      expect(parseAmountInput('3,700', 2), 370000);
      expect(parseAmountInput('3700.5', 2), 370050);
      expect(parseAmountInput('3 700,50', 2), 370050);
      expect(parseAmountInput('37,5', 2), 3750);
      expect(parseAmountInput('1,250,000.50', 2), 125000050);
      expect(parseAmountInput('1500', 0), 1500);
    });

    test('rejects what is not an amount', () {
      expect(parseAmountInput('1500.5', 0), isNull);
      expect(parseAmountInput('1.234', 2), isNull);
      for (final text in ['0', 'abc', '', '-5', '9999999999999', '99999999999999999999999']) {
        expect(parseAmountInput(text, 2), isNull, reason: text);
      }
    });

    test('amountInputText', () {
      expect(amountInputText(370050, 2), '3700.5');
      expect(amountInputText(370000, 2), '3700');
      expect(amountInputText(5, 2), '0.05');
      expect(amountInputText(1500, 0), '1500');
      expect(amountInputText(null, 2), '');
      expect(amountInputText(0, 2), '');
    });

    test('signed amounts', () {
      expect(parseSignedAmountInput('-1,500', 2), -150000);
      expect(parseSignedAmountInput('0', 2), 0);
      expect(parseSignedAmountInput('-0', 2), 0);
      expect(parseSignedAmountInput('1500.50', 2), 150050);
      expect(parseSignedAmountInput('abc', 2), isNull);
      expect(signedAmountInputText(null, 2), '');
      expect(signedAmountInputText(0, 2), '0');
      expect(signedAmountInputText(-150050, 2), '-1500.5');
    });

    test('liters', () {
      expect(parseLitersInput('37,5'), 37.5);
      expect(parseLitersInput('0'), isNull);
      expect(parseLitersInput('1.2345'), isNull);
    });
  });

  group('dates', () {
    test('examples', () {
      expect(weekStart('2026-12-10'), '2026-12-07');
      expect(weekStart('2026-12-13'), '2026-12-07');
      expect(weekStart('2026-12-07'), '2026-12-07');
      expect(addDays('2026-12-31', 1), '2027-01-01');
      expect(monthEnd('2026-02-01'), '2026-02-28');
      expect(monthEnd('2028-02-01'), '2028-02-29');
      expect(daysBetween('2026-12-07', '2026-12-13'), 7);
      expect(monthStart('2026-12-10'), '2026-12-01');
      expect(addMonths('2026-12-01', 1), '2027-01-01');
      expect(addMonths('2026-01-01', -1), '2025-12-01');
      expect(weekDates('2026-12-07').last, '2026-12-13');
    });

    test('isIsoDate', () {
      expect(isIsoDate('2026-02-30'), isFalse);
      expect(isIsoDate('2026-02-28'), isTrue);
      expect(isIsoDate('2026-2-28'), isFalse);
      expect(isIsoDate(null), isFalse);
      expect(isIsoDate(20261210), isFalse);
    });

    test('today follows the company time zone, not the device', () {
      tz_data.initializeTimeZones();
      final lateEveningUtc = DateTime.utc(2026, 12, 10, 18, 30);
      expect(todayInTimeZone('Asia/Bangkok', now: lateEveningUtc), '2026-12-11');
      expect(todayInTimeZone('America/New_York', now: lateEveningUtc), '2026-12-10');
      expect(todayInTimeZone('UTC', now: lateEveningUtc), '2026-12-10');
      expect(todayInTimeZone('Not/AZone', now: lateEveningUtc), '2026-12-10');
    });
  });

  group('pluralIndex', () {
    test('Russian has three forms and a fraction takes the second', () {
      final expected = {1: 0, 3: 1, 5: 2, 11: 2, 12: 2, 21: 0, 22: 1, 25: 2, 111: 2, 0: 2, 1.5: 1, 101: 0};
      expected.forEach((count, index) => expect(pluralIndex('ru', count), index, reason: '$count'));
    });

    test('English has two forms, Thai one', () {
      expect(pluralIndex('en', 1), 0);
      expect(pluralIndex('en', 2), 1);
      expect(pluralIndex('en', 0), 1);
      expect(pluralIndex('en', 1.5), 1);
      expect(pluralIndex('th', 4), 0);
    });
  });

  group('forms', () {
    test('email and password', () {
      expect(isValidEmail('partner@example.com'), isTrue);
      expect(isValidEmail('partner@example'), isFalse);
      expect(isValidEmail('part ner@example.com'), isFalse);
      expect(isValidEmail('${'a' * 250}@b.co'), isFalse);
      expect(passwordMinLength, 8);
    });

    test('company form', () {
      expect(validateCompanyForm(name: ' Superman ', currencyCode: 'THB', timeZone: 'Asia/Bangkok'), isEmpty);
      expect(validateCompanyForm(name: ' ', currencyCode: 'XXX', timeZone: ''), {
        'name': FieldProblem.required,
        'currencyCode': FieldProblem.required,
        'timeZone': FieldProblem.required,
      });
      expect(validateCompanyForm(name: 'a' * 121, currencyCode: 'THB', timeZone: 'UTC'), {'name': FieldProblem.tooLong});
    });

    test('currencies', () {
      expect(currencies, hasLength(13));
      expect(findCurrency('JPY')?.minorUnit, 0);
      expect(findCurrency('THB')?.minorUnit, 2);
      expect(findCurrency('BTC'), isNull);
    });
  });
}
