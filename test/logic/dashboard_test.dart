import 'package:flutter_test/flutter_test.dart';
import 'package:tonlog/logic/dashboard.dart';

DashboardMachine machine(String name, {int workDays = 0, int charged = 0, int expenses = 0, int minutes = 0, int trips = 0}) {
  return DashboardMachine(equipmentId: name, name: name, workDays: workDays, chargedMinor: charged, expensesMinor: expenses, minutes: minutes, trips: trips);
}

void main() {
  test('the result of a machine is charged minus expenses', () {
    expect(machineResult(machine('PC 70', charged: 500000, expenses: 120000)), 380000);
    expect(machineResult(machine('PC 70', charged: 0, expenses: 120000)), -120000);
  });

  test('expenses per day of work are rounded, and unknown without work', () {
    expect(expensesPerWorkDay(machine('PC 70', expenses: 100000, workDays: 3)), 33333);
    expect(expensesPerWorkDay(machine('PC 70', expenses: 100001, workDays: 2)), 50001);
    expect(expensesPerWorkDay(machine('PC 70', expenses: 100000)), isNull);
  });

  test('the task count adds the counters and one for the missing start', () {
    expect(taskCount(const DashboardTasks()), 0);
    expect(
      taskCount(const DashboardTasks(reviewWork: 2, reviewExpenses: 1, reviewPayments: 3, reviewCharges: 1, workNotCharged: 4, timesheetUnconfirmed: 5)),
      16,
    );
    expect(taskCount(const DashboardTasks(reviewWork: 1, isStartMissing: true, isCashMissing: true)), 2);
    expect(taskCount(const DashboardTasks(isCashMissing: true)), 1);
  });

  test('task rows keep only what has something to do', () {
    final rows = taskRows(const DashboardTasks(reviewWork: 2, workNotCharged: 4, isCashMissing: true));
    expect([for (final row in rows) row.kind], [TaskKind.reviewWork, TaskKind.workNotCharged, TaskKind.cashMissing]);
    expect([for (final row in rows) row.count], [2, 4, null]);
    expect(taskRows(const DashboardTasks()), isEmpty);
  });

  test('the missing start date wins over the missing money', () {
    final rows = taskRows(const DashboardTasks(isStartMissing: true, isCashMissing: true));
    expect([for (final row in rows) row.kind], [TaskKind.startMissing]);
  });

  test('the company result ties to the machines', () {
    final summary = DashboardSummary(
      asOf: '2026-12-13',
      chargedMinor: 900000,
      chargedSharedMinor: 150000,
      purchasesMinor: 300000,
      purchasesSharedMinor: 50000,
      salaryMinor: 200000,
      machines: [machine('PC 70', charged: 500000, expenses: 200000), machine('Kubota', charged: 250000, expenses: 50000)],
    );
    expect(summary.expensesMinor, 500000);
    expect(summary.resultMinor, 400000);
    expect(summary.sharedExpensesMinor, 250000);
    expect(summary.machinesResultMinor, 500000);
    expect(summary.machinesResultMinor + summary.chargedSharedMinor - summary.sharedExpensesMinor, summary.resultMinor);
  });

  test('the salary row shows with salary or with employees', () {
    expect(const DashboardSummary(asOf: '2026-12-13').hasSalary, isFalse);
    expect(const DashboardSummary(asOf: '2026-12-13', salaryMinor: 1).hasSalary, isTrue);
    expect(const DashboardSummary(asOf: '2026-12-13', debts: DashboardDebts(hasStaff: true)).hasSalary, isTrue);
    expect(const DashboardSummary(asOf: '2026-12-13', debts: DashboardDebts()).hasSalary, isFalse);
  });

  test('machines sort by name without regard to case', () {
    final sorted = sortMachines([machine('kubota'), machine('PC 70'), machine('Hino')], MachineSort.name, isDescending: false);
    expect([for (final row in sorted) row.name], ['Hino', 'kubota', 'PC 70']);
  });

  test('numbers sort from the largest and ties go by name', () {
    final machines = [machine('B', charged: 100), machine('C', charged: 300), machine('A', charged: 100)];
    expect(startsDescending(MachineSort.charged), isTrue);
    expect(startsDescending(MachineSort.name), isFalse);
    expect([for (final row in sortMachines(machines, MachineSort.charged, isDescending: true)) row.name], ['C', 'A', 'B']);
    expect([for (final row in sortMachines(machines, MachineSort.charged, isDescending: false)) row.name], ['A', 'B', 'C']);
  });

  test('a machine without a day of work stays at the bottom in both directions', () {
    final machines = [machine('Idle', expenses: 900), machine('Busy', expenses: 600, workDays: 2), machine('Cheap', expenses: 100, workDays: 1)];
    expect([for (final row in sortMachines(machines, MachineSort.perDay, isDescending: true)) row.name], ['Busy', 'Cheap', 'Idle']);
    expect([for (final row in sortMachines(machines, MachineSort.perDay, isDescending: false)) row.name], ['Cheap', 'Busy', 'Idle']);
  });

  test('the salary row opens the last day of the period that has begun', () {
    expect(salaryDay('2026-12-13', '2026-12-10'), '2026-12-10');
    expect(salaryDay('2026-11-30', '2026-12-10'), '2026-11-30');
    expect(salaryDay('2026-12-10', '2026-12-10'), '2026-12-10');
  });

  test('the summary is read from the answer of the function', () {
    final summary = DashboardSummary.fromJson({
      'as_of': '2026-12-13',
      'is_tracked': true,
      'tracking_start_on': '2026-11-01',
      'charged_minor': 3040000,
      'charged_shared_minor': 150000,
      'purchases_minor': 500000,
      'purchases_shared_minor': 0,
      'fuel_liters': 120.5,
      'salary_minor': 1060000,
      'money': {'in_minor': 400000, 'out_minor': 900000, 'balance_minor': null},
      'debts': {'receivable_minor': 7040000, 'receivable_advances_minor': 0, 'payable_minor': 0, 'payable_advances_minor': 0, 'staff_minor': 1940000, 'staff_advances_minor': 0, 'has_staff': true},
      'machines': [
        {'equipment_id': 'one', 'name': 'PC 70', 'is_external': false, 'is_archived': false, 'work_days': 3, 'minutes': 400, 'trips': 0, 'charged_minor': 690000, 'expenses_minor': 100000, 'repairs_minor': 0, 'fuel_minor': 100000},
      ],
      'tasks': {'review_work': 1, 'review_work_date': '2026-12-09', 'review_expenses': 0, 'review_payments': 0, 'review_charges': 0, 'work_not_charged': 2, 'work_not_charged_date': '2026-12-10', 'timesheet_unconfirmed': 5, 'timesheet_date': '2026-12-08', 'is_start_missing': false, 'is_cash_missing': true},
    });
    expect(summary.balanceMinor, isNull);
    expect(summary.fuelLiters, 120.5);
    expect(summary.debts?.staffMinor, 1940000);
    expect(summary.machines.single.workDays, 3);
    expect(summary.tasks.reviewWorkDate, '2026-12-09');
    expect(taskCount(summary.tasks), 9);
    expect(summary.hasSalary, isTrue);
  });
}
