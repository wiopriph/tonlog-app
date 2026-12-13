import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../logic/dashboard.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';

/// The weekly check: every task shows a count and opens the list where it is cleared.
class HomeTasks extends StatelessWidget {
  const HomeTasks({super.key, required this.tasks, required this.onOpen});

  final DashboardTasks tasks;
  final ValueChanged<TaskKind> onOpen;

  String _label(AppLocalizations texts, TaskKind kind) {
    return switch (kind) {
      TaskKind.reviewWork => texts.dashboardTasksReviewWork,
      TaskKind.reviewExpenses => texts.dashboardTasksReviewExpenses,
      TaskKind.reviewPayments => texts.dashboardTasksReviewPayments,
      TaskKind.reviewCharges => texts.dashboardTasksReviewCharges,
      TaskKind.workNotCharged => texts.dashboardTasksWorkNotCharged,
      TaskKind.timesheet => texts.dashboardTasksTimesheet,
      TaskKind.startMissing => texts.dashboardTasksStartMissing,
      TaskKind.cashMissing => texts.dashboardTasksCashMissing,
    };
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final colors = context.colors;
    return PaperBlock(
      background: colors.reviewBg,
      frame: colors.reviewLine,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
              child: Row(
                children: [
                  Icon(LucideIcons.listChecks, size: 16, color: colors.reviewInk),
                  const SizedBox(width: 8),
                  Text(texts.dashboardTasksTitle, style: context.text.label.copyWith(color: colors.reviewInk)),
                ],
              ),
            ),
            for (final row in taskRows(tasks))
              Tap(
                onTap: () => onOpen(row.kind),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 44),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Row(
                    children: [
                      Expanded(child: Text(_label(texts, row.kind), style: context.text.value)),
                      if (row.count != null) ...[
                        const SizedBox(width: 8),
                        Text('${row.count}', style: context.text.numeric(context.text.value).copyWith(fontWeight: FontWeight.w600)),
                      ],
                      const SizedBox(width: 8),
                      Icon(LucideIcons.chevronRight, size: 18, color: colors.reviewInk),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
