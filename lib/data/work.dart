import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../logic/dates.dart';
import '../logic/equipment.dart';
import '../logic/work_time.dart';
import 'account.dart';

/// An order as the work form needs it: the name, the place and whether it is still active.
class OrderOption {
  const OrderOption({required this.id, required this.title, required this.place, required this.isActive});

  factory OrderOption.fromRow(Map<String, dynamic> row) {
    return OrderOption(
      id: row['id'] as String,
      title: row['title'] as String? ?? '',
      place: row['place'] as String? ?? '',
      isActive: row['status'] == 'active',
    );
  }

  final String id;
  final String title;
  final String place;
  final bool isActive;
}

typedef RepeatResult = ({int copied, String? sourceDate});

/// Grows after every saved change, so open screens of other tabs reload instead of showing old rows.
class WorkChanges extends Notifier<int> {
  @override
  int build() => 0;

  void mark() => state += 1;
}

final workChangesProvider = NotifierProvider<WorkChanges, int>(WorkChanges.new);

final workDataProvider = Provider<WorkData>((ref) {
  return WorkData(ref.watch(supabaseProvider), onChanged: () => ref.read(workChangesProvider.notifier).mark());
});

/// Machines and work entries: the same requests as the web cabinet makes.
class WorkData {
  const WorkData(this._client, {required this.onChanged});

  final SupabaseClient _client;
  final void Function() onChanged;

  Future<List<Equipment>> machines() async {
    final rows = await _client.from('equipment').select().order('name', ascending: true);
    return rows.map(Equipment.fromRow).toList();
  }

  Future<Equipment?> machine(String id) async {
    final row = await _client.from('equipment').select().eq('id', id).maybeSingle();
    return row == null ? null : Equipment.fromRow(row);
  }

  Future<Equipment> saveMachine(Map<String, dynamic> values, {String? id}) async {
    final request = id == null ? _client.from('equipment').insert(values) : _client.from('equipment').update(values).eq('id', id);
    final saved = Equipment.fromRow(await request.select().single());
    onChanged();
    return saved;
  }

  Future<Equipment> setMachineArchived(String id, {required bool shouldArchive}) async {
    final archivedAt = shouldArchive ? DateTime.now().toUtc().toIso8601String() : null;
    final saved = Equipment.fromRow(await _client.from('equipment').update({'archived_at': archivedAt}).eq('id', id).select().single());
    onChanged();
    return saved;
  }

  Future<List<WorkEntry>> weekEntries(String monday) async {
    final rows = await _client.from('work_entries').select().gte('work_date', monday).lte('work_date', addDays(monday, 6));
    return rows.map(WorkEntry.fromRow).toList();
  }

  Future<List<WorkEntry>> recentEntries(String equipmentId, {int limit = 10}) async {
    final rows = await _client
        .from('work_entries')
        .select()
        .eq('equipment_id', equipmentId)
        .order('work_date', ascending: false)
        .order('created_at', ascending: false)
        .limit(limit);
    return rows.map(WorkEntry.fromRow).toList();
  }

  Future<WorkEntry?> entry(String id) async {
    final row = await _client.from('work_entries').select().eq('id', id).maybeSingle();
    return row == null ? null : WorkEntry.fromRow(row);
  }

  Future<WorkEntry> saveEntry(Map<String, dynamic> values, {String? id}) async {
    final request = id == null ? _client.from('work_entries').insert(values) : _client.from('work_entries').update(values).eq('id', id);
    final saved = WorkEntry.fromRow(await request.select().single());
    onChanged();
    return saved;
  }

  Future<void> deleteEntry(String id) async {
    await _client.from('work_entries').delete().eq('id', id);
    onChanged();
  }

  /// Intervals of the other entries of the same machine and day, to warn about overlapping time.
  Future<List<WorkInterval>> otherIntervals({required String equipmentId, required String workDate, String? exceptEntryId}) async {
    var query = _client.from('work_entries').select('id, intervals').eq('equipment_id', equipmentId).eq('work_date', workDate);
    if (exceptEntryId != null) {
      query = query.neq('id', exceptEntryId);
    }
    final rows = await query;
    return [for (final row in rows) ...readIntervals(row['intervals'])];
  }

  Future<List<OrderOption>> orders() async {
    final rows = await _client.from('orders').select().order('created_at', ascending: false);
    return rows.map(OrderOption.fromRow).toList();
  }

  /// Copies entries from the nearest earlier day with work; without equipmentId for every machine.
  Future<RepeatResult> repeatPreviousDay(String workDate, {String? equipmentId}) async {
    final result = await _client.rpc('repeat_previous_day', params: {'p_work_date': workDate, 'p_equipment_id': equipmentId});
    onChanged();
    final data = result is Map ? result : const {};
    return (copied: (data['copied'] as num?)?.toInt() ?? 0, sourceDate: data['source_date'] as String?);
  }
}
