import 'equipment.dart';

/// Hours and trips of one cell: a machine on a day, a whole day or a whole week.
class WorkCell {
  int minutes = 0;
  int trips = 0;
  int entryCount = 0;
  bool hasReview = false;

  void add(WorkEntry entry) {
    entryCount += 1;
    // Entries marked to clarify are shown but stay out of the totals.
    if (entry.needsReview) {
      hasReview = true;
      return;
    }
    minutes += entry.netMinutes ?? 0;
    trips += entry.tripCount ?? 0;
  }
}

WorkCell sumWorkCells(Iterable<WorkEntry> entries) {
  final cell = WorkCell();
  for (final entry in entries) {
    cell.add(entry);
  }
  return cell;
}

Map<String, WorkCell> groupWorkCells(Iterable<WorkEntry> entries, String Function(WorkEntry entry) keyOf) {
  final byKey = <String, WorkCell>{};
  for (final entry in entries) {
    byKey.putIfAbsent(keyOf(entry), WorkCell.new).add(entry);
  }
  return byKey;
}

String machineDayKey(String equipmentId, String workDate) => '$equipmentId|$workDate';

/// Rows of the week table: active machines, plus archived ones that still have work in this week.
List<Equipment> weekMachines(List<Equipment> machines, List<WorkEntry> entries) {
  final workedIds = {for (final entry in entries) entry.equipmentId};
  return machines.where((machine) => !machine.isArchived || workedIds.contains(machine.id)).toList();
}

/// Entries of one day, grouped by machine name so one machine's entries stay together.
List<WorkEntry> dayWorkEntries(List<Equipment> machines, List<WorkEntry> entries, String workDate) {
  final names = {for (final machine in machines) machine.id: machine.name};
  final dayEntries = entries.where((entry) => entry.workDate == workDate).toList();
  dayEntries.sort((left, right) {
    final byName = (names[left.equipmentId] ?? '').compareTo(names[right.equipmentId] ?? '');
    return byName != 0 ? byName : left.createdAt.compareTo(right.createdAt);
  });
  return dayEntries;
}

/// Active machines without entries on the day.
List<Equipment> idleMachines(List<Equipment> machines, List<WorkEntry> dayEntries) {
  final workedIds = {for (final entry in dayEntries) entry.equipmentId};
  return machines.where((machine) => !machine.isArchived && !workedIds.contains(machine.id)).toList();
}
