import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/changes.dart';
import '../../data/expenses.dart';
import '../../data/money.dart';
import '../../data/orders.dart';
import '../../l10n/l10n.dart';
import '../../logic/expenses.dart';
import '../../logic/order_format.dart';
import '../../logic/orders.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';
import 'order_form_screen.dart';
import 'order_row.dart';

/// Active and completed orders: the client, the rate, the debt and the work that is not charged yet.
class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  List<Order>? _orders;
  List<Contact> _contacts = const [];
  Map<String, OrderBalance> _balances = const {};
  bool _hasFailed = false;
  bool _isCompletedShown = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = ref.read(ordersDataProvider);
    try {
      final (orders, contacts, balances) = await (data.orders(), ref.read(expensesDataProvider).contacts(), data.balances()).wait;
      if (mounted) {
        setState(() {
          _orders = orders;
          _contacts = contacts;
          _balances = balances;
          _hasFailed = false;
        });
      }
    } on Object {
      if (mounted) {
        setState(() => _hasFailed = _orders == null);
      }
    }
  }

  Future<void> _add() async {
    final result = await context.push<OrderFormResult>('/more/orders/new');
    final saved = result?.order;
    if (saved != null && mounted) {
      context.push('/more/orders/${saved.id}');
    }
  }

  String _summary(Order order, Money money) {
    final texts = context.texts;
    String? contactName;
    for (final contact in _contacts) {
      if (contact.id == order.contactId) {
        contactName = contact.name;
      }
    }
    final price = order.unitPriceMinor;
    return [
      // The default name already starts with the client.
      if (contactName != null && !order.title.contains(contactName)) contactName,
      formatRate(texts, order.pricingMethod, price == null || price == 0 ? null : money.format(price)),
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final colors = context.colors;
    final money = moneyOf(context, ref);
    ref.listen(dataChangesProvider, (_, _) => _load());
    final orders = _orders;
    final completedCount = orders?.where((order) => order.isCompleted).length ?? 0;
    final visibleOrders = [
      for (final order in orders ?? const <Order>[])
        if (order.isCompleted == _isCompletedShown) order,
    ];
    final noteStyle = context.text.note.copyWith(color: colors.muted);
    return PaperPage(
      onRefresh: _load,
      bottomSpace: 24,
      children: [
        PaperTopBar(
          title: texts.ordersIndexTitle,
          onBack: () => context.go('/more'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              LinkText(label: texts.ordersIndexCharges, onTap: () => context.go('/more/charges')),
              const SizedBox(width: 4),
              SmallButton(label: texts.commonAdd, icon: LucideIcons.plus, onPressed: _add),
            ],
          ),
        ),
        if (_hasFailed)
          LoadFailed(onRetry: _load)
        else if (orders == null)
          const SkeletonRows()
        else if (orders.isEmpty)
          PaperBlock(
            padding: const EdgeInsets.all(12),
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(texts.ordersIndexEmptyTitle, style: context.text.value.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(texts.ordersIndexEmptyText, style: context.text.label.copyWith(color: colors.muted)),
                ],
              ),
            ],
          )
        else ...[
          SecondaryButton(label: texts.ordersIndexChargeWeek, icon: LucideIcons.receiptText, onPressed: () => context.go('/more/charges-week')),
          const SizedBox(height: PaperSize.blockGap),
          if (visibleOrders.isNotEmpty) ...[
            PaperBlock(
              children: [
                for (final order in visibleOrders)
                  Builder(
                    builder: (context) {
                      final balance = _balances[order.id];
                      final debt = balance?.balanceMinor ?? 0;
                      final unchargedCount = balance?.unchargedCount ?? 0;
                      return OrderRow(
                        title: order.title,
                        lines: [_summary(order, money), if (unchargedCount > 0) texts.ordersUncharged('$unchargedCount')],
                        amount: debt == 0 ? null : money.format(debt.abs()),
                        amountLabel: debt > 0 ? texts.ordersIndexOwes : texts.ordersIndexAdvance,
                        onTap: () => context.push('/more/orders/${order.id}'),
                      );
                    },
                  ),
              ],
            ),
            Padding(padding: const EdgeInsets.fromLTRB(4, 6, 4, 0), child: Text(texts.ordersIndexAmountHelp, style: noteStyle)),
          ] else
            EmptyLine(text: _isCompletedShown ? texts.ordersIndexNoCompleted : texts.ordersIndexNoActive),
          if (completedCount > 0 || _isCompletedShown)
            Align(
              alignment: Alignment.centerLeft,
              child: LinkText(
                label: _isCompletedShown ? texts.ordersIndexShowActive : texts.ordersIndexShowCompleted('$completedCount'),
                onTap: () => setState(() => _isCompletedShown = !_isCompletedShown),
              ),
            ),
        ],
      ],
    );
  }
}
