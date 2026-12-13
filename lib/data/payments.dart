import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../logic/expenses.dart';
import '../logic/payments.dart';
import '../logic/period.dart';
import 'account.dart';
import 'changes.dart';

/// The period and the filters of the payments list. The payment form moves the period to the saved payment.
class MoneyFilters {
  const MoneyFilters({this.mode = PeriodMode.week, this.anchor, this.contactId, this.direction, this.isReviewOnly = false});

  final PeriodMode mode;

  /// Any day of the shown period; null for the current one.
  final String? anchor;
  final String? contactId;
  final String? direction;
  final bool isReviewOnly;

  bool get hasFilters => contactId != null || direction != null || isReviewOnly;

  Period period(String today) => Period(mode: mode, today: today, anchor: anchor);

  MoneyFilters withPeriod(Period period) {
    return MoneyFilters(mode: period.mode, anchor: period.isCurrent ? null : period.from, contactId: contactId, direction: direction, isReviewOnly: isReviewOnly);
  }

  MoneyFilters withContact(String? value) => MoneyFilters(mode: mode, anchor: anchor, contactId: value, direction: direction, isReviewOnly: isReviewOnly);

  MoneyFilters withDirection(String? value) => MoneyFilters(mode: mode, anchor: anchor, contactId: contactId, direction: value, isReviewOnly: isReviewOnly);

  MoneyFilters withReviewOnly(bool isOn) => MoneyFilters(mode: mode, anchor: anchor, contactId: contactId, direction: direction, isReviewOnly: isOn);

  /// Clearing keeps the period, as in the web cabinet.
  MoneyFilters cleared() => MoneyFilters(mode: mode, anchor: anchor);
}

class MoneyFiltersController extends Notifier<MoneyFilters> {
  @override
  MoneyFilters build() => const MoneyFilters();

  void set(MoneyFilters filters) => state = filters;
}

final moneyFiltersProvider = NotifierProvider<MoneyFiltersController, MoneyFilters>(MoneyFiltersController.new);

final paymentsDataProvider = Provider<PaymentsData>((ref) {
  return PaymentsData(ref.watch(supabaseProvider), onChanged: () => ref.read(dataChangesProvider.notifier).mark());
});

/// Payments, debts and contact cards: the same requests as the web cabinet makes.
class PaymentsData {
  const PaymentsData(this._client, {required this.onChanged});

  final SupabaseClient _client;
  final void Function() onChanged;

  Future<MoneySummary> summary(Period period) async {
    final row = await _client.rpc('money_summary', params: {'p_from': period.from, 'p_to': period.to}).single();
    return MoneySummary.fromRow(row);
  }

  Future<List<Payment>> payments(MoneyFilters filters, {required String today, required String? startDate}) async {
    var query = _client.from('payments').select();
    // Payments before the start of tracking came with old expenses and are not money of this ledger.
    if (startDate != null) {
      query = query.gte('payment_date', startDate);
    }
    if (filters.isReviewOnly) {
      // Listed for all dates; a payment that came with an expense is clarified in that expense.
      query = query.eq('needs_review', true).eq('is_auto', false);
    } else {
      final period = filters.period(today);
      query = query.gte('payment_date', period.from).lte('payment_date', period.to);
    }
    if (filters.contactId != null) {
      query = query.eq('contact_id', filters.contactId!);
    }
    if (filters.direction == paymentIn || filters.direction == paymentOut) {
      query = query.eq('direction', filters.direction!);
    }
    final rows = await query.order('payment_date', ascending: false).order('created_at', ascending: false);
    return rows.map(Payment.fromRow).toList();
  }

  /// The text of the purchases the payments point to: it names a payment that came with an expense.
  Future<Map<String, String>> expenseDescriptions(Iterable<Payment> payments) async {
    final expenseIds = {
      for (final payment in payments) ?payment.expenseId,
    }.toList();
    if (expenseIds.isEmpty) {
      return const {};
    }
    final rows = await _client.from('expenses').select('id, description').inFilter('id', expenseIds);
    return {for (final row in rows) row['id'] as String: row['description'] as String? ?? ''};
  }

  Future<Payment?> payment(String id) async {
    final row = await _client.from('payments').select().eq('id', id).maybeSingle();
    return row == null ? null : Payment.fromRow(row);
  }

  /// A new payment gets the id chosen by the form, so a save that is sent twice creates one payment.
  Future<Payment> savePayment(Map<String, dynamic> values, {String? id, String? draftId}) async {
    Map<String, dynamic> row;
    if (id != null) {
      row = await _client.from('payments').update(values).eq('id', id).select().single();
    } else {
      try {
        row = await _client.from('payments').insert({'id': ?draftId, ...values}).select().single();
      } on PostgrestException catch (error) {
        // Duplicate key: the first request already saved this payment.
        if (error.code != '23505' || draftId == null) {
          rethrow;
        }
        row = await _client.from('payments').select().eq('id', draftId).single();
      }
    }
    onChanged();
    return Payment.fromRow(row);
  }

