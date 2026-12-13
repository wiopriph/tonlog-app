import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../logic/dates.dart';
import '../logic/equipment.dart';
import '../logic/orders.dart';
import '../logic/payments.dart';
import '../logic/period.dart';
import 'account.dart';
import 'changes.dart';

/// The value of the machine filter that leaves only charges without a machine.
const chargesWithoutMachine = 'none';

/// The period and the filters of the charge list.
class ChargeFilters {
  const ChargeFilters({this.mode = PeriodMode.week, this.anchor, this.equipmentId, this.contactId, this.isReviewOnly = false});

  final PeriodMode mode;

  /// Any day of the shown period; null for the current one.
  final String? anchor;
  final String? equipmentId;
  final String? contactId;
  final bool isReviewOnly;

  bool get hasFilters => equipmentId != null || contactId != null || isReviewOnly;

  Period period(String today) => Period(mode: mode, today: today, anchor: anchor);

  ChargeFilters withPeriod(Period period) {
    return ChargeFilters(mode: period.mode, anchor: period.isCurrent ? null : period.from, equipmentId: equipmentId, contactId: contactId, isReviewOnly: isReviewOnly);
  }

  ChargeFilters withEquipment(String? value) => ChargeFilters(mode: mode, anchor: anchor, equipmentId: value, contactId: contactId, isReviewOnly: isReviewOnly);

  ChargeFilters withContact(String? value) => ChargeFilters(mode: mode, anchor: anchor, equipmentId: equipmentId, contactId: value, isReviewOnly: isReviewOnly);

  ChargeFilters withReviewOnly(bool isOn) => ChargeFilters(mode: mode, anchor: anchor, equipmentId: equipmentId, contactId: contactId, isReviewOnly: isOn);

  /// Clearing keeps the period, as in the web cabinet.
  ChargeFilters cleared() => ChargeFilters(mode: mode, anchor: anchor);
}

class ChargeFiltersController extends Notifier<ChargeFilters> {
  @override
  ChargeFilters build() => const ChargeFilters();

  void set(ChargeFilters filters) => state = filters;
}

final chargeFiltersProvider = NotifierProvider<ChargeFiltersController, ChargeFilters>(ChargeFiltersController.new);

final ordersDataProvider = Provider<OrdersData>((ref) {
  return OrdersData(ref.watch(supabaseProvider), onChanged: () => ref.read(dataChangesProvider.notifier).mark());
});

/// Orders and charges: the same requests as the web cabinet makes.
class OrdersData {
  const OrdersData(this._client, {required this.onChanged});

  final SupabaseClient _client;
  final void Function() onChanged;

  Future<List<Order>> orders({String? contactId}) async {
    var query = _client.from('orders').select();
    if (contactId != null) {
      query = query.eq('contact_id', contactId);
    }
    final rows = await query.order('created_at', ascending: false);
    return rows.map(Order.fromRow).toList();
  }

  Future<Order?> order(String id) async {
    final row = await _client.from('orders').select().eq('id', id).maybeSingle();
    return row == null ? null : Order.fromRow(row);
  }

  Future<Order> saveOrder(Map<String, dynamic> values, {String? id}) async {
    final request = id == null ? _client.from('orders').insert(values) : _client.from('orders').update(values).eq('id', id);
    final saved = Order.fromRow(await request.select().single());
    onChanged();
    return saved;
  }

  /// Replaces the rates by machine of an order as a whole.
  Future<List<OrderRate>> setRates(String orderId, List<Map<String, dynamic>> rates) async {
    final rows = await _client.rpc('set_order_rates', params: {'p_order_id': orderId, 'p_rates': rates});
    onChanged();
    return _rows(rows).map(OrderRate.fromRow).toList();
  }

  Future<Order> setStatus(String id, String status) async {
    final saved = Order.fromRow(await _client.from('orders').update({'status': status}).eq('id', id).select().single());
    onChanged();
    return saved;
  }

  Future<void> deleteOrder(String id) async {
    await _client.from('orders').delete().eq('id', id);
    onChanged();
  }

  Future<Map<String, OrderBalance>> balances({String? contactId}) async {
    var query = _client.from('order_balances').select();
    if (contactId != null) {
      query = query.eq('contact_id', contactId);
    }
    final rows = await query;
    return {
      for (final row in rows)
        if (row['order_id'] != null) row['order_id'] as String: OrderBalance.fromRow(row),
    };
  }

  Future<OrderBalance?> balance(String orderId) async {
    final row = await _client.from('order_balances').select().eq('order_id', orderId).maybeSingle();
    return row == null ? null : OrderBalance.fromRow(row);
  }

