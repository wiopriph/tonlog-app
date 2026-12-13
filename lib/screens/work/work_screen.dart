import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/account.dart';
import '../../data/changes.dart';
import '../../data/dashboard.dart';
import '../../data/work.dart';
import '../../l10n/l10n.dart';
import '../../logic/dates.dart';
import '../../logic/equipment.dart';
import '../../logic/errors.dart';
import '../../logic/formats.dart';
import '../../logic/work_format.dart';
import '../../logic/work_time.dart';
import '../../logic/work_week.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';
import 'work_entry_list.dart';

/// The Work section: one day with its entries, or the week as a table of machines by days.
class WorkScreen extends ConsumerStatefulWidget {
  const WorkScreen({super.key});

  @override
  ConsumerState<WorkScreen> createState() => _WorkScreenState();
}

class _WorkScreenState extends ConsumerState<WorkScreen> {
  List<Equipment> _machines = const [];
  List<WorkEntry> _entries = const [];
  String? _loadedMonday;
  String? _selectedDate;
  String? _weekMonday;
  bool _hasLoaded = false;
  bool _hasFailed = false;
  bool _isRepeating = false;

  String get _today => todayInTimeZone(ref.read(accountProvider).value?.company?.timeZone ?? 'UTC');

  bool get _isWeekView => _weekMonday != null;

  String get _date {
    final today = _today;
    final asked = _selectedDate ?? today;
    return asked.compareTo(today) > 0 ? today : asked;
  }

  String get _monday => _weekMonday ?? weekStart(_date);

  @override
  void initState() {
    super.initState();
    _weekMonday = _takeWeekRequest();
    _load();
  }

  // The home screen asks for a week before this tab is opened or while it is already built.
  String? _takeWeekRequest() {
    final monday = ref.read(workWeekRequestProvider);
    if (monday != null) {
      Future.microtask(() => ref.read(workWeekRequestProvider.notifier).clear());
    }
    return monday;
  }

  Future<void> _load() async {
    final monday = _monday;
    final data = ref.read(workDataProvider);
    try {
      final (machines, entries) = await (data.machines(), data.weekEntries(monday)).wait;
      // A newer request for another week has started meanwhile: its answer wins.
      if (!mounted || monday != _monday) {
        return;
      }
      setState(() {
        _machines = machines;
        _entries = entries;
        _loadedMonday = monday;
        _hasLoaded = true;
        _hasFailed = false;
      });
    } on Object {
      if (mounted) {
        setState(() => _hasFailed = !_hasLoaded);
      }
    }
  }

  void _show({String? date, String? weekMonday}) {
    setState(() {
      _selectedDate = date ?? _selectedDate;
      _weekMonday = weekMonday;
    });
    if (_monday != _loadedMonday) {
      _load();
    }
  }

  void _shiftWeeks(int weeks) {
    if (_isWeekView) {
      _show(weekMonday: addDays(_monday, weeks * 7));
      return;
    }
    final shifted = addDays(_date, weeks * 7);
    _show(date: shifted.compareTo(_today) > 0 ? _today : shifted);
  }

  // The other view shows the same week; a past week opens on its Monday.
  void _switchView(bool isWeek) {
    if (isWeek) {
      _show(weekMonday: _monday);
      return;
    }
    final isCurrentWeek = _monday == weekStart(_today);
    _show(date: _isWeekView ? (isCurrentWeek ? _today : _monday) : _date);
  }

  Future<void> _openForm(String location) async {
    final saved = await context.push<Object?>(location);
    if (!mounted) {
      return;
    }
    if (saved is WorkEntry) {
      // Like the web cabinet: after a save the day of the entry is shown.
      setState(() {
        _selectedDate = saved.workDate;
        _weekMonday = null;
      });
    }
    await _load();
  }

  void _addEntry({String? date, String? equipmentId}) {
    final query = {'date': ?date, 'equipment': ?equipmentId};
    _openForm(Uri(path: '/work/new', queryParameters: query.isEmpty ? null : query).toString());
  }

  Future<void> _repeat(String date, {String? equipmentId}) async {
    final texts = context.texts;
    final locale = context.localeCode;
    setState(() => _isRepeating = true);
    try {
      final result = await ref.read(workDataProvider).repeatPreviousDay(date, equipmentId: equipmentId);
      if (!mounted) {
        return;
      }
      final sourceDate = result.sourceDate;
      if (sourceDate == null || result.copied == 0) {
        showPaperMessage(context, texts.workNothingToRepeat);
      } else {
        final sourceDay = formatWorkDate(locale, sourceDate, weekday: WeekdayStyle.short, hasDay: true, month: MonthStyle.short);
        showPaperMessage(context, texts.workRepeated('${result.copied}', sourceDay));
      }
      await _load();
    } on Object catch (error) {
      if (mounted) {
        showPaperMessage(context, errorText(texts, error), isError: true);
      }
    } finally {
      if (mounted) {
        setState(() => _isRepeating = false);
      }
    }
  }

