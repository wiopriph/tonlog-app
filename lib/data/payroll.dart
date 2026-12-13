import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../logic/dates.dart';
import '../logic/payments.dart';
import '../logic/payroll.dart';
import 'account.dart';
import 'changes.dart';

final payrollDataProvider = Provider<PayrollData>((ref) {
  return PayrollData(ref.watch(supabaseProvider), onChanged: () => ref.read(dataChangesProvider.notifier).mark());
});

/// Employees and the timesheet: the same requests as the web cabinet makes.
class PayrollData {
  const PayrollData(this._client, {required this.onChanged});

  final SupabaseClient _client;
  final void Function() onChanged;

  Future<List<Employee>> employees() async {
    final rows = await _client.from('employees').select().order('name', ascending: true);
    return rows.map(Employee.fromRow).toList();
  }

  Future<Employee?> employee(String id) async {
    final row = await _client.from('employees').select().eq('id', id).maybeSingle();
    return row == null ? null : Employee.fromRow(row);
  }

  Future<Employee> saveEmployee(Map<String, dynamic> values, {String? id}) async {
    final request = id == null ? _client.from('employees').insert(values) : _client.from('employees').update(values).eq('id', id);
    final saved = Employee.fromRow(await request.select().single());
    onChanged();
    return saved;
  }

  Future<Employee> setEmployeeArchived(String id, {required bool shouldArchive}) async {
    final row = await _client
        .from('employees')
        .update({'archived_at': shouldArchive ? DateTime.now().toUtc().toIso8601String() : null})
        .eq('id', id)
        .select()
        .single();
    onChanged();
    return Employee.fromRow(row);
  }

  Future<List<EmployeeBalance>> balances() async {
    final rows = await _client.from('employee_balances').select();
    return [
      for (final row in rows)
        if (row['employee_id'] != null) EmployeeBalance.fromRow(row),
    ];
  }

  Future<EmployeeBalance?> balance(String employeeId) async {
    final row = await _client.from('employee_balances').select().eq('employee_id', employeeId).maybeSingle();
    return row == null ? null : EmployeeBalance.fromRow(row);
  }

  Future<List<TimesheetDay>> weekDays(String monday) async {
    final rows = await _client.from('timesheet_days').select().gte('work_date', monday).lte('work_date', addDays(monday, 6));
    return rows.map(TimesheetDay.fromRow).toList();
  }

  /// Days of one employee in a month, the newest first.
  Future<List<TimesheetDay>> monthDays(String employeeId, String monthFrom) async {
    final rows = await _client
        .from('timesheet_days')
        .select()
        .eq('employee_id', employeeId)
        .gte('work_date', monthFrom)
        .lte('work_date', monthEnd(monthFrom))
        .order('work_date', ascending: false);
    return rows.map(TimesheetDay.fromRow).toList();
  }

  /// Saves one day. A day that was saved a moment ago (a double tap or the other partner) is updated instead.
  Future<void> saveDay(Map<String, dynamic> values, {required String employeeId, required String workDate, String? id}) async {
    var existingId = id;
    if (existingId == null) {
      try {
        await _client.from('timesheet_days').insert({'employee_id': employeeId, 'work_date': workDate, ...values});
        onChanged();
        return;
      } on PostgrestException catch (error) {
        if (error.code != '23505') {
          rethrow;
        }
        final row = await _client.from('timesheet_days').select('id').eq('employee_id', employeeId).eq('work_date', workDate).maybeSingle();
        existingId = row?['id'] as String?;
        if (existingId == null) {
          rethrow;
        }
      }
    }
    await _client.from('timesheet_days').update(values).eq('id', existingId).select().single();
    onChanged();
  }

  /// Clearing returns the day to its proposal.
  Future<void> clearDay(String id) async {
    await _client.from('timesheet_days').delete().eq('id', id);
    onChanged();
  }

  /// Confirms every marked day and every Monday to Saturday proposal up to today. Returns how many days.
  Future<int> confirmWeek(String monday) async {
    final count = await _client.rpc('confirm_timesheet_week', params: {'p_week_start': monday});
    onChanged();
    return (count as num?)?.toInt() ?? 0;
  }

  Future<List<Payment>> employeePayments(String employeeId, {required String? startDate}) async {
    var query = _client.from('payments').select().eq('employee_id', employeeId);
    // Payments before the start of tracking are already inside the opening amount.
    if (startDate != null) {
      query = query.gte('payment_date', startDate);
    }
    final rows = await query.order('payment_date', ascending: false).order('created_at', ascending: false);
    return rows.map(Payment.fromRow).toList();
  }
}
