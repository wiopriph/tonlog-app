import 'package:flutter_test/flutter_test.dart';
import 'package:tonlog/l10n/app_localizations_en.dart';
import 'package:tonlog/l10n/app_localizations_ru.dart';
import 'package:tonlog/logic/equipment.dart';
import 'package:tonlog/logic/work_form.dart';
import 'package:tonlog/logic/work_format.dart';
import 'package:tonlog/logic/work_time.dart';
import 'package:tonlog/logic/work_week.dart';

typedef _Row = ({String start, String end});

WorkEntry _entry(String id, String equipmentId, String workDate, {int? minutes, int? trips, bool needsReview = false, String createdAt = ''}) {
  return WorkEntry(
    id: id,
    equipmentId: equipmentId,
    workDate: workDate,
    kind: trips == null ? 'time' : 'trips',
    netMinutes: minutes,
    tripCount: trips,
    needsReview: needsReview,
    createdAt: createdAt,
  );
}

// Field-note examples EX-01 - EX-06 come from docs/examples/field-notes-2026-10.md of the web repository.
void main() {
  group('collectIntervals', () {
    int minutesOf(List<_Row> rows) => intervalsMinutes(collectIntervals(rows, needsReview: false).intervals);

    test('field-note examples', () {
      expect(minutesOf([(start: '08.40', end: '11.30')]), 170);
      expect(minutesOf([(start: '13.00', end: '17.00')]), 240);
      expect(minutesOf([(start: '13.00', end: '13.40'), (start: '14 .40', end: '15.20')]), 80);
      expect(minutesOf([(start: '09.00', end: '11.30'), (start: '12.30', end: '13.30')]), 210);
    });

    test('empty rows are skipped and intervals are sorted', () {
      final result = collectIntervals([(start: '', end: ''), (start: '14', end: '15'), (start: '8', end: '9')], needsReview: false);
      expect(result.problem, isNull);
      expect(result.intervals.map((interval) => interval.start), ['08:00', '14:00']);
    });

    test('problems', () {
      expect(collectIntervals([(start: 'abc', end: '9')], needsReview: false).problem, IntervalsProblem.timeFormat);
      expect(collectIntervals([(start: '', end: '9')], needsReview: false).problem, IntervalsProblem.timeFormat);
      expect(collectIntervals([(start: '10', end: '9')], needsReview: false).problem, IntervalsProblem.invalidIntervals);
      expect(collectIntervals([(start: '10', end: '10')], needsReview: false).problem, IntervalsProblem.invalidIntervals);
      expect(collectIntervals([(start: '8', end: '10'), (start: '9', end: '11')], needsReview: false).problem, IntervalsProblem.intervalsOverlap);
      expect(collectIntervals([], needsReview: false).problem, IntervalsProblem.intervalsRequired);
      expect(collectIntervals([(start: '8', end: '')], needsReview: false).problem, IntervalsProblem.intervalsRequired);
    });

    test('an entry to clarify may be incomplete', () {
      expect(collectIntervals([], needsReview: true).problem, isNull);
      final open = collectIntervals([(start: '9', end: '')], needsReview: true);
      expect(open.problem, isNull);
      expect(open.intervals.single.end, isNull);
      expect(intervalsMinutes(open.intervals), 0);
    });

    test('24:00 is accepted as an end and touching intervals do not overlap', () {
      final result = collectIntervals([(start: '22', end: '24:00'), (start: '20', end: '22')], needsReview: false);
      expect(result.problem, isNull);
      expect(intervalsMinutes(result.intervals), 240);
    });
  });

  group('total time and trips', () {
    test('readCount', () {
      expect(readCount(''), 0);
      expect(readCount(' 12 '), 12);
      expect(readCount('1.5'), isNull);
      expect(readCount('12345'), isNull);
      expect(readCount('-1'), isNull);
    });

    test('totalMinutes', () {
      expect(totalMinutes('4', ''), 240);
      expect(totalMinutes('', '45'), 45);
      expect(totalMinutes('', ''), 0);
      expect(totalMinutes('2', '60'), isNull);
      expect(totalMinutes('x', '1'), isNull);
    });

    test('total problems', () {
      expect(totalProblem('4', '', needsReview: false), isNull);
      expect(totalProblem('24', '', needsReview: false), isNull);
      expect(totalProblem('24', '1', needsReview: false), AmountProblem.dayMinutesExceeded);
      expect(totalProblem('', '', needsReview: false), AmountProblem.required);
      expect(totalProblem('', '', needsReview: true), isNull);
      expect(totalProblem('a', '', needsReview: true), AmountProblem.number);
    });

    test('trips problems', () {
      expect(tripsProblem('3', needsReview: false), isNull);
      expect(tripsProblem('', needsReview: false), AmountProblem.required);
      expect(tripsProblem('', needsReview: true), isNull);
      expect(tripsProblem('1000', needsReview: false), AmountProblem.number);
      expect(tripsProblem('2.5', needsReview: false), AmountProblem.number);
    });
  });

  group('week table', () {
    const machines = [
      Equipment(id: 'pc', name: 'PC 70', type: 'excavator'),
      Equipment(id: 'hino', name: 'Hino 6W', type: 'truck'),
      Equipment(id: 'old', name: 'Old crane', type: 'crane', archivedAt: '2026-11-01T00:00:00Z'),
      Equipment(id: 'gone', name: 'Sold truck', type: 'truck', archivedAt: '2026-11-01T00:00:00Z'),
    ];
    final entries = [
      _entry('1', 'pc', '2026-12-07', minutes: 170, createdAt: '2026-12-07T02:00:00Z'),
      _entry('2', 'pc', '2026-12-07', minutes: 80, createdAt: '2026-12-07T01:00:00Z'),
      _entry('3', 'hino', '2026-12-07', trips: 4),
      _entry('4', 'hino', '2026-12-08', needsReview: true),
      _entry('5', 'old', '2026-12-08', minutes: 60),
    ];

    test('cells sum hours and trips, entries to clarify stay out', () {
      final cells = groupWorkCells(entries, (entry) => machineDayKey(entry.equipmentId, entry.workDate));
      expect(cells[machineDayKey('pc', '2026-12-07')]!.minutes, 250);
      expect(cells[machineDayKey('pc', '2026-12-07')]!.entryCount, 2);
      expect(cells[machineDayKey('hino', '2026-12-07')]!.trips, 4);
      final review = cells[machineDayKey('hino', '2026-12-08')]!;
      expect([review.minutes, review.trips, review.entryCount, review.hasReview], [0, 0, 1, true]);
      expect(cells[machineDayKey('pc', '2026-12-09')], isNull);
      final total = sumWorkCells(entries);
      expect([total.minutes, total.trips, total.hasReview], [310, 4, true]);
    });

    test('archived machines stay only with work in the week', () {
      expect(weekMachines(machines, entries).map((machine) => machine.id), ['pc', 'hino', 'old']);
      expect(weekMachines(machines, const []).map((machine) => machine.id), ['pc', 'hino']);
    });

    test('day entries go by machine name, then by creation time', () {
      final dayEntries = dayWorkEntries(machines, entries, '2026-12-07');
      expect(dayEntries.map((entry) => entry.id), ['3', '2', '1']);
      expect(idleMachines(machines, dayEntries), isEmpty);
      final nextDay = dayWorkEntries(machines, entries, '2026-12-08');
      expect(idleMachines(machines, nextDay).map((machine) => machine.id), ['pc']);
    });
  });

  group('equipment search', () {
    const first = Equipment(id: '1', name: 'Phoenix', type: 'truck', aliases: ['หกล้อ', 'six wheel'], model: 'FC9J');
    const second = Equipment(id: '2', name: 'Hino 6W', type: 'truck', aliases: ['หกล้อ'], plateNumber: '82-1234');

    test('name, other names and papers, case ignored', () {
      expect(matchesEquipmentSearch(first, '  PHOE '), isTrue);
      expect(matchesEquipmentSearch(first, 'fc9'), isTrue);
      expect(matchesEquipmentSearch(second, '82-12'), isTrue);
      expect(matchesEquipmentSearch(second, 'phoenix'), isFalse);
      expect(matchesEquipmentSearch(second, ''), isTrue);
    });

    test('one Thai word finds both machines', () {
      expect([first, second].where((machine) => matchesEquipmentSearch(machine, 'หกล้อ')).length, 2);
    });
  });

  group('work format', () {
    final english = AppLocalizationsEn();
    final russian = AppLocalizationsRu();

    test('duration', () {
      expect(formatDuration(english, 170), '2 h 50 min');
      expect(formatDuration(english, 240), '4 h');
      expect(formatDuration(english, 40), '40 min');
      expect(formatDuration(english, 0), '0 min');
    });

    test('trips take the plural form of the language', () {
      expect(formatTrips(english, 1), '1 trip');
      expect(formatTrips(english, 3), '3 trips');
      expect([1, 3, 5].map((count) => formatTrips(russian, count)), ['1 рейс', '3 рейса', '5 рейсов']);
    });

    test('intervals and amount of an entry', () {
      const open = WorkEntry(id: '1', equipmentId: 'pc', workDate: '2026-12-07', kind: 'time', intervals: [WorkInterval(start: '08:40', end: '11:30'), WorkInterval(start: '12:30')], netMinutes: 170);
      expect(formatIntervals(open), '08:40 - 11:30, 12:30 - ?');
      expect(formatWorkAmount(english, open), '2 h 50 min');
      expect(formatWorkAmount(english, _entry('2', 'hino', '2026-12-07', trips: 4)), '4 trips');
      expect(formatWorkAmount(english, const WorkEntry(id: '3', equipmentId: 'hino', workDate: '2026-12-07', kind: 'trips')), '');
    });
  });
}
