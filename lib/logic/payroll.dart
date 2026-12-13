import 'dates.dart';
import 'money.dart';
import 'payments.dart';

const timesheetStatuses = ['worked', 'available', 'sick', 'leave', 'day_off', 'other'];
const otherStatus = 'other';

// Paid by the daily rate of the employee; the rest is zero or a hand-entered amount.
const _rateStatuses = ['worked', 'available'];

class Employee {
  const Employee({
    required this.id,
    required this.name,
    this.dailyRateMinor,
    this.phone = '',
    this.notes = '',
    this.openingBalanceMinor = 0,
    this.openingBalanceNote = '',
    this.archivedAt,
  });

  factory Employee.fromRow(Map<String, dynamic> row) {
    return Employee(
      id: row['id'] as String,
      name: row['name'] as String? ?? '',
      dailyRateMinor: (row['daily_rate_minor'] as num?)?.toInt(),
      phone: row['phone'] as String? ?? '',
      notes: row['notes'] as String? ?? '',
      openingBalanceMinor: (row['opening_balance_minor'] as num?)?.toInt() ?? 0,
      openingBalanceNote: row['opening_balance_note'] as String? ?? '',
      archivedAt: row['archived_at'] as String?,
    );
  }

  final String id;
  final String name;
  final int? dailyRateMinor;
  final String phone;
  final String notes;
  final int openingBalanceMinor;
  final String openingBalanceNote;
  final String? archivedAt;

  bool get isArchived => archivedAt != null;

  bool get hasRate => (dailyRateMinor ?? 0) > 0;
}

class TimesheetDay {
  const TimesheetDay({
    required this.id,
    required this.employeeId,
    required this.workDate,
    required this.status,
    this.amountMinor,
    this.bonusMinor = 0,
    this.note = '',
    this.isConfirmed = false,
  });

  factory TimesheetDay.fromRow(Map<String, dynamic> row) {
    return TimesheetDay(
      id: row['id'] as String,
      employeeId: row['employee_id'] as String,
      workDate: row['work_date'] as String,
      status: row['status'] as String,
      amountMinor: (row['amount_minor'] as num?)?.toInt(),
      bonusMinor: (row['bonus_minor'] as num?)?.toInt() ?? 0,
      note: row['note'] as String? ?? '',
      isConfirmed: row['is_confirmed'] as bool? ?? false,
    );
  }

  final String id;
  final String employeeId;
  final String workDate;
  final String status;

  /// The amount of the day without the bonus; frozen when the day is confirmed.
  final int? amountMinor;
  final int bonusMinor;
  final String note;
  final bool isConfirmed;
}

/// One row of the employee_balances view; a negative balance is an advance.
class EmployeeBalance {
  const EmployeeBalance({required this.employeeId, this.openingBalanceMinor = 0, this.accruedMinor = 0, this.paidMinor = 0, this.balanceMinor = 0});

  factory EmployeeBalance.fromRow(Map<String, dynamic> row) {
    int amount(String column) => (row[column] as num?)?.toInt() ?? 0;
    return EmployeeBalance(
      employeeId: row['employee_id'] as String,
      openingBalanceMinor: amount('opening_balance_minor'),
      accruedMinor: amount('accrued_minor'),
      paidMinor: amount('paid_minor'),
      balanceMinor: amount('balance_minor'),
    );
  }

  final String employeeId;
  final int openingBalanceMinor;
  final int accruedMinor;
  final int paidMinor;
  final int balanceMinor;
}

bool isRateStatus(String status) => _rateStatuses.contains(status);

/// Monday to Saturday open as "worked"; Sunday stays empty until someone marks it.
String? proposedStatus(String isoDate) => parseIsoDate(isoDate).weekday == DateTime.sunday ? null : 'worked';

/// Pay of a day with its bonus. A day paid by the rate shows the current rate until it is confirmed.
int dayPay(TimesheetDay day, int? rateMinor) {
  final base = day.amountMinor ?? (isRateStatus(day.status) ? rateMinor ?? 0 : 0);
  return base + day.bonusMinor;
}

/// Only confirmed days are salary; an unconfirmed day is not a zero, it is simply not counted yet.
int sumConfirmedPay(Iterable<TimesheetDay> days) {
  var total = 0;
  for (final day in days) {
    total += day.isConfirmed ? (day.amountMinor ?? 0) + day.bonusMinor : 0;
  }
  return total;
}

String timesheetKey(String employeeId, String isoDate) => '$employeeId|$isoDate';

Map<String, TimesheetDay> savedTimesheetDays(Iterable<TimesheetDay> days) {
  return {for (final day in days) timesheetKey(day.employeeId, day.workDate): day};
}