  Future<void> _openEmptyCell(Equipment machine, String date) async {
    final texts = context.texts;
    final action = await showPaperSheet<String>(
      context,
      title: machine.name,
      builder: (sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Text(
              formatWorkDate(sheetContext.localeCode, date, weekday: WeekdayStyle.short, hasDay: true, month: MonthStyle.short, hasYear: true),
              style: sheetContext.text.label.copyWith(color: sheetContext.colors.muted),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(12, 0, 12, 12 + MediaQuery.viewPaddingOf(sheetContext).bottom),
            child: Row(
              children: [
                Expanded(
                  child: PrimaryButton(label: texts.workIndexAddEntry, icon: LucideIcons.plus, onPressed: () => Navigator.of(sheetContext).pop('add')),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SecondaryButton(label: texts.workRepeatPrevious, icon: LucideIcons.copy, onPressed: () => Navigator.of(sheetContext).pop('repeat')),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    if (!mounted) {
      return;
    }
    if (action == 'add') {
      _addEntry(date: date, equipmentId: machine.id);
    } else if (action == 'repeat') {
      await _repeat(date, equipmentId: machine.id);
    }
  }

  String _amountsText(WorkCell cell, {required bool isCompact}) {
    final texts = context.texts;
    return [
      if (cell.minutes > 0) isCompact ? formatClock(cell.minutes) : formatDuration(texts, cell.minutes),
      if (cell.trips > 0) formatTrips(texts, cell.trips),
    ].join(' · ');
  }

  String _weekLabel() {
    final locale = context.localeCode;
    final sunday = addDays(_monday, 6);
    final hasYear = sunday.substring(0, 4) != _today.substring(0, 4);
    final from = formatWorkDate(locale, _monday, hasDay: true, month: MonthStyle.short);
    return '$from - ${formatWorkDate(locale, sunday, hasDay: true, month: MonthStyle.short, hasYear: hasYear)}';
  }

  Widget _weekNav() {
    final texts = context.texts;
    final colors = context.colors;
    final isCurrentWeek = _monday == weekStart(_today);
    return SizedBox(
      height: 40,
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Text(_weekLabel(), maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.listTitleStrong),
            ),
          ),
          if (!isCurrentWeek)
            LinkText(
              label: texts.periodThisWeek,
              onTap: () => _isWeekView ? _show(weekMonday: weekStart(_today)) : _show(date: _today),
            ),
          Tap(onTap: () => _shiftWeeks(-1), label: texts.workIndexPreviousWeek, radius: 20, minSize: 40, child: const Icon(LucideIcons.chevronLeft, size: 20)),
          Tap(
            onTap: isCurrentWeek ? null : () => _shiftWeeks(1),
            label: texts.workIndexNextWeek,
            radius: 20,
            minSize: 40,
            child: Icon(LucideIcons.chevronRight, size: 20, color: isCurrentWeek ? colors.faint : colors.ink),
          ),
        ],
      ),
    );
  }

  List<Widget> _dayView() {
    final texts = context.texts;
    final colors = context.colors;
    final locale = context.localeCode;
    final date = _date;
    final dayCells = groupWorkCells(_entries, (entry) => entry.workDate);
    final dayEntries = dayWorkEntries(_machines, _entries, date);
    final dayTotal = sumWorkCells(dayEntries);
    final idle = idleMachines(_machines, dayEntries);
    final dayTitle = formatWorkDate(locale, date, weekday: WeekdayStyle.long, hasDay: true, month: MonthStyle.long);
    return [
      DayStrip(
        monday: _monday,
        selected: date,
        today: _today,
        onChanged: (day) => _show(date: day),
        dots: {for (final day in dayCells.entries) day.key: day.value.hasReview ? DayDot.review : DayDot.filled},
      ),
      ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  dayTitle.isEmpty ? dayTitle : dayTitle[0].toUpperCase() + dayTitle.substring(1),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.value.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 8),
              Text(_amountsText(dayTotal, isCompact: false), style: context.text.numeric(context.text.listTitleStrong)),
            ],
          ),
        ),
      ),
      if (dayEntries.isNotEmpty)
        WorkEntryList(entries: dayEntries, machines: _machines, onOpen: (entry) => _openForm('/work/entry/${entry.id}'))
      else ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
          child: Text(texts.workIndexDayEmpty, style: context.text.label.copyWith(color: colors.muted)),
        ),
        SecondaryButton(label: texts.workRepeatPrevious, icon: LucideIcons.copy, isLoading: _isRepeating, onPressed: () => _repeat(date)),
      ],
      if (dayTotal.hasReview)
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
          child: Text(texts.workIndexReviewNote, style: context.text.note.copyWith(color: colors.muted)),
        ),
      if (idle.isNotEmpty) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 4),
          child: Text(texts.workIndexIdle, style: context.text.caption.copyWith(color: colors.muted)),
        ),
        PaperBlock(
          children: [
            for (final machine in idle)
              Tap(
                onTap: () => _addEntry(date: date, equipmentId: machine.id),
                label: texts.workIndexAddFor(machine.name),
                child: Container(
                  constraints: const BoxConstraints(minHeight: PaperSize.row),
                  padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(machine.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.value),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        width: PaperSize.smallButton,
                        height: PaperSize.smallButton,
                        decoration: BoxDecoration(
                          border: Border.all(color: colors.line),
                          borderRadius: BorderRadius.circular(PaperSize.fieldRadius),
                        ),
                        child: const Icon(LucideIcons.plus, size: 20),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    ];
  }

  Widget _cellContent(WorkCell cell) {
    final style = context.text.numeric(context.text.caption).copyWith(fontWeight: FontWeight.w500);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (cell.minutes > 0) Text(formatClock(cell.minutes), maxLines: 1, style: style),
        if (cell.trips > 0)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(LucideIcons.truck, size: 12),
              const SizedBox(width: 2),
              Text('${cell.trips}', maxLines: 1, style: style),
            ],
          ),
        if (cell.hasReview && cell.minutes == 0 && cell.trips == 0) const Icon(LucideIcons.pencil, size: 14),
      ],
    );
  }

  List<Widget> _weekView() {
    final texts = context.texts;
    final colors = context.colors;
    final locale = context.localeCode;
    final today = _today;
    final days = weekDates(_monday);
    final cells = groupWorkCells(_entries, (entry) => machineDayKey(entry.equipmentId, entry.workDate));
    return [
      PaperBlock(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              children: [
                for (final day in days)
                  Expanded(
                    child: Builder(
                      builder: (context) {
                        final isFuture = day.compareTo(today) > 0;
                        final color = isFuture ? colors.faint : (day == today ? colors.ink : colors.muted);
                        final weight = day == today ? FontWeight.w600 : FontWeight.w400;
                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: isFuture ? null : () => _show(date: day),
                          child: Column(
                            children: [
                              Text(
                                formatWorkDate(locale, day, weekday: locale == 'th' ? WeekdayStyle.narrow : WeekdayStyle.short),
                                style: context.text.tab.copyWith(color: color, fontWeight: weight),
                              ),
                              Text(
                                '${parseIsoDate(day).day}',
                                style: context.text.numeric(context.text.label).copyWith(color: color, fontWeight: weight),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
          for (final machine in weekMachines(_machines, _entries))
            Builder(
              builder: (context) {
                final total = _amountsText(sumWorkCells(_entries.where((entry) => entry.equipmentId == machine.id)), isCompact: true);
                return WeekRow(
                  title: machine.name,
                  total: total.isEmpty ? '-' : total,
                  onTitleTap: () => context.go('/more/equipment/${machine.id}'),
                  cells: [
                    for (final day in days)
                      Builder(
                        builder: (context) {
                          final cell = cells[machineDayKey(machine.id, day)];
                          final label = texts.workIndexCellLabel(
                            formatWorkDate(locale, day, weekday: WeekdayStyle.short, hasDay: true, month: MonthStyle.short),
                            machine.name,
                          );
                          if (day.compareTo(today) > 0) {
                            return const WeekCell(state: CellState.future);
                          }
                          if (cell == null) {
                            return WeekCell(state: CellState.empty, label: label, onTap: () => _openEmptyCell(machine, day));
                          }
                          return WeekCell(
                            state: cell.hasReview ? CellState.review : CellState.filled,
                            content: _cellContent(cell),
                            label: label,
                            onTap: () => _show(date: day),
                          );
                        },
                      ),
                  ],
                );
              },
            ),
        ],
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
        child: Text(texts.workIndexHint, style: context.text.note.copyWith(color: colors.muted)),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    ref.watch(accountProvider);
    ref.listen(dataChangesProvider, (_, _) => _load());
    ref.listen(workWeekRequestProvider, (_, monday) {
      if (monday != null) {
        ref.read(workWeekRequestProvider.notifier).clear();
        _show(weekMonday: monday);
      }
    });
    final hasRows = weekMachines(_machines, _entries).isNotEmpty;
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: _hasLoaded && hasRows
          ? AddButton(
              label: texts.workIndexAddEntry,
              onPressed: () => _addEntry(date: _isWeekView ? null : _date),
            )
          : null,
      body: PaperPage(
        onRefresh: _load,
        children: [
          PaperTopBar(
            title: texts.workIndexTitle,
            trailing: Segmented<bool>(items: {false: texts.workIndexDay, true: texts.workIndexWeek}, value: _isWeekView, onChanged: _switchView),
          ),
          if (_hasFailed)
            LoadFailed(onRetry: _load)
          else if (!_hasLoaded)
            const SkeletonRows()
          else if (!hasRows)
            FirstRunBlock(
              title: texts.workIndexEmptyTitle,
              text: texts.workIndexEmptyText,
              actionLabel: texts.workIndexAddMachine,
              onAction: () async {
                await context.push('/more/equipment/new');
                await _load();
              },
            )
          else ...[
            _weekNav(),
            if (_isWeekView) ..._weekView() else ..._dayView(),
          ],
        ],
      ),
    );
  }
}
