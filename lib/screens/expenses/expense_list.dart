import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/money.dart';
import '../../l10n/l10n.dart';
import '../../logic/equipment.dart';
import '../../logic/expense_format.dart';
import '../../logic/expenses.dart';
import '../../logic/formats.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';

/// Expenses as rows of one block. paidAmounts tells paid, partly paid and unpaid purchases on credit apart.
class ExpenseList extends ConsumerWidget {
  const ExpenseList({
    super.key,
    required this.expenses,
    required this.onOpen,
    this.machines,
    this.paidAmounts = const {},
    this.attachmentCounts = const {},
  });

  final List<Expense> expenses;
  final ValueChanged<Expense> onOpen;
  final List<Equipment>? machines;
  final Map<String, int> paidAmounts;
  final Map<String, int> attachmentCounts;

  String? _machineName(Expense expense) {
    for (final machine in machines ?? const <Equipment>[]) {
      if (machine.id == expense.equipmentId) {
        return machine.name;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = context.texts;
    final colors = context.colors;
    final money = moneyOf(context, ref);
    return PaperBlock(
      children: [
        for (final expense in expenses)
          Builder(builder: (context) {
            final liters = expense.fuelLiters;
            final details = [
              formatWorkDate(context.localeCode, expense.expenseDate, hasDay: true, month: MonthStyle.short),
              ?_machineName(expense),
              expenseCategoriesText(texts, expense.category) ?? expense.category,
              if (liters != null && liters > 0) formatLiters(texts, liters),
            ].join(' · ');
            final amount = expense.amountMinor;
            final state = paymentState(expense, paidAmounts);
            final (stateText, stateColor) = expense.needsReview
                ? (texts.commonNeedsReview, colors.reviewInk)
                : switch (state) {
                    PaymentState.paid => (texts.expenseListPaid, colors.muted),
                    PaymentState.partlyPaid => (texts.expenseListLeft(money.format(leftToPay(expense, paidAmounts))), colors.danger),
                    PaymentState.unpaid => (texts.expenseListUnpaid, colors.danger),
                    null => (null, colors.muted),
                  };
            return Tap(
              onTap: () => onOpen(expense),
              child: Container(
                constraints: const BoxConstraints(minHeight: 52),
                color: expense.needsReview ? colors.reviewBg : null,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(expense.description, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.listTitleStrong),
                          Text(details, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.note.copyWith(color: colors.muted)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if ((attachmentCounts[expense.id] ?? 0) > 0)
                              Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: Icon(LucideIcons.paperclip, size: 16, color: colors.muted, semanticLabel: texts.expenseListHasFiles),
                              ),
                            Text(amount == null || amount == 0 ? '?' : money.format(amount), style: context.text.numeric(context.text.listTitleStrong)),
                          ],
                        ),
                        if (stateText != null)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (expense.needsReview) Padding(padding: const EdgeInsets.only(right: 4), child: Icon(LucideIcons.pencil, size: 12, color: stateColor)),
                              Text(stateText, style: context.text.numeric(context.text.note).copyWith(color: stateColor)),
                            ],
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}
