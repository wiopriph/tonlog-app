import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:tonlog/l10n/app_localizations_en.dart';
import 'package:tonlog/logic/expenses.dart';
import 'package:tonlog/logic/payment_format.dart';
import 'package:tonlog/logic/payments.dart';

Payment _payment({String direction = paymentOut, int amountMinor = 100000, String? contactId, String? employeeId, String? expenseId, bool isAuto = false, bool needsReview = false, String description = '', String reference = ''}) {
  return Payment(
    id: 'p1',
    paymentDate: '2026-12-08',
    direction: direction,
    amountMinor: amountMinor,
    contactId: contactId,
    employeeId: employeeId,
    expenseId: expenseId,
    isAuto: isAuto,
    needsReview: needsReview,
    description: description,
    reference: reference,
  );
}

void main() {
  setUpAll(() => initializeDateFormatting());

  group('money balance', () {
    test('PM-07: without the opening amount the balance is unknown, not zero', () {
      const summary = MoneySummary(inMinor: 2000000, outMinor: 300000, totalMinor: 1700000);
      expect(moneyBalance(summary, summary.totalMinor), isNull);
      expect(summary.changeMinor, 1700000);
    });

    test('PM-07: with the opening amount 40 000 the balance is 57 000', () {
      const summary = MoneySummary(openingCashMinor: 4000000, beforeMinor: 500000, inMinor: 1500000, outMinor: 300000, totalMinor: 1700000);
      expect(moneyBalance(summary, summary.totalMinor), 5700000);
      expect(moneyBalance(summary, summary.beforeMinor), 4500000);
    });

    test('the summary row is read with missing numbers as zero', () {
      final summary = MoneySummary.fromRow({'tracking_start_on': '2026-11-01', 'opening_cash_minor': null, 'in_minor': 500, 'out_minor': null});
      expect(summary.trackingStartOn, '2026-11-01');
      expect(summary.openingCashMinor, isNull);
      expect(summary.inMinor, 500);
      expect(summary.outMinor, 0);
    });
  });

  group('contact balance', () {
    test('both sides stay apart and the net is their difference', () {
      const balance = ContactBalance(contactId: 'c1', receivableMinor: 1200000, payableMinor: 500000);
      expect(balance.netMinor, 700000);
    });

    test('the view row is read by its column names', () {
      final balance = ContactBalance.fromRow({
        'contact_id': 'c1',
        'opening_receivable_minor': 100,
        'charged_minor': 5000000,
        'received_minor': 2000000,
        'receivable_minor': 3000100,
        'opening_payable_minor': 0,
        'purchased_minor': 800000,
        'paid_minor': 300000,
        'payable_minor': 500000,
      });
      expect(balance.receivableMinor, 3000100);
      expect(balance.payableMinor, 500000);
      expect(balance.purchasedMinor, 800000);
    });
  });

  group('debts lists', () {
    const names = {'a': 'Villa Lamai', 'b': 'Samui Parts', 'c': 'PTT Station', 'd': 'Hidden'};

    test('debts go first, largest on top, advances after them, zero is left out', () {
      final rows = debtRows({'a': 300000, 'b': -100000, 'c': 1200000, 'd': 0}, names);
      expect(rows.map((row) => row.id), ['c', 'a', 'b']);
    });

    test('a balance without a known name is left out', () {
      expect(debtRows({'x': 500}, names), isEmpty);
    });

    test('the total counts debts only, advances are summed apart', () {
      final rows = debtRows({'a': 300000, 'b': -100000, 'c': 1200000}, names);
      expect(debtTotal(rows), 1500000);
      expect(advanceTotal(rows), 100000);
    });
  });

  group('left to pay for a purchase', () {
    const purchase = Expense(id: 'e1', expenseDate: '2026-12-05', description: 'Mechanic work', category: 'repair_service', amountMinor: 800000, isPaidNow: false);

    test('PM-04: purchase 8 000 with payments 3 000 and 2 000 leaves 3 000', () {
      expect(remainingToPay(purchase, {'e1': 500000}), 300000);
    });

    test('the payment being edited does not count against itself', () {
      final edited = _payment(amountMinor: 200000, expenseId: 'e1');
      expect(remainingToPay(purchase, {'e1': 500000}, edited: edited), 500000);
    });

    test('an edited payment to clarify was never counted', () {
      final edited = _payment(amountMinor: 200000, expenseId: 'e1', needsReview: true);
      expect(remainingToPay(purchase, {'e1': 300000}, edited: edited), 500000);
    });
  });

  group('payment form checks', () {
    Map<PaymentField, PaymentProblem> check({String date = '2026-12-10', String? start, String? party = 'c1', int? amount = 100}) {
      return paymentProblems(paymentDate: date, today: '2026-12-13', startDate: start, partyId: party, amountMinor: amount);
    }

    test('a full payment has no problems', () {
      expect(check(), isEmpty);
    });

    test('the date is not later than today', () {
      expect(check(date: '2026-12-14')[PaymentField.paymentDate], PaymentProblem.dateInFuture);
    });

    test('the date is not earlier than the start of tracking', () {
      expect(check(date: '2026-10-31', start: '2026-11-01')[PaymentField.paymentDate], PaymentProblem.dateBeforeStart);
      expect(check(date: '2026-11-01', start: '2026-11-01'), isEmpty);
    });

    test('a broken date is reported as a date to choose', () {
      expect(check(date: '')[PaymentField.paymentDate], PaymentProblem.date);
    });

    test('the party and the amount are required', () {
      final problems = check(party: null, amount: null);
      expect(problems[PaymentField.party], PaymentProblem.partyRequired);
      expect(problems[PaymentField.amount], PaymentProblem.amount);
    });
  });

  group('contact form checks', () {
    Map<ContactField, ContactProblem> check({String name = 'Samui Parts', String receivable = '', String payable = ''}) {
      return contactProblems(name: name, openingReceivableText: receivable, openingPayableText: payable, minorUnit: 2);
    }

    test('PM-08: an empty old debt is zero, a negative one is an advance', () {
      expect(openingAmount('', 2), 0);
      expect(openingAmount('  ', 2), 0);
      expect(openingAmount('-1,500', 2), -150000);
      expect(openingAmount('1500.50', 2), 150050);
      expect(openingAmount('abc', 2), isNull);
    });

    test('the name is required and not longer than 120', () {
      expect(check(name: '  ')[ContactField.name], ContactProblem.required);
      expect(check(name: 'x' * 121)[ContactField.name], ContactProblem.tooLong);
      expect(check(name: 'x' * 120), isEmpty);
    });

    test('old debts must be amounts', () {
      final problems = check(receivable: '12x', payable: '1.234');
      expect(problems[ContactField.openingReceivable], ContactProblem.signedAmount);
      expect(problems[ContactField.openingPayable], ContactProblem.signedAmount);
      expect(check(receivable: '-500', payable: '0'), isEmpty);
    });

    test('the list is searched by the name, the person and the phone', () {
      const contact = Contact(id: 'c1', name: 'Samui Parts', contactName: 'Khun Ek', phone: '081 234 5678');
      expect(matchesContactSearch(contact, ''), isTrue);
      expect(matchesContactSearch(contact, ' samui '), isTrue);
      expect(matchesContactSearch(contact, 'ek'), isTrue);
      expect(matchesContactSearch(contact, '234'), isTrue);
      expect(matchesContactSearch(contact, 'lamai'), isFalse);
    });
  });

  group('payment row text', () {
    final texts = AppLocalizationsEn();

    test('the title is the party, then the purchase, then "No contact"', () {
      expect(paymentTitle(texts, _payment(contactId: 'c1'), partyName: 'Samui Parts', expenseText: 'Hose'), 'Samui Parts');
      expect(paymentTitle(texts, _payment(expenseId: 'e1'), expenseText: 'Hose'), 'Hose');
      expect(paymentTitle(texts, _payment()), 'No contact');
    });

    test('on a contact card the title is the direction', () {
      expect(paymentTitle(texts, _payment(contactId: 'c1'), partyName: 'Samui Parts', isPartyHidden: true), 'Paid');
      expect(paymentTitle(texts, _payment(direction: paymentIn, contactId: 'c1'), isPartyHidden: true), 'Received');
    });

    test('the details name the purchase only when the title is the party', () {
      final withParty = _payment(contactId: 'c1', expenseId: 'e1', description: 'cash', reference: 'TR-1');
      expect(paymentDetails(texts, 'en', withParty, expenseText: 'Hose'), '8 Dec · Hose · cash · TR-1');
      final auto = _payment(expenseId: 'e1', isAuto: true);
      expect(paymentDetails(texts, 'en', auto, expenseText: 'Diesel'), '8 Dec · Paid with the expense');
    });

    test('a change of money carries its sign', () {
      String format(int amountMinor) => '${amountMinor ~/ 100}';
      expect(signedAmount(format, 1700000), '+17000');
      expect(signedAmount(format, -50000), '-500');
      expect(signedAmount(format, 0), '0');
    });
  });
}
