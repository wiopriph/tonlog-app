int _int(Object? value) => (value as num?)?.toInt() ?? 0;

/// One machine row of the dashboard_summary function.
class DashboardMachine {
  const DashboardMachine({
    required this.equipmentId,
    required this.name,
    this.isExternal = false,
    this.isArchived = false,
    this.workDays = 0,
    this.minutes = 0,
    this.trips = 0,
    this.chargedMinor = 0,
    this.expensesMinor = 0,
    this.repairsMinor = 0,
    this.fuelMinor = 0,
  });

  factory DashboardMachine.fromJson(Map<String, dynamic> json) {
    return DashboardMachine(
      equipmentId: json['equipment_id'] as String,
      name: json['name'] as String? ?? '',
      isExternal: json['is_external'] as bool? ?? false,
      isArchived: json['is_archived'] as bool? ?? false,
      workDays: _int(json['work_days']),
      minutes: _int(json['minutes']),
      trips: _int(json['trips']),
      chargedMinor: _int(json['charged_minor']),
      expensesMinor: _int(json['expenses_minor']),
      repairsMinor: _int(json['repairs_minor']),
      fuelMinor: _int(json['fuel_minor']),
    );
  }

  final String equipmentId;
  final String name;
  final bool isExternal;
  final bool isArchived;
  final int workDays;
  final int minutes;
  final int trips;
  final int chargedMinor;
  final int expensesMinor;
  final int repairsMinor;
  final int fuelMinor;
}

/// Debts and advances are separate sums: an advance never reduces the debt of another party.
class DashboardDebts {
  const DashboardDebts({
    this.receivableMinor = 0,
    this.receivableAdvancesMinor = 0,
    this.payableMinor = 0,
    this.payableAdvancesMinor = 0,
    this.staffMinor = 0,
    this.staffAdvancesMinor = 0,
    this.hasStaff = false,
  });

  factory DashboardDebts.fromJson(Map<String, dynamic> json) {
    return DashboardDebts(
      receivableMinor: _int(json['receivable_minor']),
      receivableAdvancesMinor: _int(json['receivable_advances_minor']),
      payableMinor: _int(json['payable_minor']),
      payableAdvancesMinor: _int(json['payable_advances_minor']),
      staffMinor: _int(json['staff_minor']),
      staffAdvancesMinor: _int(json['staff_advances_minor']),
      hasStaff: json['has_staff'] as bool? ?? false,
    );
  }

  final int receivableMinor;
  final int receivableAdvancesMinor;
  final int payableMinor;
  final int payableAdvancesMinor;
  final int staffMinor;
  final int staffAdvancesMinor;
  final bool hasStaff;
}

class DashboardTasks {
  const DashboardTasks({
    this.reviewWork = 0,
    this.reviewWorkDate,
    this.reviewExpenses = 0,
    this.reviewPayments = 0,
    this.reviewCharges = 0,
    this.workNotCharged = 0,
    this.workNotChargedDate,
    this.timesheetUnconfirmed = 0,
    this.timesheetDate,
    this.isStartMissing = false,
    this.isCashMissing = false,
  });

  factory DashboardTasks.fromJson(Map<String, dynamic> json) {
    return DashboardTasks(
      reviewWork: _int(json['review_work']),
      reviewWorkDate: json['review_work_date'] as String?,
      reviewExpenses: _int(json['review_expenses']),
      reviewPayments: _int(json['review_payments']),
      reviewCharges: _int(json['review_charges']),
      workNotCharged: _int(json['work_not_charged']),
      workNotChargedDate: json['work_not_charged_date'] as String?,
      timesheetUnconfirmed: _int(json['timesheet_unconfirmed']),
      timesheetDate: json['timesheet_date'] as String?,
      isStartMissing: json['is_start_missing'] as bool? ?? false,
      isCashMissing: json['is_cash_missing'] as bool? ?? false,
    );
  }

  final int reviewWork;
  final String? reviewWorkDate;
  final int reviewExpenses;
  final int reviewPayments;
  final int reviewCharges;
  final int workNotCharged;
  final String? workNotChargedDate;
  final int timesheetUnconfirmed;
  final String? timesheetDate;
  final bool isStartMissing;
  final bool isCashMissing;
}

