import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../logic/expenses.dart';
import '../logic/period.dart';
import 'account.dart';
import 'changes.dart';

/// The value of the machine filter that leaves only expenses without a machine.
const sharedExpenses = 'shared';

/// The period and the filters of the expense list. Other screens set them to open the list on their records.
class ExpenseFilters {
  const ExpenseFilters({
    this.mode = PeriodMode.week,
    this.anchor,
    this.equipmentId,
    this.category,
    this.repairId,
    this.contactId,
    this.isUnpaidOnly = false,
    this.isReviewOnly = false,
  });

  final PeriodMode mode;

  /// Any day of the shown period; null for the current one.
  final String? anchor;
  final String? equipmentId;
  final String? category;
  final String? repairId;
  final String? contactId;
  final bool isUnpaidOnly;
  final bool isReviewOnly;

  bool get hasFilters => equipmentId != null || category != null || repairId != null || contactId != null || isUnpaidOnly || isReviewOnly;

  Period period(String today) => Period(mode: mode, today: today, anchor: anchor);

  ExpenseFilters withPeriod(Period period) => _copy(mode: period.mode, anchor: () => period.isCurrent ? null : period.from);

  ExpenseFilters withEquipment(String? value) => _copy(equipmentId: () => value);

  ExpenseFilters withCategory(String? value) => _copy(category: () => value);

  ExpenseFilters withRepair(String? value) => _copy(repairId: () => value);

  ExpenseFilters withContact(String? value) => _copy(contactId: () => value);

  ExpenseFilters withUnpaidOnly(bool isOn) => _copy(isUnpaidOnly: isOn);

  ExpenseFilters withReviewOnly(bool isOn) => _copy(isReviewOnly: isOn);

  /// Clearing keeps the period, as in the web cabinet.
  ExpenseFilters cleared() => ExpenseFilters(mode: mode, anchor: anchor);

  ExpenseFilters _copy({
    PeriodMode? mode,
    String? Function()? anchor,
    String? Function()? equipmentId,
    String? Function()? category,
    String? Function()? repairId,
    String? Function()? contactId,
    bool? isUnpaidOnly,
    bool? isReviewOnly,
  }) {
    return ExpenseFilters(
      mode: mode ?? this.mode,
      anchor: anchor == null ? this.anchor : anchor(),
      equipmentId: equipmentId == null ? this.equipmentId : equipmentId(),
      category: category == null ? this.category : category(),
      repairId: repairId == null ? this.repairId : repairId(),
      contactId: contactId == null ? this.contactId : contactId(),
      isUnpaidOnly: isUnpaidOnly ?? this.isUnpaidOnly,
      isReviewOnly: isReviewOnly ?? this.isReviewOnly,
    );
  }
}

class ExpenseFiltersController extends Notifier<ExpenseFilters> {
  @override
  ExpenseFilters build() => const ExpenseFilters();

  void set(ExpenseFilters filters) => state = filters;
}

final expenseFiltersProvider = NotifierProvider<ExpenseFiltersController, ExpenseFilters>(ExpenseFiltersController.new);

typedef MachinePeriodCosts = ({List<Expense> expenses, int workDays});

final expensesDataProvider = Provider<ExpensesData>((ref) {
  return ExpensesData(ref.watch(supabaseProvider), onChanged: () => ref.read(dataChangesProvider.notifier).mark());
});

/// Expenses, repairs and contacts: the same requests as the web cabinet makes.
class ExpensesData {
  const ExpensesData(this._client, {required this.onChanged});

  final SupabaseClient _client;
  final void Function() onChanged;

  Future<List<Expense>> expenses(ExpenseFilters filters, {required String today}) async {
    var query = _client.from('expenses').select();
    // Expenses to clarify are listed for all dates: an old unclear one must not get lost.
    if (!filters.isReviewOnly) {
      final period = filters.period(today);
      query = query.gte('expense_date', period.from).lte('expense_date', period.to);
    }
    final equipmentId = filters.equipmentId;
    if (equipmentId == sharedExpenses) {
      query = query.isFilter('equipment_id', null);
    } else if (equipmentId != null) {
      query = query.eq('equipment_id', equipmentId);
    }
    if (filters.category != null) {
      query = query.eq('category', filters.category!);
    }
    if (filters.repairId != null) {
      query = query.eq('repair_id', filters.repairId!);
    }
    if (filters.contactId != null) {
      query = query.eq('contact_id', filters.contactId!);
    }
    if (filters.isUnpaidOnly) {
      query = query.eq('is_paid_now', false);
    }
    if (filters.isReviewOnly) {
      query = query.eq('needs_review', true);
    }
    final rows = await query.order('expense_date', ascending: false).order('created_at', ascending: false);
    return rows.map(Expense.fromRow).toList();
  }

  Future<Expense?> expense(String id) async {
    final row = await _client.from('expenses').select().eq('id', id).maybeSingle();
    return row == null ? null : Expense.fromRow(row);
  }

