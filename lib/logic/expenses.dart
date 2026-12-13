import 'dates.dart';

/// The list lives in code, as in the web cabinet: a new category is added here and in the texts, without a migration.
const expenseCategories = ['fuel', 'parts', 'repair_service', 'maintenance', 'transport', 'disposal', 'hired_equipment', 'other'];
const fuelCategory = 'fuel';

class Contact {
  const Contact({
    required this.id,
    required this.name,
    this.contactName = '',
    this.phone = '',
    this.notes = '',
    this.openingReceivableMinor = 0,
    this.openingPayableMinor = 0,
    this.openingNote = '',
    this.archivedAt,
  });

  factory Contact.fromRow(Map<String, dynamic> row) {
    return Contact(
      id: row['id'] as String,
      name: row['name'] as String? ?? '',
      contactName: row['contact_name'] as String? ?? '',
      phone: row['phone'] as String? ?? '',
      notes: row['notes'] as String? ?? '',
      openingReceivableMinor: (row['opening_receivable_minor'] as num?)?.toInt() ?? 0,
      openingPayableMinor: (row['opening_payable_minor'] as num?)?.toInt() ?? 0,
      openingNote: row['opening_note'] as String? ?? '',
      archivedAt: row['archived_at'] as String?,
    );
  }

  final String id;
  final String name;
  final String contactName;
  final String phone;
  final String notes;

  /// What the contact owed us and we owed the contact on the day tracking started; negative is an advance.
  final int openingReceivableMinor;
  final int openingPayableMinor;
  final String openingNote;
  final String? archivedAt;

  bool get isArchived => archivedAt != null;
}

class Repair {
  const Repair({required this.id, required this.equipmentId, required this.title, required this.startedOn, this.completedOn, this.description = ''});

  factory Repair.fromRow(Map<String, dynamic> row) {
    return Repair(
      id: row['id'] as String,
      equipmentId: row['equipment_id'] as String,
      title: row['title'] as String? ?? '',
      startedOn: row['started_on'] as String,
      completedOn: row['completed_on'] as String?,
      description: row['description'] as String? ?? '',
    );
  }

  final String id;
  final String equipmentId;
  final String title;
  final String startedOn;
  final String? completedOn;
  final String description;

  bool get isOpen => completedOn == null;
}

class Expense {
  const Expense({
    required this.id,
    required this.expenseDate,
    required this.description,
    required this.category,
    this.amountMinor,
    this.equipmentId,
    this.repairId,
    this.contactId,
    this.orderId,
    this.fuelLiters,
    this.isPaidNow = true,
    this.needsReview = false,
    this.sourceText = '',
    this.notes = '',
    this.createdAt = '',
  });

  factory Expense.fromRow(Map<String, dynamic> row) {
    return Expense(
      id: row['id'] as String,
      expenseDate: row['expense_date'] as String,
      description: row['description'] as String? ?? '',
      category: row['category'] as String? ?? 'other',
      amountMinor: (row['amount_minor'] as num?)?.toInt(),
      equipmentId: row['equipment_id'] as String?,
      repairId: row['repair_id'] as String?,
      contactId: row['contact_id'] as String?,
      orderId: row['order_id'] as String?,
      fuelLiters: (row['fuel_liters'] as num?)?.toDouble(),
      isPaidNow: row['is_paid_now'] as bool? ?? true,
      needsReview: row['needs_review'] as bool? ?? false,
      sourceText: row['source_text'] as String? ?? '',
      notes: row['notes'] as String? ?? '',
      createdAt: row['created_at'] as String? ?? '',
    );
  }

  final String id;
  final String expenseDate;
  final String description;
  final String category;
  final int? amountMinor;
  final String? equipmentId;
  final String? repairId;
  final String? contactId;
  final String? orderId;
  final double? fuelLiters;
  final bool isPaidNow;
  final bool needsReview;
  final String sourceText;
  final String notes;
  final String createdAt;
}

/// A payment as the expense screens need it; the Money section reads the rest of the row.
class ExpensePayment {
  const ExpensePayment({required this.amountMinor, this.id = '', this.expenseId, this.needsReview = false, this.paymentDate = '', this.description = '', this.reference = ''});

  factory ExpensePayment.fromRow(Map<String, dynamic> row) {
    return ExpensePayment(
      id: row['id'] as String? ?? '',
      expenseId: row['expense_id'] as String?,
      amountMinor: (row['amount_minor'] as num?)?.toInt() ?? 0,
      needsReview: row['needs_review'] as bool? ?? false,
      paymentDate: row['payment_date'] as String? ?? '',
      description: row['description'] as String? ?? '',
      reference: row['reference'] as String? ?? '',
    );
  }

  final String id;
  final String? expenseId;
  final int amountMinor;
  final bool needsReview;
  final String paymentDate;
  final String description;
  final String reference;
}

/// Expenses marked to clarify stay out of every total.
int sumExpenses(Iterable<Expense> expenses) {
  var total = 0;
  for (final expense in expenses) {
    total += expense.needsReview ? 0 : expense.amountMinor ?? 0;
  }
  return total;
}

double sumLiters(Iterable<Expense> expenses) {
  var milliliters = 0;
  for (final expense in expenses) {
    milliliters += expense.needsReview ? 0 : ((expense.fuelLiters ?? 0) * 1000).round();
  }
  return milliliters / 1000;
}

