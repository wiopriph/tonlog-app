import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/account.dart';
import '../../data/changes.dart';
import '../../data/money.dart';
import '../../data/payroll.dart';
import '../../l10n/l10n.dart';
import '../../logic/dates.dart';
import '../../logic/errors.dart';
import '../../logic/formats.dart';
import '../../logic/payroll.dart';
import '../../logic/period.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';
import 'timesheet_day_sheet.dart';
import 'timesheet_status.dart';

/// The timesheet of a week: employees by days, confirming the week and paying.
/// A link to one day (employee and day) opens the window of that day.
class TimesheetScreen extends ConsumerStatefulWidget {
  const TimesheetScreen({super.key, this.week, this.employeeId, this.day});

  final String? week;
  final String? employeeId;
  final String? day;

  @override
  ConsumerState<TimesheetScreen> createState() => _TimesheetScreenState();
}

class _TimesheetScreenState extends ConsumerState<TimesheetScreen> {
  late String _monday = _linkedMonday();
  List<Employee>? _employees;
  List<TimesheetDay> _days = const [];
  List<EmployeeBalance> _balances = const [];
  bool _hasFailed = false;
  bool _isConfirming = false;
  bool _isDayOpen = false;

  String _linkedMonday() => weekStart(widget.week ?? widget.day ?? companyToday(ref));

  @override
  void initState() {
    super.initState();
    _load().then((_) => _openLinkedDay());
  }

  @override
  void didUpdateWidget(TimesheetScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final hasNewLink = oldWidget.week != widget.week || oldWidget.day != widget.day || oldWidget.employeeId != widget.employeeId;
    if (hasNewLink && (widget.week != null || widget.day != null)) {
      setState(() => _monday = _linkedMonday());
      _load().then((_) => _openLinkedDay());
    }
  }

  Future<void> _load() async {
    final data = ref.read(payrollDataProvider);
    final monday = _monday;
    try {
      final (employees, days, balances) = await (data.employees(), data.weekDays(monday), data.balances()).wait;
      // Another week was opened while this one was loading.
      if (!mounted || monday != _monday) {
        return;
      }
      setState(() {
        _employees = employees;
        _days = days;
        _balances = balances;
        _hasFailed = false;
      });
    } on Object {
      if (mounted) {
        setState(() => _hasFailed = _employees == null);
      }
    }
  }

  void _openLinkedDay() {
    final day = widget.day;
    if (!mounted || day == null) {
      return;
    }
    for (final employee in _employees ?? const <Employee>[]) {
      if (employee.id == widget.employeeId) {
        _openDay(employee, day);
      }
    }
  }

  void _showWeek(String monday) {
    setState(() {
      _monday = monday;
      _days = const [];
    });
    _load();
  }

  Future<void> _openDay(Employee employee, String date) async {
    if (_isDayOpen) {
      return;
    }
    _isDayOpen = true;
    final hasChanged = await showTimesheetDaySheet(context, employee: employee, date: date, day: savedTimesheetDays(_days)[timesheetKey(employee.id, date)]);
    _isDayOpen = false;
    if (hasChanged && mounted) {
      await _load();
    }
  }

  Future<void> _confirmWeek() async {
    final texts = context.texts;
    setState(() => _isConfirming = true);
    try {
      final count = await ref.read(payrollDataProvider).confirmWeek(_monday);
      if (!mounted) {
        return;
      }
      showPaperMessage(context, texts.payrollIndexConfirmedToast('$count'));
      await _load();
    } on Object catch (error) {
      if (mounted) {
        showPaperMessage(context, errorText(texts, error), isError: true);
      }
    }
    if (mounted) {
      setState(() => _isConfirming = false);
    }
  }

  Future<void> _pay(Employee employee, int balanceMinor) async {
    final amount = balanceMinor > 0 ? '&amount=$balanceMinor' : '';
    await context.push('/money/new?direction=out&employee=${employee.id}$amount');
    if (mounted) {
      await _load();
    }
  }