  /// Rates by machine: of one order in the order they were added, or of every order.
  Future<List<OrderRate>> rates({String? orderId}) async {
    final rows = orderId == null
        ? await _client.from('order_rates').select()
        : await _client.from('order_rates').select().eq('order_id', orderId).order('created_at', ascending: true);
    return rows.map(OrderRate.fromRow).toList();
  }

  Future<List<WorkEntry>> orderEntries(String orderId) async {
    final rows = await _client
        .from('work_entries')
        .select()
        .eq('order_id', orderId)
        .order('work_date', ascending: false)
        .order('created_at', ascending: false);
    return rows.map(WorkEntry.fromRow).toList();
  }

  /// Clarified work of the order that is in no charge yet, the oldest first.
  Future<List<WorkEntry>> unchargedOrderEntries(String orderId) async {
    final rows = await _client
        .from('work_entries')
        .select()
        .eq('order_id', orderId)
        .isFilter('charge_id', null)
        .eq('needs_review', false)
        .order('work_date', ascending: true);
    return rows.map(WorkEntry.fromRow).toList();
  }

  Future<List<WorkEntry>> machineEntries(String equipmentId, {required String from, required String to}) async {
    final rows = await _client
        .from('work_entries')
        .select()
        .eq('equipment_id', equipmentId)
        .gte('work_date', from)
        .lte('work_date', to)
        .order('work_date', ascending: true)
        .order('created_at', ascending: true);
    return rows.map(WorkEntry.fromRow).toList();
  }

  /// Work of the week that is in no charge yet, entries to clarify included.
  Future<List<WorkEntry>> weekUncharged(String monday) async {
    final rows = await _client
        .from('work_entries')
        .select()
        .isFilter('charge_id', null)
        .gte('work_date', monday)
        .lte('work_date', addDays(monday, 6))
        .order('work_date', ascending: true)
        .order('created_at', ascending: true);
    return rows.map(WorkEntry.fromRow).toList();
  }

  Future<void> assignOrder(String entryId, String orderId) async {
    await _client.from('work_entries').update({'order_id': orderId}).eq('id', entryId);
    onChanged();
  }

  Future<List<Charge>> charges(ChargeFilters filters, {required String today}) async {
    var query = _client.from('charges').select();
    // Charges to clarify are listed for all dates: an old unclear one must not get lost.
    if (filters.isReviewOnly) {
      query = query.eq('needs_review', true);
    } else {
      final period = filters.period(today);
      query = query.gte('charge_date', period.from).lte('charge_date', period.to);
    }
    final equipmentId = filters.equipmentId;
    if (equipmentId == chargesWithoutMachine) {
      query = query.isFilter('equipment_id', null);
    } else if (equipmentId != null) {
      query = query.eq('equipment_id', equipmentId);
    }
    if (filters.contactId != null) {
      query = query.eq('contact_id', filters.contactId!);
    }
    final rows = await query.order('charge_date', ascending: false).order('created_at', ascending: false);
    return rows.map(Charge.fromRow).toList();
  }

  /// Charges of an order or of a client. What happened before the start of tracking is already inside the opening amounts.
  Future<List<Charge>> chargesOf({String? orderId, String? contactId, required String? startDate}) async {
    var query = _client.from('charges').select();
    if (orderId != null) {
      query = query.eq('order_id', orderId);
    }
    if (contactId != null) {
      query = query.eq('contact_id', contactId);
    }
    if (startDate != null) {
      query = query.gte('charge_date', startDate);
    }
    final rows = await query.order('charge_date', ascending: false).order('created_at', ascending: false);
    return rows.map(Charge.fromRow).toList();
  }

  Future<List<Payment>> orderPayments(String orderId, {required String? startDate}) async {
    var query = _client.from('payments').select().eq('order_id', orderId);
    if (startDate != null) {
      query = query.gte('payment_date', startDate);
    }
    final rows = await query.order('payment_date', ascending: false).order('created_at', ascending: false);
    return rows.map(Payment.fromRow).toList();
  }

  Future<Charge?> charge(String id) async {
    final row = await _client.from('charges').select().eq('id', id).maybeSingle();
    return row == null ? null : Charge.fromRow(row);
  }

  /// Creates or changes charges in one operation and links their work entries. Each item carries its own id,
  /// so a save that is sent twice creates one charge.
  Future<List<Charge>> saveCharges(List<Map<String, dynamic>> items) async {
    final rows = await _client.rpc('save_charges', params: {'p_items': items});
    onChanged();
    return _rows(rows).map(Charge.fromRow).toList();
  }

  /// Deleting a charge frees its work entries.
  Future<void> deleteCharge(String id) async {
    await _client.from('charges').delete().eq('id', id);
    onChanged();
  }

  List<Map<String, dynamic>> _rows(Object? result) {
    return [
      for (final row in result is List ? result : const [])
        if (row is Map) Map<String, dynamic>.from(row),
    ];
  }
}