/// Sum of manual payments per expense, to tell paid, partly paid and unpaid purchases apart.
Map<String, int> paidByExpense(Iterable<ExpensePayment> payments) {
  final totals = <String, int>{};
  for (final payment in payments) {
    final expenseId = payment.expenseId;
    if (expenseId != null && !payment.needsReview) {
      totals[expenseId] = (totals[expenseId] ?? 0) + payment.amountMinor;
    }
  }
  return totals;
}

enum PaymentState { paid, partlyPaid, unpaid }

/// Null for a purchase paid at once: it needs no mark.
PaymentState? paymentState(Expense expense, Map<String, int> paidAmounts) {
  if (expense.isPaidNow) {
    return null;
  }
  final paid = paidAmounts[expense.id] ?? 0;
  if (paid <= 0) {
    return PaymentState.unpaid;
  }
  return paid >= (expense.amountMinor ?? 0) ? PaymentState.paid : PaymentState.partlyPaid;
}

/// What is still owed for a purchase on credit.
int leftToPay(Expense expense, Map<String, int> paidAmounts) {
  final left = (expense.amountMinor ?? 0) - (paidAmounts[expense.id] ?? 0);
  return left > 0 ? left : 0;
}

/// The "Not paid" filter: purchases fully covered by later payments are no longer unpaid.
List<Expense> stillUnpaid(Iterable<Expense> expenses, Map<String, int> paidAmounts) {
  return [
    for (final expense in expenses)
      if ((paidAmounts[expense.id] ?? 0) < (expense.amountMinor ?? 1)) expense,
  ];
}

/// The price of a liter in minor units, shown for reference; null until both numbers are known.
int? pricePerLiterMinor(int? amountMinor, double? liters) {
  if (amountMinor == null || amountMinor == 0 || liters == null || liters == 0) {
    return null;
  }
  return (amountMinor / liters).round();
}

/// Calendar days from the start to the end, or to today while the repair goes on.
int repairDays(Repair repair, String today) {
  final lastDay = repair.completedOn ?? today;
  final days = daysBetween(repair.startedOn, lastDay);
  return days < 1 ? 1 : days;
}

/// Sums the expenses of each repair from rows that carry only the repair, the amount and the mark.
Map<String, int> repairCosts(Iterable<Expense> expenses) {
  final costs = <String, int>{};
  for (final expense in expenses) {
    final repairId = expense.repairId;
    if (repairId != null) {
      costs[repairId] = (costs[repairId] ?? 0) + sumExpenses([expense]);
    }
  }
  return costs;
}

enum ExpenseField { expenseDate, description, amount, category, liters, contactId }

enum ExpenseProblem { date, dateInFuture, required, amount, number, contactRequiredForUnpaid }

/// The checks of the expense form, in the order of the web form. amountMinor and liters are the parsed inputs.
Map<ExpenseField, ExpenseProblem> expenseProblems({
  required String expenseDate,
  required String today,
  required String description,
  required String amountText,
  required int? amountMinor,
  required String? category,
  required String litersText,
  required double? liters,
  required String? contactId,
  required bool isPaidNow,
  required bool needsReview,
}) {
  final problems = <ExpenseField, ExpenseProblem>{};
  if (!isIsoDate(expenseDate)) {
    problems[ExpenseField.expenseDate] = ExpenseProblem.date;
  } else if (expenseDate.compareTo(today) > 0) {
    problems[ExpenseField.expenseDate] = ExpenseProblem.dateInFuture;
  }
  if (description.trim().isEmpty) {
    problems[ExpenseField.description] = ExpenseProblem.required;
  }
  if (amountText.trim().isNotEmpty ? amountMinor == null : !needsReview) {
    problems[ExpenseField.amount] = ExpenseProblem.amount;
  }
  if (category == null || category.isEmpty) {
    problems[ExpenseField.category] = ExpenseProblem.required;
  }
  if (category == fuelCategory && (litersText.trim().isNotEmpty ? liters == null : !needsReview)) {
    problems[ExpenseField.liters] = ExpenseProblem.number;
  }
  if (!isPaidNow && (contactId == null || contactId.isEmpty)) {
    problems[ExpenseField.contactId] = ExpenseProblem.contactRequiredForUnpaid;
  }
  return problems;
}

enum RepairField { equipmentId, title, startedOn, completedOn }

enum RepairProblem { required, date, dateInFuture, invalidRepairDates }

Map<RepairField, RepairProblem> repairProblems({
  required String? equipmentId,
  required String title,
  required String startedOn,
  required String completedOn,
  required String today,
}) {
  final problems = <RepairField, RepairProblem>{};
  if (equipmentId == null || equipmentId.isEmpty) {
    problems[RepairField.equipmentId] = RepairProblem.required;
  }
  if (title.trim().isEmpty) {
    problems[RepairField.title] = RepairProblem.required;
  }
  if (!isIsoDate(startedOn)) {
    problems[RepairField.startedOn] = RepairProblem.date;
  } else if (startedOn.compareTo(today) > 0) {
    problems[RepairField.startedOn] = RepairProblem.dateInFuture;
  }
  if (completedOn.isNotEmpty) {
    if (!isIsoDate(completedOn)) {
      problems[RepairField.completedOn] = RepairProblem.date;
    } else if (completedOn.compareTo(today) > 0) {
      problems[RepairField.completedOn] = RepairProblem.dateInFuture;
    } else if (completedOn.compareTo(startedOn) < 0) {
      problems[RepairField.completedOn] = RepairProblem.invalidRepairDates;
    }
  }
  return problems;
}
