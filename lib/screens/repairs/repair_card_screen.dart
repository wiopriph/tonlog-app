import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/changes.dart';
import '../../data/expenses.dart';
import '../../data/money.dart';
import '../../data/work.dart';
import '../../l10n/l10n.dart';
import '../../logic/attachments.dart';
import '../../logic/expense_format.dart';
import '../../logic/expenses.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';
import '../expenses/expense_list.dart';
import 'repair_form_screen.dart';

/// The card of a repair for reading: its cost, machine, dates, expenses and photos.
class RepairCardScreen extends ConsumerStatefulWidget {
  const RepairCardScreen({super.key, required this.repairId});

  final String repairId;

  @override
  ConsumerState<RepairCardScreen> createState() => _RepairCardScreenState();
}

class _RepairCardScreenState extends ConsumerState<RepairCardScreen> {
  Repair? _repair;
  List<Expense> _expenses = const [];
  Map<String, int> _paidAmounts = const {};
  String _machineName = '';
  bool _hasLoaded = false;
  bool _hasFailed = false;
  bool _isClosing = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_isClosing) {
      return;
    }
    final data = ref.read(expensesDataProvider);
    try {
      final (repair, expenses) = await (data.repair(widget.repairId), data.repairExpenses(widget.repairId)).wait;
      final paidAmounts = await data.paidAmounts(expenses);
      final machine = repair == null ? null : await ref.read(workDataProvider).machine(repair.equipmentId);
      if (mounted) {
        setState(() {
          _repair = repair;
          _expenses = expenses;
          _paidAmounts = paidAmounts;
          _machineName = machine?.name ?? '';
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

  void _back() => context.canPop() ? context.pop() : context.go('/expenses/repairs');

  Future<void> _edit() async {
    final result = await context.push<Object>('/expenses/repairs/${widget.repairId}/edit', extra: _repair);
    if (!mounted || result is! RepairFormResult) {
      return;
    }
    if (result.isDeleted) {
      _isClosing = true;
      _back();
    } else {
      setState(() => _repair = result.repair);
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final colors = context.colors;
    final money = moneyOf(context, ref);
    ref.listen(dataChangesProvider, (_, _) => _load());
    final repair = _repair;
    if (repair == null) {
      return PaperPage(
        children: [
          PaperTopBar(title: texts.repairsIdTitle, onBack: _back),
          if (_hasFailed) LoadFailed(onRetry: _load) else if (_hasLoaded) EmptyLine(text: texts.errorsRepairNotFound) else const SkeletonRows(),
        ],
      );
    }
    return PaperPage(
      onRefresh: _load,
      bottomSpace: 24,
      children: [
        PaperTopBar(title: repair.title, onBack: _back, trailing: LinkText(label: texts.repairsIdEdit, onTap: _edit)),
        PaperBlock(
          children: [
            Container(
              constraints: const BoxConstraints(minHeight: PaperSize.row),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(child: Text(texts.repairsIdCost, style: context.text.label.copyWith(color: colors.muted))),
                  Text(money.format(sumExpenses(_expenses)), style: context.text.periodTotal),
                ],
              ),
            ),
            Tap(
              // The machine card lives in another section of the bottom menu.
              onTap: () => context.go('/more/equipment/${repair.equipmentId}'),
              child: SizedBox(
                height: PaperSize.row,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      SizedBox(width: PaperSize.labelWidth, child: Text(texts.repairsIdMachine, style: context.text.label.copyWith(color: colors.muted))),
                      const SizedBox(width: 8),
                      Expanded(child: Text(_machineName, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.value)),
                      Icon(LucideIcons.chevronRight, size: 18, color: colors.muted),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Text(formatRepairPeriod(texts, repair, companyToday(ref)), style: context.text.label),
            ),
            if (repair.description.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Text(repair.description, style: context.text.label),
              ),
          ],
        ),
        SectionHead(
          title: texts.repairsIdExpenses,
          addLabel: texts.repairsIdAddExpense,
          onAdd: () => context.push('/expenses/new?repair=${repair.id}'),
        ),
        if (_expenses.isNotEmpty)
          ExpenseList(expenses: _expenses, paidAmounts: _paidAmounts, onOpen: (expense) => context.push('/expenses/entry/${expense.id}'))
        else
          EmptyLine(text: texts.repairsIdNoExpenses),
        const SizedBox(height: PaperSize.blockGap),
        AttachmentsBlock(child: AttachmentList(parent: AttachmentParent.repair(repair.id))),
      ],
    );
  }
}