  // No colors: a confirmed paid day is filled, a confirmed unpaid one is framed, the rest is dashed.
  CellState _cellState(TimesheetCell? cell, String date, String today) {
    if (cell == null) {
      return CellState.empty;
    }
    if (!cell.isConfirmed) {
      return date.compareTo(today) > 0 && !cell.isSaved ? CellState.future : CellState.unconfirmed;
    }
    return isRateStatus(cell.status) || cell.status == otherStatus ? CellState.filled : CellState.confirmedUnpaid;
  }

  String _cellLabel(Employee employee, String date, TimesheetCell? cell) {
    final texts = context.texts;
    final state = cell == null
        ? texts.payrollIndexEmpty
        : '${timesheetStatusesText(texts, cell.status) ?? cell.status}, ${cell.isConfirmed ? texts.payrollIndexConfirmed : texts.payrollIndexNotConfirmed}';
    final day = formatWorkDate(context.localeCode, date, weekday: WeekdayStyle.short, hasDay: true, month: MonthStyle.short);
    return '${employee.name}, $day: $state';
  }

  Widget _weekNav(Period period) {
    final texts = context.texts;
    final colors = context.colors;
    return SizedBox(
      height: PaperSize.minTap,
      child: Row(
        children: [
          const SizedBox(width: 4),
          Expanded(child: Text(period.label(context.localeCode), maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.listTitleStrong)),
          if (!period.isCurrent) LinkText(label: texts.periodThisWeek, onTap: () => _showWeek(period.current().from)),
          Tap(onTap: () => _showWeek(period.shifted(-1).from), label: texts.periodPrevious, minSize: 36, child: const Icon(LucideIcons.chevronLeft, size: 20)),
          Tap(
            onTap: period.isCurrent ? null : () => _showWeek(period.shifted(1).from),
            label: texts.periodNext,
            minSize: 36,
            child: Icon(LucideIcons.chevronRight, size: 20, color: period.isCurrent ? colors.faint : colors.ink),
          ),
        ],
      ),
    );
  }

