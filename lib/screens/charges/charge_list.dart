import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/money.dart';
import '../../l10n/l10n.dart';
import '../../logic/equipment.dart';
import '../../logic/order_format.dart';
import '../../logic/orders.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';

/// Charges as rows of one block. Pass orders to name the order on each row: a contact card lists charges of several orders.
class ChargeList extends ConsumerWidget {
  const ChargeList({super.key, required this.charges, required this.onOpen, this.machines = const [], this.orders});

  final List<Charge> charges;
  final ValueChanged<Charge> onOpen;
  final List<Equipment> machines;
  final List<Order>? orders;

  String? _machineName(Charge charge) {
    for (final machine in machines) {
      if (machine.id == charge.equipmentId) {
        return machine.name;
      }
    }
    return null;
  }

  String? _orderTitle(Charge charge) {
    for (final order in orders ?? const <Order>[]) {
      if (order.id == charge.orderId) {
        return order.title;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = context.texts;
    final colors = context.colors;
    final locale = context.localeCode;
    final money = moneyOf(context, ref);
    final noteStyle = context.text.note.copyWith(color: colors.muted);
    return PaperBlock(
      children: [
        for (final charge in charges)
          Builder(
            builder: (context) {
              final machineName = _machineName(charge);
              final title = chargeTitle(texts, charge, orderTitle: _orderTitle(charge), machineName: machineName);
              final details = chargeDetails(texts, locale, charge, title: title, machineName: orders == null ? null : machineName);
              return Tap(
                onTap: () => onOpen(charge),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 52),
                  color: charge.needsReview ? colors.reviewBg : null,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.listTitleStrong),
                            Text(details, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.numeric(noteStyle)),
                            if (charge.reason.isNotEmpty) Text(texts.chargeListByHand(charge.reason), maxLines: 1, overflow: TextOverflow.ellipsis, style: noteStyle),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(money.format(charge.amountMinor), style: context.text.numeric(context.text.listTitleStrong)),
                          if (charge.needsReview)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Padding(padding: const EdgeInsets.only(right: 4), child: Icon(LucideIcons.pencil, size: 12, color: colors.reviewInk)),
                                Text(texts.commonNeedsReview, style: context.text.note.copyWith(color: colors.reviewInk)),
                              ],
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