  /// A new expense gets the id chosen by the form, so a save that is sent twice creates one expense.
  Future<Expense> saveExpense(Map<String, dynamic> values, {String? id, String? draftId}) async {
    Map<String, dynamic> row;
    if (id != null) {
      row = await _client.from('expenses').update(values).eq('id', id).select().single();
    } else {
      try {
        row = await _client.from('expenses').insert({'id': ?draftId, ...values}).select().single();
      } on PostgrestException catch (error) {
        // Duplicate key: the first request already saved this expense.
        if (error.code != '23505' || draftId == null) {
          rethrow;
        }
        row = await _client.from('expenses').select().eq('id', draftId).single();
      }
    }
    onChanged();
    return Expense.fromRow(row);
  }

  Future<void> deleteExpense(String id) async {
    await _client.from('expenses').delete().eq('id', id);
    onChanged();
  }

  /// Amounts already paid for purchases that were not paid at once.
  Future<Map<String, int>> paidAmounts(Iterable<Expense> expenses) async {
    final unpaidIds = [
      for (final expense in expenses)
        if (!expense.isPaidNow) expense.id,
    ];
    if (unpaidIds.isEmpty) {
      return const {};
    }
    final rows = await _client.from('payments').select('expense_id, amount_minor, needs_review').inFilter('expense_id', unpaidIds).eq('is_auto', false);
    return paidByExpense(rows.map(ExpensePayment.fromRow));
  }

  /// Manual payments of one purchase on credit, the newest first.
  Future<List<ExpensePayment>> expensePayments(String expenseId) async {
    final rows = await _client.from('payments').select().eq('expense_id', expenseId).eq('is_auto', false).order('payment_date', ascending: false);
    return rows.map(ExpensePayment.fromRow).toList();
  }

  /// How many files each expense has, to show the mark in the list.
  Future<Map<String, int>> attachmentCounts(Iterable<Expense> expenses) async {
    final ids = [for (final expense in expenses) expense.id];
    if (ids.isEmpty) {
      return const {};
    }
    final rows = await _client.from('attachments').select('expense_id').inFilter('expense_id', ids);
    final counts = <String, int>{};
    for (final row in rows) {
      final expenseId = row['expense_id'] as String?;
      if (expenseId != null) {
        counts[expenseId] = (counts[expenseId] ?? 0) + 1;
      }
    }
    return counts;
  }

  Future<List<Repair>> repairs() async {
    final rows = await _client.from('repairs').select().order('started_on', ascending: false).order('created_at', ascending: false);
    return rows.map(Repair.fromRow).toList();
  }

  Future<List<Repair>> machineRepairs(String equipmentId) async {
    final rows = await _client.from('repairs').select().eq('equipment_id', equipmentId).order('started_on', ascending: false);
    return rows.map(Repair.fromRow).toList();
  }

  Future<Repair?> repair(String id) async {
    final row = await _client.from('repairs').select().eq('id', id).maybeSingle();
    return row == null ? null : Repair.fromRow(row);
  }

  Future<Repair> saveRepair(Map<String, dynamic> values, {String? id}) async {
    final request = id == null ? _client.from('repairs').insert(values) : _client.from('repairs').update(values).eq('id', id);
    final saved = Repair.fromRow(await request.select().single());
    onChanged();
    return saved;
  }

  Future<void> deleteRepair(String id) async {
    await _client.from('repairs').delete().eq('id', id);
    onChanged();
  }

  Future<List<Expense>> repairExpenses(String repairId) async {
    final rows = await _client.from('expenses').select().eq('repair_id', repairId).order('expense_date', ascending: false).order('created_at', ascending: false);
    return rows.map(Expense.fromRow).toList();
  }

  /// The cost of every repair: the sum of its expenses, without the ones to clarify.
  Future<Map<String, int>> allRepairCosts() async {
    final rows = await _client.from('expenses').select().not('repair_id', 'is', null);
    return repairCosts(rows.map(Expense.fromRow));
  }

  Future<List<Contact>> contacts() async {
    final rows = await _client.from('contacts').select().order('name', ascending: true);
    return rows.map(Contact.fromRow).toList();
  }

  Future<Contact> createContact(String name) async {
    final saved = Contact.fromRow(await _client.from('contacts').insert({'name': name}).select().single());
    onChanged();
    return saved;
  }

  /// Expenses of a machine in a period and the number of days it worked, without entries to clarify.
  Future<MachinePeriodCosts> machinePeriod(String equipmentId, Period period) async {
    final (expenseRows, workRows) = await (
      _client.from('expenses').select().eq('equipment_id', equipmentId).gte('expense_date', period.from).lte('expense_date', period.to),
      _client.from('work_entries').select('work_date').eq('equipment_id', equipmentId).eq('needs_review', false).gte('work_date', period.from).lte('work_date', period.to),
    ).wait;
    final days = {for (final row in workRows) row['work_date'] as String};
    return (expenses: expenseRows.map(Expense.fromRow).toList(), workDays: days.length);
  }
}