/// What the dashboard_summary function returns for a period.
class DashboardSummary {
  const DashboardSummary({
    required this.asOf,
    this.isTracked = true,
    this.trackingStartOn,
    this.chargedMinor = 0,
    this.chargedSharedMinor = 0,
    this.purchasesMinor = 0,
    this.purchasesSharedMinor = 0,
    this.fuelLiters = 0,
    this.salaryMinor = 0,
    this.moneyInMinor = 0,
    this.moneyOutMinor = 0,
    this.balanceMinor,
    this.debts,
    this.machines = const [],
    this.tasks = const DashboardTasks(),
  });

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    final money = json['money'] as Map<String, dynamic>? ?? const {};
    final debts = json['debts'] as Map<String, dynamic>?;
    return DashboardSummary(
      asOf: json['as_of'] as String,
      isTracked: json['is_tracked'] as bool? ?? true,
      trackingStartOn: json['tracking_start_on'] as String?,
      chargedMinor: _int(json['charged_minor']),
      chargedSharedMinor: _int(json['charged_shared_minor']),
      purchasesMinor: _int(json['purchases_minor']),
      purchasesSharedMinor: _int(json['purchases_shared_minor']),
      fuelLiters: (json['fuel_liters'] as num?)?.toDouble() ?? 0,
      salaryMinor: _int(json['salary_minor']),
      moneyInMinor: _int(money['in_minor']),
      moneyOutMinor: _int(money['out_minor']),
      balanceMinor: (money['balance_minor'] as num?)?.toInt(),
      debts: debts == null ? null : DashboardDebts.fromJson(debts),
      machines: [
        for (final machine in json['machines'] as List<dynamic>? ?? const []) DashboardMachine.fromJson(machine as Map<String, dynamic>),
      ],
      tasks: DashboardTasks.fromJson(json['tasks'] as Map<String, dynamic>? ?? const {}),
    );
  }

  final String asOf;

  /// False for a period that ends before the start of tracking: money and debts are not known then.
  final bool isTracked;
  final String? trackingStartOn;
  final int chargedMinor;
  final int chargedSharedMinor;
  final int purchasesMinor;
  final int purchasesSharedMinor;
  final double fuelLiters;
  final int salaryMinor;
  final int moneyInMinor;
  final int moneyOutMinor;
  final int? balanceMinor;
  final DashboardDebts? debts;
  final List<DashboardMachine> machines;
  final DashboardTasks tasks;

  int get expensesMinor => purchasesMinor + salaryMinor;

  int get resultMinor => chargedMinor - expensesMinor;

  int get sharedExpensesMinor => purchasesSharedMinor + salaryMinor;

  int get machinesResultMinor {
    var total = 0;
    for (final machine in machines) {
      total += machineResult(machine);
    }
    return total;
  }

  /// A company without employees does not see an empty salary row.
  bool get hasSalary => salaryMinor > 0 || (debts?.hasStaff ?? false);
}

/// Result of a machine before the shared expenses of the company.
int machineResult(DashboardMachine machine) => machine.chargedMinor - machine.expensesMinor;

/// Null when the machine had no day of work: there is nothing to divide by.
int? expensesPerWorkDay(DashboardMachine machine) {
  return machine.workDays > 0 ? (machine.expensesMinor / machine.workDays).round() : null;
}

int taskCount(DashboardTasks tasks) {
  return tasks.reviewWork +
      tasks.reviewExpenses +
      tasks.reviewPayments +
      tasks.reviewCharges +
      tasks.workNotCharged +
      tasks.timesheetUnconfirmed +
      (tasks.isStartMissing || tasks.isCashMissing ? 1 : 0);
}

enum TaskKind { reviewWork, reviewExpenses, reviewPayments, reviewCharges, workNotCharged, timesheet, startMissing, cashMissing }

typedef TaskRow = ({TaskKind kind, int? count});

/// The rows of "To check": only tasks with something to do; the opening task has no count.
List<TaskRow> taskRows(DashboardTasks tasks) {
  final counted = <TaskRow>[
    (kind: TaskKind.reviewWork, count: tasks.reviewWork),
    (kind: TaskKind.reviewExpenses, count: tasks.reviewExpenses),
    (kind: TaskKind.reviewPayments, count: tasks.reviewPayments),
    (kind: TaskKind.reviewCharges, count: tasks.reviewCharges),
    (kind: TaskKind.workNotCharged, count: tasks.workNotCharged),
    (kind: TaskKind.timesheet, count: tasks.timesheetUnconfirmed),
  ];
  return [
    for (final row in counted)
      if ((row.count ?? 0) > 0) row,
    if (tasks.isStartMissing)
      (kind: TaskKind.startMissing, count: null)
    else if (tasks.isCashMissing)
      (kind: TaskKind.cashMissing, count: null),
  ];
}

enum MachineSort { name, workDays, minutes, trips, charged, expenses, perDay, result }

Comparable<Object>? _sortValue(DashboardMachine machine, MachineSort key) {
  return switch (key) {
    MachineSort.name => machine.name.toLowerCase(),
    MachineSort.workDays => machine.workDays,
    MachineSort.minutes => machine.minutes,
    MachineSort.trips => machine.trips,
    MachineSort.charged => machine.chargedMinor,
    MachineSort.expenses => machine.expensesMinor,
    MachineSort.perDay => expensesPerWorkDay(machine),
    MachineSort.result => machineResult(machine),
  };
}

/// Numbers start from the largest: that is what the owner looks for first.
bool startsDescending(MachineSort key) => key != MachineSort.name;

List<DashboardMachine> sortMachines(List<DashboardMachine> machines, MachineSort key, {required bool isDescending}) {
  final direction = isDescending ? -1 : 1;
  return [...machines]..sort((left, right) {
    final leftValue = _sortValue(left, key);
    final rightValue = _sortValue(right, key);
    // A machine without a value (no day of work) stays at the bottom in both directions.
    if (leftValue == null || rightValue == null) {
      if (leftValue == null && rightValue == null) {
        return 0;
      }
      return leftValue == null ? 1 : -1;
    }
    final order = leftValue.compareTo(rightValue);
    if (order == 0) {
      return left.name.compareTo(right.name);
    }
    return order * direction;
  });
}

/// The timesheet is a week screen: the row opens the last day of the period that has already begun.
String salaryDay(String periodTo, String today) => periodTo.compareTo(today) < 0 ? periodTo : today;
