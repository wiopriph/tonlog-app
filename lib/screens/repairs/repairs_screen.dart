import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/changes.dart';
import '../../data/expenses.dart';
import '../../data/work.dart';
import '../../l10n/l10n.dart';
import '../../logic/equipment.dart';
import '../../logic/expenses.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';
import 'repair_list.dart';

/// Open and finished repairs with their cost.
class RepairsScreen extends ConsumerStatefulWidget {
  const RepairsScreen({super.key});

  @override
  ConsumerState<RepairsScreen> createState() => _RepairsScreenState();
}

class _RepairsScreenState extends ConsumerState<RepairsScreen> {
  List<Equipment> _machines = const [];
  List<Repair> _repairs = const [];
  Map<String, int> _costs = const {};
  bool _hasLoaded = false;
  bool _hasFailed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = ref.read(expensesDataProvider);
    try {
      final (machines, repairs, costs) = await (ref.read(workDataProvider).machines(), data.repairs(), data.allRepairCosts()).wait;
      if (mounted) {
        setState(() {
          _machines = machines;
          _repairs = repairs;
          _costs = costs;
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

  Future<void> _add() async {
    final saved = await context.push<Repair>('/expenses/repairs/new');
    if (saved != null && mounted) {
      context.push('/expenses/repairs/${saved.id}');
    }
  }

  Widget _title(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
      child: Text(text, style: context.text.caption.copyWith(color: context.colors.muted)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final colors = context.colors;
    ref.listen(dataChangesProvider, (_, _) => _load());
    final openRepairs = [
      for (final repair in _repairs)
        if (repair.isOpen) repair,
    ];
    final completedRepairs = [
      for (final repair in _repairs)
        if (!repair.isOpen) repair,
    ];
    void open(Repair repair) => context.push('/expenses/repairs/${repair.id}');
    return PaperPage(
      onRefresh: _load,
      bottomSpace: 24,
      children: [
        PaperTopBar(
          title: texts.repairsIndexTitle,
          onBack: () => context.go('/expenses'),
          trailing: SmallButton(label: texts.commonAdd, icon: LucideIcons.plus, onPressed: _add),
        ),
        if (_hasFailed)
          LoadFailed(onRetry: _load)
        else if (!_hasLoaded)
          const SkeletonRows()
        else if (_repairs.isEmpty)
          PaperBlock(
            padding: const EdgeInsets.all(12),
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(texts.repairsIndexEmptyTitle, style: context.text.value.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(texts.repairsIndexEmptyText, style: context.text.label.copyWith(color: colors.muted)),
                ],
              ),
            ],
          )
        else ...[
          if (openRepairs.isNotEmpty) ...[
            _title(texts.repairsIndexOpenTitle),
            RepairList(repairs: openRepairs, costs: _costs, machines: _machines, onOpen: open),
          ],
          if (completedRepairs.isNotEmpty) ...[
            if (openRepairs.isNotEmpty) const SizedBox(height: PaperSize.blockGap),
            _title(texts.repairsIndexCompletedTitle),
            RepairList(repairs: completedRepairs, costs: _costs, machines: _machines, onOpen: open),
          ],
        ],
      ],
    );
  }
}
