import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/account.dart';
import '../../data/attachments.dart';
import '../../data/changes.dart';
import '../../data/dashboard.dart';
import '../../data/expenses.dart';
import '../../data/money.dart';
import '../../data/orders.dart';
import '../../data/payments.dart';
import '../../l10n/l10n.dart';
import '../../logic/dashboard.dart';
import '../../logic/dates.dart';
import '../../logic/errors.dart';
import '../../logic/expense_format.dart';
import '../../logic/formats.dart';
import '../../logic/period.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';
import 'home_machines.dart';
import 'home_tasks.dart';

enum _AddChoice { work, expense, receipt, payment }

/// Home: the result of the period, what to check, money and debts, and the machines.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  PeriodMode _mode = PeriodMode.week;
  String? _anchor;
  DashboardSummary? _summary;
  bool _hasMachines = true;
  bool _hasFailed = false;
  int _loadRound = 0;

  Period get _period => Period(mode: _mode, today: companyToday(ref), anchor: _anchor);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final round = ++_loadRound;
    final data = ref.read(dashboardDataProvider);
    try {
      final (summary, hasMachines) = await (data.summary(_period), data.hasMachines()).wait;
      if (!mounted || round != _loadRound) {
        return;
      }
      setState(() {
        _summary = summary;
        _hasMachines = hasMachines;
        _hasFailed = false;
      });
    } on Object catch (error) {
      if (!mounted || round != _loadRound) {
        return;
      }
      if (_summary != null) {
        showPaperMessage(context, errorText(context.texts, error), isError: true);
      } else {
        setState(() => _hasFailed = true);
      }
    }
  }

  void _showPeriod(Period period) {
    setState(() {
      _mode = period.mode;
      _anchor = period.isCurrent ? null : period.from;
    });
    _load();
  }

  // Lists opened from a number keep the period shown here and drop their other filters.
  void _openCharges({String? equipmentId, bool isReviewOnly = false}) {
    ref.read(chargeFiltersProvider.notifier).set(ChargeFilters(mode: _mode, anchor: _anchor, equipmentId: equipmentId, isReviewOnly: isReviewOnly));
    context.go('/more/charges');
  }

  void _openExpenses({String? equipmentId, bool isReviewOnly = false}) {
    ref.read(expenseFiltersProvider.notifier).set(ExpenseFilters(mode: _mode, anchor: _anchor, equipmentId: equipmentId, isReviewOnly: isReviewOnly));
    context.go('/expenses');
  }

  void _openMoney({bool isReviewOnly = false}) {
    ref.read(moneyFiltersProvider.notifier).set(MoneyFilters(mode: _mode, anchor: _anchor, isReviewOnly: isReviewOnly));
    context.go('/money');
  }

  void _openPayroll(String day) => context.go('/more/payroll?week=${weekStart(day)}');

  void _openSalary() => _openPayroll(salaryDay(_period.to, companyToday(ref)));

  void _openDebts() {
    final summary = _summary;
    context.go(_period.isCurrent || summary == null ? '/money/debts' : '/money/debts?on=${summary.asOf}');
  }

  void _openMachine(String equipmentId) {
    final period = _period;
    final query = period.isCurrent ? 'period=${period.mode.name}' : 'period=${period.mode.name}&from=${period.from}';
    context.go('/more/equipment/$equipmentId?$query');
  }

  void _openTask(TaskKind kind) {
    final tasks = _summary?.tasks;
    if (tasks == null) {
      return;
    }
    final today = companyToday(ref);
    switch (kind) {
      case TaskKind.reviewWork:
        ref.read(workWeekRequestProvider.notifier).ask(weekStart(tasks.reviewWorkDate ?? today));
        context.go('/work');
      case TaskKind.reviewExpenses:
        ref.read(expenseFiltersProvider.notifier).set(const ExpenseFilters(isReviewOnly: true));
        context.go('/expenses');
      case TaskKind.reviewPayments:
        ref.read(moneyFiltersProvider.notifier).set(const MoneyFilters(isReviewOnly: true));
        context.go('/money');
      case TaskKind.reviewCharges:
        ref.read(chargeFiltersProvider.notifier).set(const ChargeFilters(isReviewOnly: true));
        context.go('/more/charges');
      case TaskKind.workNotCharged:
        context.go('/more/charges-week?week=${weekStart(tasks.workNotChargedDate ?? today)}');
      case TaskKind.timesheet:
        _openPayroll(tasks.timesheetDate ?? today);
      case TaskKind.startMissing || TaskKind.cashMissing:
        context.push('/more/settings');
    }
  }

  Future<void> _add() async {
    final texts = context.texts;
    final choice = await showPaperSheet<_AddChoice>(
      context,
      title: texts.dashboardAddMenuTitle,
      builder: (sheetContext) {
        Widget row(_AddChoice value, IconData icon, String label) {
          return DecoratedBox(
            decoration: BoxDecoration(border: Border(top: BorderSide(color: sheetContext.colors.line))),
            child: LinkRow(icon: icon, label: label, onTap: () => Navigator.of(sheetContext).pop(value)),
          );
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            row(_AddChoice.work, LucideIcons.calendarDays, texts.dashboardAddMenuWork),
            row(_AddChoice.expense, LucideIcons.receipt, texts.dashboardAddMenuExpense),
            row(_AddChoice.receipt, LucideIcons.camera, texts.dashboardAddMenuReceipt),
            row(_AddChoice.payment, LucideIcons.wallet, texts.dashboardAddMenuPayment),
          ],
        );
      },
    );
    if (choice == null || !mounted) {
      return;
    }
    switch (choice) {
      case _AddChoice.work:
        await context.push('/work/new');
      case _AddChoice.expense:
        await context.push('/expenses/new');
      case _AddChoice.receipt:
        final photo = await takePhoto(context, ref);
        if (photo != null && mounted) {
          ref.read(pendingReceiptProvider.notifier).set(photo);
          await context.push('/expenses/new');
        }
      case _AddChoice.payment:
        await context.push('/money/new');
    }
  }

  // Expenses are shown with a minus: the rows under the result add up to it.
  String _spent(Money money, int amountMinor) => money.format(amountMinor > 0 ? -amountMinor : 0);

  String _moneyHint(AppLocalizations texts, Money money, DashboardSummary summary) {
    final startDate = summary.trackingStartOn;
    if (!summary.isTracked) {
      final start = startDate == null ? '' : formatWorkDate(context.localeCode, startDate, hasDay: true, month: MonthStyle.short, hasYear: true);
      return texts.homeBeforeStart(start);
    }
    return texts.homeMoneyFlow(money.format(summary.moneyOutMinor), money.format(summary.moneyInMinor));
  }

  Widget _note(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
      child: Text(text, style: context.text.note.copyWith(color: context.colors.muted)),
    );
  }

  List<Widget> _content(DashboardSummary summary) {
    final texts = context.texts;
    final colors = context.colors;
    final money = moneyOf(context, ref);
    final period = _period;
    final today = companyToday(ref);
    final debts = summary.debts;
    final balance = summary.balanceMinor;
    // The year is named only when it is not the current one, so the row stays on one line.
    final asOf = formatWorkDate(context.localeCode, summary.asOf, hasDay: true, month: MonthStyle.short, hasYear: summary.asOf.substring(0, 4) != today.substring(0, 4));
    const gap = SizedBox(height: PaperSize.blockGap);
    return [
      PeriodNav(period: period, onChanged: _showPeriod),
      PaperBlock(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(texts.homeResultTitle, style: context.text.label.copyWith(color: colors.muted)),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    money.format(summary.resultMinor),
                    style: context.text.formAmount.copyWith(fontSize: 34, height: 40 / 34, color: summary.resultMinor < 0 ? colors.danger : colors.ink),
                  ),
                ),
              ],
            ),
          ),
          SumRow(label: texts.homeCharged, value: money.format(summary.chargedMinor), onTap: _openCharges),
          SumRow(
            label: texts.homePurchases,
            hint: summary.fuelLiters > 0 ? texts.homeFuelBought(formatLiters(texts, summary.fuelLiters)) : null,
            value: _spent(money, summary.purchasesMinor),
            onTap: _openExpenses,
          ),
          if (summary.hasSalary) SumRow(label: texts.homeSalary, hint: texts.homeSalaryHelp, value: _spent(money, summary.salaryMinor), onTap: _openSalary),
        ],
      ),
      _note(texts.homeResultHelp),
      if (taskRows(summary.tasks).isNotEmpty) ...[gap, HomeTasks(tasks: summary.tasks, onOpen: _openTask)],
      gap,
      PaperBlock(
        children: [
          SumRow(
            label: period.isCurrent ? texts.homeMoneyToday : texts.homeMoneyOn(asOf),
            hint: _moneyHint(texts, money, summary),
            value: balance != null ? money.format(balance) : texts.homeMoneyNotSet,
            onTap: _openMoney,
          ),
          if (debts != null) ...[
            SumRow(
              label: texts.homeDebtsReceivable,
              hint: debts.receivableAdvancesMinor > 0 ? texts.homeAdvancesReceivable(money.format(debts.receivableAdvancesMinor)) : null,
              value: money.format(debts.receivableMinor),
              onTap: _openDebts,
            ),
            SumRow(
              label: texts.homeDebtsPayable,
              hint: debts.payableAdvancesMinor > 0 ? texts.homeAdvancesPayable(money.format(debts.payableAdvancesMinor)) : null,
              value: money.format(debts.payableMinor),
              onTap: _openDebts,
            ),
            // Shown once the company has employees, so a company without staff keeps two lines.
            if (debts.hasStaff)
              SumRow(
                label: texts.homeDebtsStaff,
                hint: debts.staffAdvancesMinor > 0 ? texts.homeAdvancesStaff(money.format(debts.staffAdvancesMinor)) : null,
                value: money.format(debts.staffMinor),
                onTap: _openDebts,
              ),
          ],
        ],
      ),
      HomeMachines(
        summary: summary,
        onOpenMachine: _openMachine,
        onOpenChargedShared: () => _openCharges(equipmentId: chargesWithoutMachine),
        onOpenSharedPurchases: () => _openExpenses(equipmentId: sharedExpenses),
        onOpenSalary: _openSalary,
      ),
      _note(texts.homeMachinesHelp),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    ref.watch(accountProvider);
    ref.listen(dataChangesProvider, (_, _) => _load());
    final summary = _summary;
    return PaperPage(
      onRefresh: _load,
      children: [
        PaperTopBar(
          title: texts.homeTitle,
          trailing: summary != null && _hasMachines ? AddButton(label: texts.commonAdd, onPressed: _add) : null,
        ),
        if (summary == null && _hasFailed)
          LoadFailed(onRetry: _load)
        else if (summary == null)
          const SkeletonRows()
        else if (!_hasMachines)
          FirstRunBlock(
            title: texts.homeStartTitle,
            text: texts.homeStartText,
            actionLabel: texts.homeAddMachine,
            onAction: () => context.push('/more/equipment/new'),
          )
        else
          ..._content(summary),
      ],
    );
  }
}