  Widget _dayHeads(List<String> dates, String today) {
    final colors = context.colors;
    final locale = context.localeCode;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          for (final date in dates)
            Expanded(
              child: Container(
                height: 42,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(border: Border(bottom: BorderSide(width: 2, color: date == today ? colors.ink : colors.card))),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Thai short weekday names are too wide for seven columns on a phone.
                    Text(
                      formatWorkDate(locale, date, weekday: locale == 'th' ? WeekdayStyle.narrow : WeekdayStyle.short),
                      style: context.text.caption.copyWith(color: date == today ? colors.ink : colors.muted),
                    ),
                    Text(
                      '${parseIsoDate(date).day}',
                      style: context.text.numeric(context.text.label).copyWith(color: date == today ? colors.ink : colors.muted, fontWeight: date == today ? FontWeight.w600 : FontWeight.w400),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _sumRow(String label, String value, {TextStyle? valueStyle}) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: PaperSize.row),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            Expanded(child: Text(label, style: context.text.value)),
            const SizedBox(width: 8),
            Text(value, style: valueStyle ?? context.text.numeric(context.text.value).copyWith(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final colors = context.colors;
    final money = moneyOf(context, ref);
    final today = companyToday(ref);
    ref.listen(dataChangesProvider, (_, _) => _load());
    final employees = _employees;
    final period = Period(mode: PeriodMode.week, today: today, anchor: _monday);
    final dates = weekDates(_monday);
    final savedDays = savedTimesheetDays(_days);
    final rows = timesheetEmployees(employees ?? const [], _days);
    final pending = pendingCells(rows, dates, today, savedDays);
    final withoutRate = namesWithoutRate(pending);
    final balances = {for (final balance in _balances) balance.employeeId: balance.balanceMinor};
    final startDate = ref.watch(accountProvider).value?.company?.trackingStartOn;
    final noteStyle = context.text.note.copyWith(color: colors.muted);

    return PaperPage(
      onRefresh: _load,
      bottomSpace: 24,
      children: [
        PaperTopBar(
          title: texts.payrollIndexTitle,
          onBack: () => context.go('/more'),
          trailing: LinkText(label: texts.payrollIndexEmployees, onTap: () => context.go('/more/employees')),
        ),
        _weekNav(period),
        if (_hasFailed)
          LoadFailed(onRetry: _load)
        else if (employees == null)
          const SkeletonRows()
        else if (rows.isEmpty)
          FirstRunBlock(
            title: texts.payrollIndexEmptyTitle,
            text: texts.payrollIndexEmptyText,
            actionLabel: texts.payrollIndexAddEmployee,
            onAction: () => context.push('/more/employees/new'),
          )
        else ...[
          PaperBlock(
            children: [
              _dayHeads(dates, today),
              for (final employee in rows)
                WeekRow(
                  title: employee.name,
                  total: money.format(sumConfirmedPay(_days.where((day) => day.employeeId == employee.id))),
                  onTitleTap: () => context.push('/more/employees/${employee.id}'),
                  cells: [
                    for (final date in dates)
                      Builder(
                        builder: (context) {
                          final cell = timesheetCell(employee, date, savedDays);
                          return WeekCell(
                            icon: cell == null ? null : timesheetStatusIcon(cell.status),
                            state: _cellState(cell, date, today),
                            hasBonus: cell?.hasBonus ?? false,
                            label: _cellLabel(employee, date, cell),
                            onTap: () => _openDay(employee, date),
                          );
                        },
                      ),
                  ],
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
            child: Wrap(
              spacing: 12,
              runSpacing: 2,
              children: [
                for (final status in timesheetStatuses)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(timesheetStatusIcon(status), size: 14, color: colors.muted),
                      const SizedBox(width: 4),
                      Text(timesheetStatusesText(texts, status) ?? status, style: context.text.caption.copyWith(color: colors.muted)),
                    ],
                  ),
              ],
            ),
          ),
          Padding(padding: const EdgeInsets.fromLTRB(4, 6, 4, 0), child: Text(texts.payrollIndexHint, style: noteStyle)),
          if (startDate != null && _monday.compareTo(startDate) < 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
              child: Text(
                texts.payrollIndexBeforeStart(formatWorkDate(context.localeCode, startDate, hasDay: true, month: MonthStyle.short, hasYear: true)),
                style: noteStyle,
              ),
            ),
          const SizedBox(height: PaperSize.blockGap),
          PaperBlock(
            children: [
              _sumRow(texts.payrollIndexWeekPay, money.format(sumConfirmedPay(_days)), valueStyle: context.text.periodTotal),
              if (withoutRate.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Text(texts.payrollIndexNoRate(withoutRate.join(', ')), style: context.text.note.copyWith(color: colors.danger)),
                ),
              if (pending.isNotEmpty) ...[
                _sumRow(texts.payrollIndexPending, '${pending.length}'),
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: PrimaryButton(
                    label: texts.payrollIndexConfirmWeek,
                    icon: LucideIcons.checkCheck,
                    isLoading: _isConfirming,
                    onPressed: withoutRate.isEmpty ? _confirmWeek : null,
                  ),
                ),
              ] else
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: PaperSize.row),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        Expanded(child: Text(texts.payrollIndexAllConfirmed, style: context.text.label.copyWith(color: colors.muted))),
                        const SizedBox(width: 8),
                        Icon(LucideIcons.checkCheck, size: 20, color: colors.muted),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          SectionHead(title: texts.payrollIndexPayTitle),
          PaperBlock(
            children: [
              for (final employee in rows)
                Builder(
                  builder: (context) {
                    final balance = balances[employee.id] ?? 0;
                    return Container(
                      constraints: const BoxConstraints(minHeight: 54),
                      padding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(employee.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.listTitleStrong),
                                Text(
                                  balance < 0 ? texts.payrollIndexAdvance(money.format(-balance)) : texts.payrollIndexWeOwe(money.format(balance)),
                                  style: context.text.numeric(context.text.note).copyWith(color: colors.muted),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          SmallButton(label: texts.payrollIndexPay, onPressed: () => _pay(employee, balance)),
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),
        ],
      ],
    );
  }
}
