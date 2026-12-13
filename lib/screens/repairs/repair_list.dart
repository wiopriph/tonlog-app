import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/money.dart';
import '../../l10n/l10n.dart';
import '../../logic/equipment.dart';
import '../../logic/expense_format.dart';
import '../../logic/expenses.dart';
import '../../widgets/paper.dart';

/// Repairs as rows of one block. costs maps a repair to the sum of its expenses; pass machines to show the machine name.
class RepairList extends ConsumerWidget {
  const RepairList({super.key, required this.repairs, required this.costs, required this.onOpen, this.machines});

  final List<Repair> repairs;
  final Map<String, int> costs;
  final ValueChanged<Repair> onOpen;
  final List<Equipment>? machines;

  String? _machineName(Repair repair) {
    for (final machine in machines ?? const <Equipment>[]) {
      if (machine.id == repair.equipmentId) {
        return machine.name;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = context.texts;
    final money = moneyOf(context, ref);
    final today = companyToday(ref);
    return PaperBlock(
      children: [
        for (final repair in repairs)
          RecordRow(
            title: repair.title,
            subtitle: [?_machineName(repair), formatRepairPeriod(texts, repair, today)].join(' · '),
            value: money.format(costs[repair.id] ?? 0),
            stateText: repair.isOpen ? texts.repairsOpen : null,
            onTap: () => onOpen(repair),
          ),
      ],
    );
  }
}
