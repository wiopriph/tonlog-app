import 'dates.dart';
import 'expenses.dart';
import 'money.dart';

const paymentIn = 'in';
const paymentOut = 'out';

class Payment {
  const Payment({
    required this.id,
    required this.paymentDate,
    required this.direction,
    required this.amountMinor,
    this.contactId,
    this.employeeId,
    this.orderId,
    this.expenseId,
    this.isAuto = false,
    this.description = '',
    this.reference = '',
    this.needsReview = false,
  });

  factory Payment.fromRow(Map<String, dynamic> row) {
    return Payment(
      id: row['id'] as String,
      paymentDate: row['payment_date'] as String,
      direction: row['direction'] as String,
      amountMinor: (row['amount_minor'] as num?)?.toInt() ?? 0,
      contactId: row['contact_id'] as String?,
      employeeId: row['employee_id'] as String?,
      orderId: row['order_id'] as String?,
      expenseId: row['expense_id'] as String?,
      isAuto: row['is_auto'] as bool? ?? false,
      description: row['description'] as String? ?? '',
      reference: row['reference'] as String? ?? '',
      needsReview: row['needs_review'] as bool? ?? false,
    );
  }

  final String id;
  final String paymentDate;
  final String direction;
  final int amountMinor;
  final String? contactId;
  final String? employeeId;
  final String? orderId;
  final String? expenseId;

  /// Created by an expense marked "paid at once"; changed only through that expense.
  final bool isAuto;
  final String description;
  final String reference;
  final bool needsReview;

  bool get isOut => direction == paymentOut;
}

/// One row of the contact_balances view; a negative receivable or payable is an advance.
class ContactBalance {
  const ContactBalance({
    required this.contactId,
    this.openingReceivableMinor = 0,
    this.chargedMinor = 0,
    this.receivedMinor = 0,
    this.receivableMinor = 0,
    this.openingPayableMinor = 0,
    this.purchasedMinor = 0,
    this.paidMinor = 0,
    this.payableMinor = 0,
  });

  factory ContactBalance.fromRow(Map<String, dynamic> row) {
    int amount(String column) => (row[column] as num?)?.toInt() ?? 0;
    return ContactBalance(
      contactId: row['contact_id'] as String,
      openingReceivableMinor: amount('opening_receivable_minor'),
      chargedMinor: amount('charged_minor'),
      receivedMinor: amount('received_minor'),
      receivableMinor: amount('receivable_minor'),
      openingPayableMinor: amount('opening_payable_minor'),
      purchasedMinor: amount('purchased_minor'),
      paidMinor: amount('paid_minor'),
      payableMinor: amount('payable_minor'),
    );
  }

  final String contactId;
  final int openingReceivableMinor;
  final int chargedMinor;
  final int receivedMinor;
  final int receivableMinor;
  final int openingPayableMinor;
  final int purchasedMinor;
  final int paidMinor;
  final int payableMinor;

  /// The two sides are shown apart; the net is only a hint and settles nothing.
  int get netMinor => receivableMinor - payableMinor;
}

/// The row returned by the money_summary function.
class MoneySummary {
  const MoneySummary({this.trackingStartOn, this.openingCashMinor, this.beforeMinor = 0, this.inMinor = 0, this.outMinor = 0, this.totalMinor = 0});

  factory MoneySummary.fromRow(Map<String, dynamic> row) {
    int amount(String column) => (row[column] as num?)?.toInt() ?? 0;
    return MoneySummary(
      trackingStartOn: row['tracking_start_on'] as String?,
      openingCashMinor: (row['opening_cash_minor'] as num?)?.toInt(),
      beforeMinor: amount('before_minor'),
      inMinor: amount('in_minor'),
      outMinor: amount('out_minor'),
      totalMinor: amount('total_minor'),
    );
  }

  final String? trackingStartOn;
  final int? openingCashMinor;
  final int beforeMinor;
  final int inMinor;
  final int outMinor;
  final int totalMinor;

  int get changeMinor => inMinor - outMinor;
}

/// Balance with the payments of the summary; null while the opening amount is not set.
int? moneyBalance(MoneySummary summary, int paymentsMinor) {
  final opening = summary.openingCashMinor;
  return opening == null ? null : opening + paymentsMinor;
}

/// An employee as the payment form and the debts list need it: the name and whether it is archived.
class EmployeeOption {
  const EmployeeOption({required this.id, required this.name, this.archivedAt});