  Future<void> deletePayment(String id) async {
    await _client.from('payments').delete().eq('id', id);
    onChanged();
  }

  /// Manual payments of one purchase on credit, the newest first.
  Future<List<Payment>> expensePayments(String expenseId) async {
    final rows = await _client
        .from('payments')
        .select()
        .eq('expense_id', expenseId)
        .eq('is_auto', false)
        .order('payment_date', ascending: false)
        .order('created_at', ascending: false);
    return rows.map(Payment.fromRow).toList();
  }

  /// Debts of every contact today, or as they stood at the end of the given day.
  Future<List<ContactBalance>> contactBalances({String? on}) async {
    final List<dynamic> rows = on == null ? await _client.from('contact_balances').select() : await _client.rpc('contact_balances_on', params: {'p_on': on});
    return [for (final row in rows) ContactBalance.fromRow(row as Map<String, dynamic>)];
  }

  Future<ContactBalance?> contactBalance(String contactId) async {
    final row = await _client.from('contact_balances').select().eq('contact_id', contactId).maybeSingle();
    return row == null ? null : ContactBalance.fromRow(row);
  }

  /// What the company owes each employee; a negative amount is an advance.
  Future<Map<String, int>> employeeBalances({String? on}) async {
    final List<dynamic> rows = on == null ? await _client.from('employee_balances').select() : await _client.rpc('employee_balances_on', params: {'p_on': on});
    return {
      for (final row in rows)
        if (row['employee_id'] != null) row['employee_id'] as String: (row['balance_minor'] as num?)?.toInt() ?? 0,
    };
  }

  Future<List<EmployeeOption>> employees() async {
    final rows = await _client.from('employees').select().order('name', ascending: true);
    return rows.map(EmployeeOption.fromRow).toList();
  }

  /// What the client still owes for each order.
  Future<Map<String, int>> orderDebts() async {
    final rows = await _client.from('order_balances').select('order_id, balance_minor');
    return {for (final row in rows) row['order_id'] as String: (row['balance_minor'] as num?)?.toInt() ?? 0};
  }

  /// Purchases on credit, the newest first: a payment can be linked to one of them.
  Future<List<Expense>> unpaidExpenses() async {
    final rows = await _client.from('expenses').select().eq('is_paid_now', false).order('expense_date', ascending: false);
    return rows.map(Expense.fromRow).toList();
  }

  /// What is already paid for every purchase on credit.
  Future<Map<String, int>> paidAmounts() async {
    final rows = await _client.from('payments').select('expense_id, amount_minor, needs_review').eq('is_auto', false).not('expense_id', 'is', null);
    return paidByExpense(rows.map(ExpensePayment.fromRow));
  }

  Future<Contact?> contact(String id) async {
    final row = await _client.from('contacts').select().eq('id', id).maybeSingle();
    return row == null ? null : Contact.fromRow(row);
  }

  Future<Contact> saveContact(Map<String, dynamic> values, {String? id}) async {
    final request = id == null ? _client.from('contacts').insert(values) : _client.from('contacts').update(values).eq('id', id);
    final saved = Contact.fromRow(await request.select().single());
    onChanged();
    return saved;
  }

  Future<Contact> setContactArchived(String id, {required bool shouldArchive}) async {
    final row = await _client
        .from('contacts')
        .update({'archived_at': shouldArchive ? DateTime.now().toUtc().toIso8601String() : null})
        .eq('id', id)
        .select()
        .single();
    onChanged();
    return Contact.fromRow(row);
  }

  /// Contacts the company bought from and contacts with orders, for the filter of the contacts list.
  Future<({Set<String> suppliers, Set<String> clients})> contactRoles() async {
    final (expenseRows, orderRows) = await (
      _client.from('expenses').select('contact_id').not('contact_id', 'is', null),
      _client.from('orders').select('contact_id'),
    ).wait;
    return (
      suppliers: {for (final row in expenseRows) ?row['contact_id'] as String?},
      clients: {for (final row in orderRows) ?row['contact_id'] as String?},
    );
  }

  Future<List<Expense>> contactPurchases(String contactId) async {
    final rows = await _client.from('expenses').select().eq('contact_id', contactId).order('expense_date', ascending: false).order('created_at', ascending: false);
    return rows.map(Expense.fromRow).toList();
  }

  Future<List<Payment>> contactPayments(String contactId, {required String? startDate}) async {
    var query = _client.from('payments').select().eq('contact_id', contactId);
    // Payments before the start of tracking are already inside the opening amounts.
    if (startDate != null) {
      query = query.gte('payment_date', startDate);
    }
    final rows = await query.order('payment_date', ascending: false).order('created_at', ascending: false);
    return rows.map(Payment.fromRow).toList();
  }
}
