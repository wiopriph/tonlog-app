import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:tonlog/l10n/app_localizations_en.dart';
import 'package:tonlog/l10n/app_localizations_ru.dart';
import 'package:tonlog/logic/attachments.dart';
import 'package:tonlog/logic/expense_format.dart';
import 'package:tonlog/logic/expenses.dart';
import 'package:tonlog/logic/money.dart';

Expense expense(
  String id, {
  int? amount,
  String category = 'parts',
  String? equipmentId,
  String? repairId,
  double? liters,
  bool isPaidNow = true,
  bool needsReview = false,
}) {
  return Expense(
    id: id,
    expenseDate: '2026-11-10',
    description: id,
    category: category,
    amountMinor: amount,
    equipmentId: equipmentId,
    repairId: repairId,
    fuelLiters: liters,
    isPaidNow: isPaidNow,
    needsReview: needsReview,
  );
}

void main() {
  setUpAll(() => initializeDateFormatting());

  group('totals', () {
    test('EC-01: three expenses of one repair cost 3 700', () {
      final expenses = [
        expense('hose', amount: 120000, equipmentId: 'pc70', repairId: 'repair'),
        expense('oil', amount: 50000, equipmentId: 'pc70', repairId: 'repair'),
        expense('mechanic', amount: 200000, category: 'repair_service', equipmentId: 'pc70', repairId: 'repair'),
      ];
      expect(sumExpenses(expenses), 370000);
      expect(repairCosts(expenses), {'repair': 370000});
    });

    test('EC-04 - EC-06: shared and direct fuel give 4 600 and 150 liters', () {
      final expenses = [
        expense('bulk', amount: 300000, category: fuelCategory, liters: 100),
        expense('direct', amount: 160000, category: fuelCategory, equipmentId: 'pc70', liters: 50),
      ];
      expect(sumExpenses(expenses), 460000);
      expect(sumExpenses(expenses.where((item) => item.equipmentId == 'pc70')), 160000);
      expect(sumExpenses(expenses.where((item) => item.equipmentId == null)), 300000);
      expect(sumLiters(expenses), 150);
    });

    test('expenses to clarify stay out of the money and the liters', () {
      final expenses = [
        expense('known', amount: 100000, category: fuelCategory, liters: 30.5),
        expense('unclear', amount: 999900, category: fuelCategory, liters: 12.345, needsReview: true),
        expense('no amount', needsReview: true),
      ];
      expect(sumExpenses(expenses), 100000);
      expect(sumLiters(expenses), 30.5);
      expect(repairCosts([expense('unclear', amount: 500, repairId: 'repair', needsReview: true)]), {'repair': 0});
    });

    test('liters are summed in thousandths, without float drift', () {
      expect(sumLiters([expense('first', liters: 0.1), expense('second', liters: 0.2)]), 0.3);
    });

    test('the price of a liter is rounded to minor units', () {
      expect(pricePerLiterMinor(160000, 50), 3200);
      expect(pricePerLiterMinor(100000, 30.5), 3279);
      expect(pricePerLiterMinor(null, 50), isNull);
      expect(pricePerLiterMinor(160000, null), isNull);
    });
  });

  group('purchases on credit', () {
    final payments = [
      const ExpensePayment(expenseId: 'partly', amountMinor: 30000),
      const ExpensePayment(expenseId: 'partly', amountMinor: 20000),
      const ExpensePayment(expenseId: 'full', amountMinor: 100000),
      const ExpensePayment(expenseId: 'unclear', amountMinor: 100000, needsReview: true),
      const ExpensePayment(amountMinor: 70000),
    ];
    final paid = paidByExpense(payments);

    test('payments to clarify and payments without an expense do not count', () {
      expect(paid, {'partly': 50000, 'full': 100000});
    });

    test('the mark of a purchase', () {
      expect(paymentState(expense('now', amount: 100000), paid), isNull);
      expect(paymentState(expense('partly', amount: 100000, isPaidNow: false), paid), PaymentState.partlyPaid);
      expect(paymentState(expense('full', amount: 100000, isPaidNow: false), paid), PaymentState.paid);
      expect(paymentState(expense('unclear', amount: 100000, isPaidNow: false), paid), PaymentState.unpaid);
      expect(leftToPay(expense('partly', amount: 100000, isPaidNow: false), paid), 50000);
      expect(leftToPay(expense('full', amount: 90000, isPaidNow: false), paid), 0);
    });

    test('the "Not paid" filter drops purchases that later payments cover', () {
      final listed = stillUnpaid([
        expense('partly', amount: 100000, isPaidNow: false),
        expense('full', amount: 100000, isPaidNow: false),
        expense('unclear', amount: 100000, isPaidNow: false),
        expense('no amount', isPaidNow: false),
      ], paid);
      expect(listed.map((item) => item.id), ['partly', 'unclear', 'no amount']);
    });
  });

  group('expense form', () {
    Map<ExpenseField, ExpenseProblem> check({
      String expenseDate = '2026-11-10',
      String description = 'Hose',
      String amountText = '1200',
      String? category = 'parts',
      String litersText = '',
      String? contactId,
      bool isPaidNow = true,
      bool needsReview = false,
    }) {
      return expenseProblems(
        expenseDate: expenseDate,
        today: '2026-11-12',
        description: description,
        amountText: amountText,
        amountMinor: parseAmountInput(amountText, 2),
        category: category,
        litersText: litersText,
        liters: parseLitersInput(litersText),
        contactId: contactId,
        isPaidNow: isPaidNow,
        needsReview: needsReview,
      );
    }

    test('a filled expense has no problems', () {
      expect(check(), isEmpty);
    });

    test('the date is required and is not in the future', () {
      expect(check(expenseDate: ''), {ExpenseField.expenseDate: ExpenseProblem.date});
      expect(check(expenseDate: '2026-11-13'), {ExpenseField.expenseDate: ExpenseProblem.dateInFuture});
      expect(check(expenseDate: '2026-11-12'), isEmpty);
    });

    test('the amount may be empty only for an expense to clarify', () {
      expect(check(amountText: ''), {ExpenseField.amount: ExpenseProblem.amount});
      expect(check(amountText: '', needsReview: true), isEmpty);
      expect(check(amountText: 'abc', needsReview: true), {ExpenseField.amount: ExpenseProblem.amount});
      expect(check(amountText: '0'), {ExpenseField.amount: ExpenseProblem.amount});
    });

    test('fuel needs liters, except when it is to clarify', () {
      expect(check(category: fuelCategory), {ExpenseField.liters: ExpenseProblem.number});
      expect(check(category: fuelCategory, needsReview: true), isEmpty);
      expect(check(category: fuelCategory, litersText: '50'), isEmpty);
      expect(check(category: fuelCategory, litersText: '1.2345', needsReview: true), {ExpenseField.liters: ExpenseProblem.number});
      expect(check(litersText: 'abc'), isEmpty);
    });

    test('an unpaid purchase needs a contact', () {
      expect(check(isPaidNow: false), {ExpenseField.contactId: ExpenseProblem.contactRequiredForUnpaid});
      expect(check(isPaidNow: false, contactId: 'shop'), isEmpty);
    });

    test('the description and the category are required', () {
      expect(check(description: '  ', category: null), {ExpenseField.description: ExpenseProblem.required, ExpenseField.category: ExpenseProblem.required});
    });
  });

  group('repairs', () {
    const finished = Repair(id: 'finished', equipmentId: 'pc70', title: 'Hose', startedOn: '2026-11-10', completedOn: '2026-11-12');
    const open = Repair(id: 'open', equipmentId: 'pc70', title: 'Pump', startedOn: '2026-11-10');
    const oneDay = Repair(id: 'day', equipmentId: 'pc70', title: 'Belt', startedOn: '2026-11-10', completedOn: '2026-11-10');

    test('10 to 12 November is three days of repair', () {
      expect(repairDays(finished, '2026-12-01'), 3);
      expect(repairDays(oneDay, '2026-12-01'), 1);
    });

    test('an open repair counts to today', () {
      expect(repairDays(open, '2026-11-10'), 1);
      expect(repairDays(open, '2026-11-14'), 5);
    });

    test('the period text', () {
      final texts = AppLocalizationsEn();
      expect(formatRepairPeriod(texts, finished, '2026-12-01'), '10 Nov - 12 Nov 2026 · 3 days');
      expect(formatRepairPeriod(texts, oneDay, '2026-12-01'), '10 Nov 2026 · 1 day');
      expect(formatRepairPeriod(texts, open, '2026-11-14'), 'Since 10 Nov 2026 · 5 days');
      final russian = AppLocalizationsRu();
      expect(formatRepairPeriod(russian, finished, '2026-12-01'), endsWith('· 3 дня'));
      expect(formatRepairPeriod(russian, open, '2026-11-14'), endsWith('· 5 дней'));
    });

    test('the form checks', () {
      Map<RepairField, RepairProblem> check({String? equipmentId = 'pc70', String title = 'Hose', String startedOn = '2026-11-10', String completedOn = ''}) {
        return repairProblems(equipmentId: equipmentId, title: title, startedOn: startedOn, completedOn: completedOn, today: '2026-11-12');
      }

      expect(check(), isEmpty);
      expect(check(equipmentId: null, title: ' '), {RepairField.equipmentId: RepairProblem.required, RepairField.title: RepairProblem.required});
      expect(check(startedOn: '2026-11-13'), {RepairField.startedOn: RepairProblem.dateInFuture});
      expect(check(completedOn: '2026-11-09'), {RepairField.completedOn: RepairProblem.invalidRepairDates});
      expect(check(completedOn: '2026-11-13'), {RepairField.completedOn: RepairProblem.dateInFuture});
      expect(check(completedOn: '2026-11-10'), isEmpty);
    });
  });

  group('files', () {
    test('only photos and PDF are accepted, up to 10 MB', () {
      expect(attachmentProblem(fileName: 'receipt.JPG', sizeBytes: 500000), isNull);
      expect(attachmentProblem(fileName: 'scan.pdf', sizeBytes: maxAttachmentBytes), isNull);
      expect(attachmentProblem(fileName: 'scan.pdf', sizeBytes: maxAttachmentBytes + 1), AttachmentProblem.tooLarge);
      expect(attachmentProblem(fileName: 'table.xlsx', sizeBytes: 10), AttachmentProblem.badType);
      expect(attachmentProblem(fileName: 'photo.heic', sizeBytes: 10), AttachmentProblem.badType);
      expect(attachmentProblem(fileName: 'noextension', sizeBytes: 10), AttachmentProblem.badType);
    });

    test('the stored path keeps the file in the folder of the company and its record', () {
      expect(
        storagePathFor(companyId: 'company', parentId: 'expense', randomId: 'random', contentType: 'image/jpeg'),
        'company/expense/random.jpg',
      );
      expect(contentTypeOf('a.b.webp'), 'image/webp');
    });

    test('the stored name is cut to 200 characters and is never empty', () {
      expect(storedFileName('a' * 250, 'image/png').length, 200);
      expect(storedFileName('', 'application/pdf'), 'file.pdf');
    });

    test('a file belongs to one record', () {
      expect(const AttachmentParent.expense('id').column, 'expense_id');
      expect(const AttachmentParent.repair('id').column, 'repair_id');
      expect(const AttachmentParent.order('id').column, 'order_id');
    });
  });
}