/// What one cell of the week shows: a saved day, or the proposal for a day nobody has marked yet.
class TimesheetCell {
  const TimesheetCell({required this.status, this.isConfirmed = false, this.hasBonus = false, this.isSaved = false});

  final String status;
  final bool isConfirmed;
  final bool hasBonus;
  final bool isSaved;
}

TimesheetCell? timesheetCell(Employee employee, String isoDate, Map<String, TimesheetDay> savedDays) {
  final saved = savedDays[timesheetKey(employee.id, isoDate)];
  if (saved != null) {
    return TimesheetCell(status: saved.status, isConfirmed: saved.isConfirmed, hasBonus: saved.bonusMinor > 0, isSaved: true);
  }
  final proposed = employee.isArchived ? null : proposedStatus(isoDate);
  return proposed == null ? null : TimesheetCell(status: proposed);
}

/// Active employees, plus archived ones that still have days in this week.
List<Employee> timesheetEmployees(List<Employee> employees, Iterable<TimesheetDay> days) {
  final markedIds = {for (final day in days) day.employeeId};
  return [
    for (final employee in employees)
      if (!employee.isArchived || markedIds.contains(employee.id)) employee,
  ];
}

typedef PendingCell = ({Employee employee, TimesheetCell cell});

/// Days up to today that wait for confirming: marked ones and the Monday to Saturday proposals.
List<PendingCell> pendingCells(List<Employee> rows, List<String> dates, String today, Map<String, TimesheetDay> savedDays) {
  final pending = <PendingCell>[];
  for (final employee in rows) {
    for (final date in dates) {
      if (date.compareTo(today) > 0) {
        continue;
      }
      final cell = timesheetCell(employee, date, savedDays);
      if (cell != null && !cell.isConfirmed) {
        pending.add((employee: employee, cell: cell));
      }
    }
  }
  return pending;
}

/// A day paid by the rate cannot be confirmed while the employee has no rate.
List<String> namesWithoutRate(List<PendingCell> pending) {
  final names = <String>[];
  for (final item in pending) {
    if (!item.employee.hasRate && isRateStatus(item.cell.status) && !names.contains(item.employee.name)) {
      names.add(item.employee.name);
    }
  }
  return names;
}

/// An amount of a day or a bonus: zero is allowed, a minus is not. Null when the text is not such an amount.
int? nonNegativeAmount(String text, int minorUnit) {
  final amount = parseSignedAmountInput(text, minorUnit);
  return amount != null && amount >= 0 ? amount : null;
}

enum DayField { status, amount, bonus, note }

enum DayProblem { required, amountRequired, noteRequired, number }

/// Checks of the day window. "Other" needs its amount and note only when the day is being confirmed.
Map<DayField, DayProblem> dayProblems({
  required String? status,
  required String amountText,
  required String bonusText,
  required String note,
  required bool shouldConfirm,
  required int minorUnit,
}) {
  final problems = <DayField, DayProblem>{};
  if (status == null) {
    problems[DayField.status] = DayProblem.required;
  }
  if (status == otherStatus) {
    final hasWrongAmount = amountText.trim().isEmpty ? shouldConfirm : nonNegativeAmount(amountText, minorUnit) == null;
    if (hasWrongAmount) {
      problems[DayField.amount] = DayProblem.amountRequired;
    }
    if (shouldConfirm && note.trim().isEmpty) {
      problems[DayField.note] = DayProblem.noteRequired;
    }
  }
  if (bonusText.trim().isNotEmpty && nonNegativeAmount(bonusText, minorUnit) == null) {
    problems[DayField.bonus] = DayProblem.number;
  }
  return problems;
}

enum EmployeeField { name, dailyRate, openingBalance }

enum EmployeeProblem { required, tooLong, amount, signedAmount }

Map<EmployeeField, EmployeeProblem> employeeProblems({
  required String name,
  required String dailyRateText,
  required String openingBalanceText,
  required int minorUnit,
}) {
  final problems = <EmployeeField, EmployeeProblem>{};
  final trimmed = name.trim();
  if (trimmed.isEmpty) {
    problems[EmployeeField.name] = EmployeeProblem.required;
  } else if (trimmed.length > 120) {
    problems[EmployeeField.name] = EmployeeProblem.tooLong;
  }
  if (dailyRateText.trim().isNotEmpty && parseAmountInput(dailyRateText, minorUnit) == null) {
    problems[EmployeeField.dailyRate] = EmployeeProblem.amount;
  }
  if (openingAmount(openingBalanceText, minorUnit) == null) {
    problems[EmployeeField.openingBalance] = EmployeeProblem.signedAmount;
  }
  return problems;
}
