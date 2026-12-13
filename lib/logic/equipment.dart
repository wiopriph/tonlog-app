import 'work_time.dart';

const equipmentTypes = ['excavator', 'tractor', 'truck', 'crane', 'other'];

class Equipment {
  const Equipment({
    required this.id,
    required this.name,
    required this.type,
    this.isExternal = false,
    this.aliases = const [],
    this.brand = '',
    this.model = '',
    this.plateNumber = '',
    this.notes = '',
    this.archivedAt,
  });

  factory Equipment.fromRow(Map<String, dynamic> row) {
    return Equipment(
      id: row['id'] as String,
      name: row['name'] as String? ?? '',
      type: row['type'] as String? ?? 'other',
      isExternal: row['is_external'] as bool? ?? false,
      aliases: [for (final alias in row['aliases'] as List? ?? const []) alias.toString()],
      brand: row['brand'] as String? ?? '',
      model: row['model'] as String? ?? '',
      plateNumber: row['plate_number'] as String? ?? '',
      notes: row['notes'] as String? ?? '',
      archivedAt: row['archived_at'] as String?,
    );
  }

  final String id;
  final String name;
  final String type;
  final bool isExternal;
  final List<String> aliases;
  final String brand;
  final String model;
  final String plateNumber;
  final String notes;
  final String? archivedAt;

  bool get isArchived => archivedAt != null;
}

class WorkEntry {
  const WorkEntry({
    required this.id,
    required this.equipmentId,
    required this.workDate,
    required this.kind,
    this.intervals = const [],
    this.manualMinutes,
    this.netMinutes,
    this.tripCount,
    this.place = '',
    this.description = '',
    this.sourceText = '',
    this.needsReview = false,
    this.orderId,
    this.chargeId,
    this.createdAt = '',
  });

  factory WorkEntry.fromRow(Map<String, dynamic> row) {
    return WorkEntry(
      id: row['id'] as String,
      equipmentId: row['equipment_id'] as String,
      workDate: row['work_date'] as String,
      kind: row['kind'] as String? ?? 'time',
      intervals: readIntervals(row['intervals']),
      manualMinutes: (row['manual_minutes'] as num?)?.toInt(),
      netMinutes: (row['net_minutes'] as num?)?.toInt(),
      tripCount: (row['trip_count'] as num?)?.toInt(),
      place: row['place'] as String? ?? '',
      description: row['description'] as String? ?? '',
      sourceText: row['source_text'] as String? ?? '',
      needsReview: row['needs_review'] as bool? ?? false,
      orderId: row['order_id'] as String?,
      chargeId: row['charge_id'] as String?,
      createdAt: row['created_at'] as String? ?? '',
    );
  }

  final String id;
  final String equipmentId;
  final String workDate;
  final String kind;
  final List<WorkInterval> intervals;
  final int? manualMinutes;
  final int? netMinutes;
  final int? tripCount;
  final String place;
  final String description;
  final String sourceText;
  final bool needsReview;
  final String? orderId;
  final String? chargeId;
  final String createdAt;
}

/// The text a machine is searched by: the name, other names and the papers.
String equipmentSearchText(Equipment machine) {
  return [machine.name, ...machine.aliases, machine.brand, machine.model, machine.plateNumber]
      .where((part) => part.isNotEmpty)
      .join(' ')
      .toLowerCase();
}

// One word may match several machines: the person picks the right one.
bool matchesEquipmentSearch(Equipment machine, String query) {
  final needle = query.trim().toLowerCase();
  if (needle.isEmpty) {
    return true;
  }
  return equipmentSearchText(machine).contains(needle);
}
