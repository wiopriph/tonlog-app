import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/changes.dart';
import '../../data/expenses.dart';
import '../../data/money.dart';
import '../../data/payments.dart';
import '../../l10n/l10n.dart';
import '../../logic/expenses.dart';
import '../../logic/formats.dart';
import '../../logic/payments.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';

typedef _DebtSection = ({String title, String empty, String advance, String Function(String amount) advances, List<DebtRow> rows, bool isContact});

/// Who owes the company and whom the company owes. onDate shows the debts as they stood at the end of that day.
class DebtsScreen extends ConsumerStatefulWidget {
  const DebtsScreen({super.key, this.onDate});

  final String? onDate;

  @override
  ConsumerState<DebtsScreen> createState() => _DebtsScreenState();
}

class _DebtsScreenState extends ConsumerState<DebtsScreen> {
  List<Contact> _contacts = const [];
  List<ContactBalance> _balances = const [];
  List<EmployeeOption> _employees = const [];
  Map<String, int> _employeeBalances = const {};
  bool _hasLoaded = false;
  bool _hasFailed = false;

  // Only a day before today is a past date; anything else shows the debts of today.
  String? get _onDate {
    final onDate = widget.onDate;
    return onDate != null && onDate.compareTo(companyToday(ref)) < 0 ? onDate : null;
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(DebtsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.onDate != widget.onDate) {
      _load();
    }
  }

  Future<void> _load() async {
    final data = ref.read(paymentsDataProvider);
    final onDate = _onDate;
    try {
      final (contacts, balances, employees, employeeBalances) = await (
        ref.read(expensesDataProvider).contacts(),
        data.contactBalances(on: onDate),
        data.employees(),
        data.employeeBalances(on: onDate),
      ).wait;
      if (mounted) {
        setState(() {
          _contacts = contacts;
          _balances = balances;
          _employees = employees;
          _employeeBalances = employeeBalances;
          _hasLoaded = true;
          _hasFailed = false;
        });
      }
    } on Object {
      if (mounted) {
        setState(() => _hasFailed = !_hasLoaded);
      }
    }
  }

  Widget _section(_DebtSection section, Money money) {
    final colors = context.colors;
    final advances = advanceTotal(section.rows);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(child: Text(section.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.listTitleStrong)),
              const SizedBox(width: 12),
              Text(money.format(debtTotal(section.rows)), style: context.text.periodTotal),
            ],
          ),
        ),
        if (section.rows.isNotEmpty)
          PaperBlock(
            children: [
              for (final row in section.rows)
                Tap(
                  // The card of an employee comes with the timesheet stage.
                  onTap: section.isContact ? () => context.go('/more/contacts/${row.id}') : null,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: PaperSize.row),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: Row(
                      children: [
                        Expanded(child: Text(row.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.value)),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(money.format(row.amountMinor.abs()), style: context.text.numeric(context.text.listTitleStrong)),
                            if (row.amountMinor < 0) Text(section.advance, style: context.text.note.copyWith(color: colors.muted)),
                          ],
                        ),
                        if (section.isContact) ...[
                          const SizedBox(width: 8),
                          Icon(LucideIcons.chevronRight, size: 18, color: colors.faint),
                        ],
                      ],
                    ),
                  ),
                ),
            ],
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(section.empty, style: context.text.label.copyWith(color: colors.muted)),
          ),
        if (advances > 0)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
            child: Text(section.advances(money.format(advances)), style: context.text.note.copyWith(color: colors.muted)),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final colors = context.colors;
    final money = moneyOf(context, ref);
    ref.listen(dataChangesProvider, (_, _) => _load());
    final onDate = _onDate;
    final contactNames = {for (final contact in _contacts) contact.id: contact.name};
    final employeeNames = {for (final employee in _employees) employee.id: employee.name};
    final sections = <_DebtSection>[
      (
        title: texts.debtsReceivableTitle,
        empty: texts.debtsReceivableEmpty,
        advance: texts.debtsReceivableAdvance,
        advances: texts.debtsReceivableAdvances,
        rows: debtRows({for (final balance in _balances) balance.contactId: balance.receivableMinor}, contactNames),
        isContact: true,
      ),
      (
        title: texts.debtsPayableTitle,
        empty: texts.debtsPayableEmpty,
        advance: texts.debtsPayableAdvance,
        advances: texts.debtsPayableAdvances,
        rows: debtRows({for (final balance in _balances) balance.contactId: balance.payableMinor}, contactNames),
        isContact: true,
      ),
      // Shown once the company has employees, so a company without staff keeps two lists.
      if (_employees.isNotEmpty)
        (
          title: texts.debtsStaffTitle,
          empty: texts.debtsStaffEmpty,
          advance: texts.debtsStaffAdvance,
          advances: texts.debtsStaffAdvances,
          rows: debtRows(_employeeBalances, employeeNames),
          isContact: false,
        ),
    ];
    return PaperPage(
      onRefresh: _load,
      bottomSpace: 24,
      children: [
        PaperTopBar(title: texts.debtsTitle, onBack: () => context.go('/money')),
        if (onDate != null)
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      texts.debtsOnDate(formatWorkDate(context.localeCode, onDate, hasDay: true, month: MonthStyle.short, hasYear: true)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.listTitleStrong,
                    ),
                  ),
                  LinkText(label: texts.debtsShowToday, onTap: () => context.go('/money/debts')),
                ],
              ),
            ),
          ),
        if (_hasFailed)
          LoadFailed(onRetry: _load)
        else if (!_hasLoaded)
          const SkeletonRows()
        else ...[
          for (final section in sections) _section(section, money),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
            child: Text(texts.debtsHelp, style: context.text.note.copyWith(color: colors.muted)),
          ),
        ],
      ],
    );
  }
}