  factory EmployeeOption.fromRow(Map<String, dynamic> row) {
    return EmployeeOption(id: row['id'] as String, name: row['name'] as String? ?? '', archivedAt: row['archived_at'] as String?);
  }

  final String id;
  final String name;
  final String? archivedAt;

  bool get isArchived => archivedAt != null;
}

/// One line of a debts list. A negative amount is an advance.
class DebtRow {
  const DebtRow({required this.id, required this.name, required this.amountMinor});

  final String id;
  final String name;
  final int amountMinor;
}

/// Debts first, largest on top; advances (negative amounts) after them. Zero balances are left out.
List<DebtRow> debtRows(Map<String, int> amounts, Map<String, String> names) {
  final rows = [
    for (final entry in amounts.entries)
      if (entry.value != 0 && names.containsKey(entry.key)) DebtRow(id: entry.key, name: names[entry.key]!, amountMinor: entry.value),
  ];
  rows.sort((left, right) => right.amountMinor.compareTo(left.amountMinor));
  return rows;
}

int debtTotal(Iterable<DebtRow> rows) {
  var total = 0;
  for (final row in rows) {
    total += row.amountMinor > 0 ? row.amountMinor : 0;
  }
  return total;
}

int advanceTotal(Iterable<DebtRow> rows) {
  var total = 0;
  for (final row in rows) {
    total += row.amountMinor < 0 ? -row.amountMinor : 0;
  }
  return total;
}

/// What is still owed for a purchase, without the payment being edited in the form.
int remainingToPay(Expense expense, Map<String, int> paidAmounts, {Payment? edited}) {
  final ownPart = edited != null && edited.expenseId == expense.id && !edited.needsReview ? edited.amountMinor : 0;
  return (expense.amountMinor ?? 0) - (paidAmounts[expense.id] ?? 0) + ownPart;
}

enum PaymentField { paymentDate, party, amount }

enum PaymentProblem { date, dateInFuture, dateBeforeStart, partyRequired, amount }

/// The checks of the payment form, in the order of the web form.
Map<PaymentField, PaymentProblem> paymentProblems({
  required String paymentDate,
  required String today,
  required String? startDate,
  required String? partyId,
  required int? amountMinor,
}) {
  final problems = <PaymentField, PaymentProblem>{};
  if (!isIsoDate(paymentDate)) {
    problems[PaymentField.paymentDate] = PaymentProblem.date;
  } else if (paymentDate.compareTo(today) > 0) {
    problems[PaymentField.paymentDate] = PaymentProblem.dateInFuture;
  } else if (startDate != null && paymentDate.compareTo(startDate) < 0) {
    problems[PaymentField.paymentDate] = PaymentProblem.dateBeforeStart;
  }
  if (partyId == null || partyId.isEmpty) {
    problems[PaymentField.party] = PaymentProblem.partyRequired;
  }
  if (amountMinor == null) {
    problems[PaymentField.amount] = PaymentProblem.amount;
  }
  return problems;
}

/// An empty opening amount is zero; null when the text is not an amount.
int? openingAmount(String text, int minorUnit) => text.trim().isEmpty ? 0 : parseSignedAmountInput(text, minorUnit);

enum ContactField { name, openingReceivable, openingPayable }

enum ContactProblem { required, tooLong, signedAmount }

Map<ContactField, ContactProblem> contactProblems({
  required String name,
  required String openingReceivableText,
  required String openingPayableText,
  required int minorUnit,
}) {
  final problems = <ContactField, ContactProblem>{};
  final trimmed = name.trim();
  if (trimmed.isEmpty) {
    problems[ContactField.name] = ContactProblem.required;
  } else if (trimmed.length > 120) {
    problems[ContactField.name] = ContactProblem.tooLong;
  }
  if (openingAmount(openingReceivableText, minorUnit) == null) {
    problems[ContactField.openingReceivable] = ContactProblem.signedAmount;
  }
  if (openingAmount(openingPayableText, minorUnit) == null) {
    problems[ContactField.openingPayable] = ContactProblem.signedAmount;
  }
  return problems;
}

/// The contacts list is searched by the name, the contact person and the phone.
bool matchesContactSearch(Contact contact, String search) {
  final needle = search.trim().toLowerCase();
  if (needle.isEmpty) {
    return true;
  }
  return [contact.name, contact.contactName, contact.phone].join(' ').toLowerCase().contains(needle);
}
