import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/money.dart';
import '../../l10n/l10n.dart';
import '../../logic/payment_format.dart';
import '../../logic/payments.dart';
import '../../widgets/paper.dart';

/// Payments as rows of one block. partyNames maps a contact or employee id to its name;
/// isPartyHidden is for a contact card or a purchase, where every row belongs to the same party.
class PaymentList extends ConsumerWidget {
  const PaymentList({
    super.key,
    required this.payments,
    required this.onOpen,
    this.partyNames = const {},
    this.expenseDescriptions = const {},
    this.isPartyHidden = false,
  });

  final List<Payment> payments;
  final ValueChanged<Payment> onOpen;
  final Map<String, String> partyNames;
  final Map<String, String> expenseDescriptions;
  final bool isPartyHidden;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = context.texts;
    final money = moneyOf(context, ref);
    return PaperBlock(
      children: [
        for (final payment in payments)
          Builder(
            builder: (context) {
              final expenseText = expenseDescriptions[payment.expenseId];
              return RecordRow(
                title: paymentTitle(
                  texts,
                  payment,
                  partyName: partyNames[payment.employeeId ?? payment.contactId],
                  expenseText: expenseText,
                  isPartyHidden: isPartyHidden,
                ),
                subtitle: paymentDetails(texts, context.localeCode, payment, expenseText: expenseText, isPartyHidden: isPartyHidden),
                value: '${payment.isOut ? '-' : '+'}${money.format(payment.amountMinor)}',
                stateText: payment.needsReview ? texts.commonNeedsReview : null,
                state: payment.needsReview ? RecordState.review : RecordState.plain,
                onTap: () => onOpen(payment),
              );
            },
          ),
      ],
    );
  }
}

/// A payment that came with an expense is changed through that expense.
String paymentLocation(Payment payment) {
  final expenseId = payment.expenseId;
  return payment.isAuto && expenseId != null ? '/expenses/entry/$expenseId' : '/money/entry/${payment.id}';
}
