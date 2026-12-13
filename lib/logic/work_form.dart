import 'work_time.dart';

enum WorkEntryMode { intervals, total, trips }

enum IntervalsProblem { timeFormat, invalidIntervals, intervalsOverlap, intervalsRequired }

enum AmountProblem { number, dayMinutesExceeded, required }

typedef IntervalsResult = ({List<WorkInterval> intervals, IntervalsProblem? problem});

final _countPattern = RegExp(r'^\d{1,4}$');

/// Reads the typed rows of start and end. Empty rows are skipped; the first problem stops the reading.
IntervalsResult collectIntervals(List<({String start, String end})> rows, {required bool needsReview}) {
  final intervals = <WorkInterval>[];
  for (final row in rows) {
    final startText = row.start.trim();
    final endText = row.end.trim();
    if (startText.isEmpty && endText.isEmpty) {
      continue;
    }
    final start = parseTimeInput(startText);
    final end = endText.isEmpty ? null : parseTimeInput(endText, isEnd: true);
    if (start == null || (endText.isNotEmpty && end == null)) {
      return (intervals: intervals, problem: IntervalsProblem.timeFormat);
    }
    if (end != null && timeToMinutes(end) <= timeToMinutes(start)) {
      return (intervals: intervals, problem: IntervalsProblem.invalidIntervals);
    }
    intervals.add(WorkInterval(start: start, end: end));
  }
  intervals.sort((left, right) => timeToMinutes(left.start) - timeToMinutes(right.start));
  for (var index = 1; index < intervals.length; index += 1) {
    final previousEnd = intervals[index - 1].end;
    if (previousEnd != null && timeToMinutes(intervals[index].start) < timeToMinutes(previousEnd)) {
      return (intervals: intervals, problem: IntervalsProblem.intervalsOverlap);
    }
  }
  if (!needsReview && (intervals.isEmpty || intervals.any((interval) => interval.end == null))) {
    return (intervals: intervals, problem: IntervalsProblem.intervalsRequired);
  }
  return (intervals: intervals, problem: null);
}

/// A typed whole number: 0 for an empty field, null for anything that is not up to four digits.
int? readCount(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) {
    return 0;
  }
  return _countPattern.hasMatch(trimmed) ? int.parse(trimmed) : null;
}

/// Hours and minutes typed as a total. Null when the fields are not numbers, 0 when both are empty.
int? totalMinutes(String hoursText, String minutesText) {
  final hours = readCount(hoursText);
  final minutes = readCount(minutesText);
  if (hours == null || minutes == null || minutes > 59) {
    return null;
  }
  return hours * 60 + minutes;
}

AmountProblem? totalProblem(String hoursText, String minutesText, {required bool needsReview}) {
  final total = totalMinutes(hoursText, minutesText);
  if (total == null) {
    return AmountProblem.number;
  }
  if (total > dayMinutes) {
    return AmountProblem.dayMinutesExceeded;
  }
  if (total == 0 && !needsReview) {
    return AmountProblem.required;
  }
  return null;
}

AmountProblem? tripsProblem(String tripsText, {required bool needsReview}) {
  final count = readCount(tripsText);
  if (count == null || count > 999) {
    return AmountProblem.number;
  }
  if (count == 0 && !needsReview) {
    return AmountProblem.required;
  }
  return null;
}
