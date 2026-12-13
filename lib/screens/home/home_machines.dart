import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/money.dart';
import '../../l10n/l10n.dart';
import '../../logic/dashboard.dart';
import '../../logic/work_format.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';

/// Machines of the period with the rows that tie them to the company result:
/// company result = machine results + charged without a machine - shared expenses.
class HomeMachines extends ConsumerStatefulWidget {
  const HomeMachines({
    super.key,
    required this.summary,
    required this.onOpenMachine,
    required this.onOpenChargedShared,
    required this.onOpenSharedPurchases,
    required this.onOpenSalary,
  });

  final DashboardSummary summary;
  final ValueChanged<String> onOpenMachine;
  final VoidCallback onOpenChargedShared;
  final VoidCallback onOpenSharedPurchases;
  final VoidCallback onOpenSalary;

  @override
  ConsumerState<HomeMachines> createState() => _HomeMachinesState();
}

class _HomeMachinesState extends ConsumerState<HomeMachines> {
  MachineSort _sort = MachineSort.name;
  bool _isDescending = false;

  String _sortLabel(AppLocalizations texts, MachineSort key) {
    return switch (key) {
      MachineSort.name => texts.dashboardMachinesColumnsName,
      MachineSort.workDays => texts.dashboardMachinesColumnsWorkDays,
      MachineSort.minutes => texts.dashboardMachinesColumnsMinutes,
      MachineSort.trips => texts.dashboardMachinesColumnsTrips,
      MachineSort.charged => texts.dashboardMachinesColumnsCharged,
      MachineSort.expenses => texts.dashboardMachinesColumnsExpenses,
      MachineSort.perDay => texts.dashboardMachinesColumnsPerDay,
      MachineSort.result => texts.dashboardMachinesColumnsResult,
    };
  }

  Future<void> _chooseSort() async {
    final texts = context.texts;
    final result = await showPicker(
      context,
      title: texts.dashboardMachinesSortBy,
      value: _sort.name,
      items: [for (final key in MachineSort.values) PickerItem(value: key.name, label: _sortLabel(texts, key))],
    );
    final chosen = result?.value;
    if (chosen == null || !mounted) {
      return;
    }
    final key = MachineSort.values.byName(chosen);
    setState(() {
      _sort = key;
      _isDescending = startsDescending(key);
    });
  }

  String _workParts(AppLocalizations texts, DashboardMachine machine) {
    return [
      if (machine.isArchived) texts.dashboardMachinesArchived else if (machine.isExternal) texts.dashboardMachinesExternal,
      texts.dashboardMachinesWorkDays('${machine.workDays}'),
      if (machine.minutes > 0) texts.dashboardMachinesHours(formatDuration(texts, machine.minutes)),
      if (machine.trips > 0) texts.dashboardMachinesTrips('${machine.trips}'),
    ].join(' · ');
  }

  Widget _machineRow(DashboardMachine machine, Money money) {
    final texts = context.texts;
    final colors = context.colors;
    final result = machineResult(machine);
    final noteStyle = context.text.numeric(context.text.note).copyWith(color: colors.muted);
    final amountStyle = context.text.numeric(context.text.value).copyWith(fontWeight: FontWeight.w500);
    return Tap(
      onTap: () => widget.onOpenMachine(machine.equipmentId),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(child: Text(machine.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.value.copyWith(fontWeight: FontWeight.w500))),
                const SizedBox(width: 12),
                Text(money.format(result), style: amountStyle.copyWith(color: result < 0 ? colors.danger : colors.ink)),
              ],
            ),
            Text(_workParts(texts, machine), maxLines: 1, overflow: TextOverflow.ellipsis, style: noteStyle),
            if (machine.chargedMinor > 0 || machine.expensesMinor > 0)
              Text(
                texts.dashboardMachinesMoneyLine(money.format(machine.chargedMinor), money.format(machine.expensesMinor)),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: noteStyle,
              ),
          ],
        ),
      ),
    );
  }

  Widget _quietLink(String label, VoidCallback onTap) {
    final colors = context.colors;
    return Tap(
      onTap: onTap,
      minSize: 28,
      child: Text(
        label,
        style: context.text.numeric(context.text.note).copyWith(color: colors.muted, decoration: TextDecoration.underline, decorationColor: colors.faint),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final colors = context.colors;
    final money = moneyOf(context, ref);
    final summary = widget.summary;
    final rows = sortMachines(summary.machines, _sort, isDescending: _isDescending);
    final shared = summary.sharedExpensesMinor;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 0, 4),
          child: Row(
            children: [
              Expanded(child: Text(texts.homeMachines, style: context.text.caption.copyWith(color: colors.muted))),
              FilterChipButton(label: _sortLabel(texts, _sort), icon: LucideIcons.arrowDownUp, isSelected: false, hasArrow: true, onTap: _chooseSort),
            ],
          ),
        ),
        if (rows.isNotEmpty) ...[
          PaperBlock(children: [for (final machine in rows) _machineRow(machine, money)]),
          const SizedBox(height: PaperSize.blockGap),
        ],
        PaperBlock(
          children: [
            SumRow(
              label: texts.dashboardMachinesChargedShared,
              hint: texts.dashboardMachinesChargedSharedHelp,
              value: money.format(summary.chargedSharedMinor),
              onTap: widget.onOpenChargedShared,
            ),
            Container(
              constraints: const BoxConstraints(minHeight: PaperSize.row),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(texts.dashboardMachinesSharedExpenses, style: context.text.value),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            _quietLink('${texts.dashboardMachinesSharedPurchases(money.format(summary.purchasesSharedMinor))}, ', widget.onOpenSharedPurchases),
                            _quietLink(texts.dashboardMachinesSharedSalary(money.format(summary.salaryMinor)), widget.onOpenSalary),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // The sum lines up with the rows that end with an arrow.
                  Padding(
                    padding: const EdgeInsets.only(right: 26),
                    child: Text(money.format(shared > 0 ? -shared : 0), style: context.text.numeric(context.text.value).copyWith(fontWeight: FontWeight.w500)),
                  ),
                ],
              ),
            ),
            SumRow(
              label: texts.dashboardMachinesCompanyResult,
              hint: texts.dashboardMachinesCompanyFormula(money.format(summary.chargedSharedMinor), money.format(summary.machinesResultMinor), money.format(shared)),
              value: money.format(summary.resultMinor),
              isDanger: summary.resultMinor < 0,
            ),
          ],
        ),
      ],
    );
  }
}
