import 'package:flutter_test/flutter_test.dart';
import 'package:tonlog/logic/dates.dart';
import 'package:tonlog/logic/payroll.dart';

const _monday = '2026-12-07';

TimesheetDay _day(String workDate, {String status = 'worked', int? amountMinor, int bonusMinor = 0, bool isConfirmed = true, String employeeId = 'e1'}) {
  return TimesheetDay(
    id: '$employeeId-$workDate',
    employeeId: employeeId,
    workDate: workDate,
    status: status,
    amountMinor: amountMinor,
    bonusMinor: bonusMinor,
    isConfirmed: isConfirmed,
  );
}

void main() {
  final dates = weekDates(_monday);

  group('pay of a week', () {
    test('PY-01: five worked days and one "no orders" day by 1 000 give 6 000', () {
      final days = [
        for (final date in dates.take(5)) _day(date, amountMinor: 100000),
        _day(dates[5], status: 'available', amountMinor: 100000),
      ];
      expect(sumConfirmedPay(days), 600000);
    });

    test('PY-02: a confirmed sick day pays nothing and an unconfirmed day is not counted', () {
      final days = [
        for (final date in dates.take(4)) _day(date, amountMinor: 100000),
        _day(dates[4], status: 'sick'),
        _day(dates[5], amountMinor: 100000),
        _day(dates[6], isConfirmed: false),
      ];
      expect(sumConfirmedPay(days), 500000);
    });

    test('PY-03: confirmed days keep the rate they were confirmed with', () {
      final days = [
        for (final date in dates.take(3)) _day(date, amountMinor: 100000),
        for (final date in dates.skip(3).take(3)) _day(date, amountMinor: 120000),
      ];
      expect(sumConfirmedPay(days), 660000);
    });

    test('PY-04: a bonus of 600 on Saturday is added once', () {
      final days = [
        for (final date in dates.take(5)) _day(date, amountMinor: 100000),
        _day(dates[5], amountMinor: 100000, bonusMinor: 60000),
      ];
      expect(sumConfirmedPay(days), 660000);
    });
  });

  group('pay of a day', () {
    test('a day by the rate shows the current rate until it is confirmed', () {
      expect(dayPay(_day(_monday, isConfirmed: false), 100000), 100000);
      expect(dayPay(_day(_monday, isConfirmed: false, bonusMinor: 5000), 100000), 105000);
      expect(dayPay(_day(_monday, isConfirmed: false), null), 0);
    });

    test('a frozen amount wins over the current rate', () {
      expect(dayPay(_day(_monday, amountMinor: 100000), 120000), 100000);
    });

    test('an unpaid status pays only its bonus', () {
      expect(dayPay(_day(_monday, status: 'sick', bonusMinor: 20000), 100000), 20000);
      expect(dayPay(_day(_monday, status: 'other', amountMinor: 45000), 100000), 45000);
    });

    test('only worked and available are paid by the rate', () {
      expect([for (final status in timesheetStatuses) isRateStatus(status)], [true, true, false, false, false, false]);
    });
  });

  group('week table', () {
    const somchai = Employee(id: 'e1', name: 'Somchai', dailyRateMinor: 100000);
    const nok = Employee(id: 'e2', name: 'Nok');
    const former = Employee(id: 'e3', name: 'Former', dailyRateMinor: 90000, archivedAt: '2026-11-01T00:00:00Z');

    test('Monday to Saturday are proposed as worked, Sunday stays empty', () {
      expect([for (final date in dates) proposedStatus(date)], ['worked', 'worked', 'worked', 'worked', 'worked', 'worked', null]);
    });

    test('a saved day replaces the proposal', () {
      final saved = savedTimesheetDays([_day(dates[1], status: 'sick', bonusMinor: 100)]);
      final cell = timesheetCell(somchai, dates[1], saved)!;
      expect((cell.status, cell.isConfirmed, cell.hasBonus, cell.isSaved), ('sick', true, true, true));
      final proposal = timesheetCell(somchai, dates[0], saved)!;
      expect((proposal.status, proposal.isConfirmed, proposal.isSaved), ('worked', false, false));
      expect(timesheetCell(somchai, dates[6], saved), isNull);
    });

    test('an archived employee gets no proposals and is listed only with days in the week', () {
      expect(timesheetCell(former, dates[0], const {}), isNull);
      expect(timesheetEmployees([somchai, former], const []).map((employee) => employee.id), ['e1']);
      expect(timesheetEmployees([somchai, former], [_day(dates[0], employeeId: 'e3')]).map((employee) => employee.id), ['e1', 'e3']);
    });

    test('days to confirm are counted up to today', () {
      final saved = savedTimesheetDays([_day(dates[0]), _day(dates[6], isConfirmed: false, status: 'leave')]);
      // Wednesday: Monday is confirmed, Tuesday and Wednesday wait; the marked Sunday is still ahead.
      expect(pendingCells([somchai], dates, dates[2], saved).length, 2);
      expect(pendingCells([somchai], dates, dates[6], saved).length, 6);
    });

    test('an employee without a rate blocks confirming only for days paid by the rate', () {
      final pending = pendingCells([somchai, nok], dates, dates[1], const {});
      expect(namesWithoutRate(pending), ['Nok']);
      final unpaid = savedTimesheetDays([
        _day(dates[0], employeeId: 'e2', status: 'sick', isConfirmed: false),
        _day(dates[1], employeeId: 'e2', status: 'day_off', isConfirmed: false),
      ]);
      expect(namesWithoutRate(pendingCells([nok], dates, dates[1], unpaid)), isEmpty);
    });
  });

  group('day window checks', () {
    Map<DayField, DayProblem> check({String? status = 'worked', String amount = '', String bonus = '', String note = '', bool shouldConfirm = true}) {
      return dayProblems(status: status, amountText: amount, bonusText: bonus, note: note, shouldConfirm: shouldConfirm, minorUnit: 2);
    }

    test('a status is required', () {
      expect(check(status: null), {DayField.status: DayProblem.required});
      expect(check(), isEmpty);
    });

    test('"other" is confirmed only with an amount and a note', () {
      expect(check(status: 'other'), {DayField.amount: DayProblem.amountRequired, DayField.note: DayProblem.noteRequired});
      expect(check(status: 'other', amount: '450', note: 'Half a day'), isEmpty);
      expect(check(status: 'other', amount: '0', note: 'Paid leave'), isEmpty);
    });

    test('"other" is saved without confirming with nothing filled, but not with a wrong amount', () {
      expect(check(status: 'other', shouldConfirm: false), isEmpty);
      expect(check(status: 'other', amount: '-5', shouldConfirm: false), {DayField.amount: DayProblem.amountRequired});
      expect(check(status: 'other', amount: 'abc', shouldConfirm: false), {DayField.amount: DayProblem.amountRequired});
    });

    test('a bonus is empty or a number that is not negative', () {
      expect(check(bonus: '600'), isEmpty);
      expect(check(bonus: '-1'), {DayField.bonus: DayProblem.number});
      expect(check(bonus: 'x'), {DayField.bonus: DayProblem.number});
      expect(nonNegativeAmount('1,250.50', 2), 125050);
    });
  });

  group('employee form checks', () {
    Map<EmployeeField, EmployeeProblem> check({String name = 'Somchai', String rate = '', String opening = ''}) {
      return employeeProblems(name: name, dailyRateText: rate, openingBalanceText: opening, minorUnit: 2);
    }

    test('the name is required and not longer than 120', () {
      expect(check(name: '  '), {EmployeeField.name: EmployeeProblem.required});
      expect(check(name: 'a' * 121), {EmployeeField.name: EmployeeProblem.tooLong});
    });

    test('the rate may be empty; a filled one is an amount greater than zero', () {
      expect(check(), isEmpty);
      expect(check(rate: '1,000'), isEmpty);
      expect(check(rate: '0'), {EmployeeField.dailyRate: EmployeeProblem.amount});
      expect(check(rate: 'abc'), {EmployeeField.dailyRate: EmployeeProblem.amount});
    });

    test('PY-10: the old debt may be negative, an advance', () {
      expect(check(opening: '4000'), isEmpty);
      expect(check(opening: '-2,000'), isEmpty);
      expect(check(opening: '4 thousand'), {EmployeeField.openingBalance: EmployeeProblem.signedAmount});
    });
  });
}
