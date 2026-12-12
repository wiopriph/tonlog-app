class WorkInterval {
  const WorkInterval({required this.start, this.end});

  final String start;
  final String? end;

  Map<String, Object?> toJson() => {'start': start, 'end': end};
}

const dayMinutes = 1440;

final _separatedPattern = RegExp(r'^(\d{1,2})\s*[:.,\s]\s*(\d{1,2})$');
final _hoursPattern = RegExp(r'^\d{1,2}$');
final _compactPattern = RegExp(r'^\d{3,4}$');

/// Accepts what people type from a chat message: '8.40', '0840', '840', '13', '8:40'. '24:00' only as an end.
String? parseTimeInput(String text, {bool isEnd = false}) {
  final trimmed = text.trim();
  final separated = _separatedPattern.firstMatch(trimmed);
  int hours;
  int minutes;
  if (separated != null) {
    hours = int.parse(separated.group(1)!);
    minutes = int.parse(separated.group(2)!);
  } else if (_hoursPattern.hasMatch(trimmed)) {
    hours = int.parse(trimmed);
    minutes = 0;
  } else if (_compactPattern.hasMatch(trimmed)) {
    hours = int.parse(trimmed.substring(0, trimmed.length - 2));
    minutes = int.parse(trimmed.substring(trimmed.length - 2));
  } else {
    return null;
  }
  final isMidnightEnd = isEnd && hours == 24 && minutes == 0;
  if (!isMidnightEnd && (hours > 23 || minutes > 59)) {
    return null;
  }
  return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}';
}

int timeToMinutes(String value) {
  final parts = value.split(':');
  final hours = parts.isNotEmpty ? int.tryParse(parts[0]) ?? 0 : 0;
  final minutes = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
  return hours * 60 + minutes;
}

int intervalsMinutes(List<WorkInterval> intervals) {
  var total = 0;
  for (final interval in intervals) {
    final end = interval.end;
    if (end != null && end.isNotEmpty) {
      total += timeToMinutes(end) - timeToMinutes(interval.start);
    }
  }
  return total;
}

bool hasOverlap(List<WorkInterval> first, List<WorkInterval> second) {
  return first.any((left) => second.any((right) {
    final leftEnd = left.end;
    final rightEnd = right.end;
    if (leftEnd == null || leftEnd.isEmpty || rightEnd == null || rightEnd.isEmpty) {
      return false;
    }
    return timeToMinutes(left.start) < timeToMinutes(rightEnd) && timeToMinutes(right.start) < timeToMinutes(leftEnd);
  }));
}

List<WorkInterval> readIntervals(Object? value) {
  if (value is! List) {
    return [];
  }
  final intervals = <WorkInterval>[];
  for (final item in value) {
    if (item is Map && item['start'] is String) {
      final end = item['end'];
      intervals.add(WorkInterval(start: item['start'] as String, end: end is String ? end : null));
    }
  }
  return intervals;
}

// 170 -> '2:50', the compact form for table cells.
String formatClock(int minutes) {
  return '${minutes ~/ 60}:${(minutes % 60).toString().padLeft(2, '0')}';
}
