import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/changes.dart';
import '../../data/expenses.dart';
import '../../data/money.dart';
import '../../l10n/l10n.dart';
import '../../logic/equipment.dart';
import '../../logic/expense_format.dart';
import '../../logic/expenses.dart';
import '../../logic/period.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';
import '../repairs/repair_list.dart';

/// Machine card: costs and work days of the chosen period, and every repair of the machine.
class EquipmentCosts extends ConsumerStatefulWidget {
  const EquipmentCosts({super.key, required this.machine});

  final Equipment machine;

  @override
  ConsumerState<EquipmentCosts> createState() => _EquipmentCostsState();
}

class _EquipmentCostsState extends ConsumerState<EquipmentCosts> {
  late Period _period = Period(mode: PeriodMode.week, today: companyToday(ref));
  List<Expense> _expenses = const [];
  int _workDays = 0;
  List<Repair> _repairs = const [];
  Map<String, int> _repairCosts = const {};

  @override
  void initState() {
    super.initState();
    _loadPeriod();
    _loadRepairs();
  }

  Future<void> _loadPeriod() async {
    final period = _period;
    try {
      final costs = await ref.read(expensesDataProvider).machinePeriod(widget.machine.id, period);
      if (mounted && period.from == _period.from && period.mode == _period.mode) {
        setState(() {
          _expenses = costs.expenses;
          _workDays = costs.workDays;
        });
      }
    } on Object {
      if (mounted) {
        showPaperMessage(context, context.texts.errorsUnknown, isError: true);
      }
    }
  }

  Future<void> _loadRepairs() async {
    final data = ref.read(expensesDataProvider);
    try {
      final (repairs, costs) = await (data.machineRepairs(widget.machine.id), data.allRepairCosts()).wait;
      if (mounted) {
        setState(() {
          _repairs = repairs;
          _repairCosts = costs;
        });
      }
    } on Object {
      // The card still shows the machine; the next refresh loads the repairs again.
    }
  }

  // Like the web cabinet: a new repair opens its card.
  Future<void> _addRepair() async {
    final saved = await context.push<Object>('/expenses/repairs/new?equipment=${widget.machine.id}');
    if (saved is Repair && mounted) {
      context.go('/expenses/repairs/${saved.id}');
    }
  }

  void _showExpenses() {
    ref.read(expenseFiltersProvider.notifier).set(
      ExpenseFilters(mode: _period.mode, anchor: _period.isCurrent ? null : _period.from, equipmentId: widget.machine.id),
    );
    context.go('/expenses');
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final colors = context.colors;
    final money = moneyOf(context, ref);
    ref.listen(dataChangesProvider, (_, _) {
      _loadPeriod();
      _loadRepairs();
    });
    final total = sumExpenses(_expenses);
    final fuelExpenses = _expenses.where((expense) => expense.category == fuelCategory);
    final fuelLiters = sumLiters(fuelExpenses);
    final cells = [
      (texts.equipmentCostsExpenses, money.format(total)),
      (texts.equipmentCostsPerWorkDay, _workDays > 0 ? money.format((total / _workDays).round()) : '-'),
      (texts.equipmentCostsRepairsPart, money.format(sumExpenses(_expenses.where((expense) => expense.repairId != null)))),
      (texts.equipmentCostsFuelPart, [money.format(sumExpenses(fuelExpenses)), if (fuelLiters > 0) formatLiters(texts, fuelLiters)].join(' · ')),
    ];

    Widget cell((String, String) content) {
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(content.$1, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.note.copyWith(color: colors.muted)),
              Text(content.$2, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.numeric(context.text.listTitleStrong)),
            ],
          ),
        ),
      );
    }

    Widget pair(int first) {
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [cell(cells[first]), Container(width: 1, color: colors.line), cell(cells[first + 1])],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHead(title: texts.equipmentCostsTitle),
        PeriodNav(
          period: _period,
          onChanged: (period) {
            setState(() => _period = period);
            _loadPeriod();
          },
        ),
        PaperBlock(children: [pair(0), pair(2)]),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(texts.equipmentCostsWorkDays('$_workDays'), style: context.text.note.copyWith(color: colors.muted)),
              if (_expenses.isNotEmpty) ...[
                Text(' · ', style: context.text.note.copyWith(color: colors.muted)),
                LinkText(label: texts.equipmentCostsShowExpenses, style: context.text.note, onTap: _showExpenses),
              ],
            ],
          ),
        ),
        SectionHead(
          title: texts.equipmentCostsRepairs,
          onAdd: widget.machine.isArchived ? null : _addRepair,
        ),
        if (_repairs.isNotEmpty)
          RepairList(repairs: _repairs, costs: _repairCosts, onOpen: (repair) => context.go('/expenses/repairs/${repair.id}'))
        else
          EmptyLine(text: texts.equipmentCostsNoRepairs),
        const SizedBox(height: PaperSize.blockGap),
      ],
    );
  }
}
