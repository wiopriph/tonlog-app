import '../l10n/app_localizations.dart';
import '../l10n/text_lookups.dart';
import 'equipment.dart';

// 170 -> '2 h 50 min'
String formatDuration(AppLocalizations texts, int minutes) {
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  final parts = <String>[];
  if (hours > 0) {
    parts.add(texts.unitsHours('$hours'));
  }
  if (rest > 0 || hours == 0) {
    parts.add(texts.unitsMinutes('$rest'));
  }
  return parts.join(' ');
}

String formatTrips(AppLocalizations texts, int count) => unitsTripsText(texts, count, '$count');

/// '08:40 - 11:30, 12:30 - 13:30' or an empty string when only the total is known.
String formatIntervals(WorkEntry entry) {
  return entry.intervals.map((interval) => '${interval.start} - ${interval.end ?? '?'}').join(', ');
}

String formatWorkAmount(AppLocalizations texts, WorkEntry entry) {
  if (entry.kind == 'trips') {
    final trips = entry.tripCount ?? 0;
    return trips > 0 ? formatTrips(texts, trips) : '';
  }
  final minutes = entry.netMinutes ?? 0;
  return minutes > 0 ? formatDuration(texts, minutes) : '';
}
