import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/account.dart';
import '../../data/changes.dart';
import '../../data/money.dart';
import '../../data/orders.dart';
import '../../data/payments.dart';
import '../../data/work.dart';
import '../../l10n/l10n.dart';
import '../../logic/equipment.dart';
import '../../logic/expenses.dart';
import '../../logic/formats.dart';
import '../../logic/order_format.dart';
import '../../logic/orders.dart';
import '../../logic/payments.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';
import '../charges/charge_list.dart';
import '../expenses/expense_list.dart';
import '../money/payment_list.dart';
import '../orders/order_form_screen.dart';
import '../orders/order_row.dart';

const _recentLimit = 20;

/// The card of a contact for reading: debts in both directions, the fields, orders with charges, purchases and payments.
class ContactCardScreen extends ConsumerStatefulWidget {
  const ContactCardScreen({super.key, required this.contactId});

  final String contactId;

  @override
  ConsumerState<ContactCardScreen> createState() => _ContactCardScreenState();
}

class _ContactCardScreenState extends ConsumerState<ContactCardScreen> {
  Contact? _contact;
  ContactBalance? _balance;
  List<Equipment> _machines = const [];
  List<Expense> _purchases = const [];
  List<Payment> _payments = const [];
  List<Order> _orders = const [];
  Map<String, OrderBalance> _orderBalances = const {};
  List<Charge> _charges = const [];
  bool _hasLoaded = false;
  bool _hasFailed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = ref.read(paymentsDataProvider);
    final ordersData = ref.read(ordersDataProvider);
    final startDate = ref.read(accountProvider).value?.company?.trackingStartOn;
    try {
      final (contact, balance, machines, purchases, payments, orders, orderBalances, charges) = await (
        data.contact(widget.contactId),
        data.contactBalance(widget.contactId),
        ref.read(workDataProvider).machines(),
        data.contactPurchases(widget.contactId),
        data.contactPayments(widget.contactId, startDate: startDate),
        ordersData.orders(contactId: widget.contactId),
        ordersData.balances(contactId: widget.contactId),
        ordersData.chargesOf(contactId: widget.contactId, startDate: startDate),
      ).wait;
      if (mounted) {
        setState(() {
          _contact = contact;
          _balance = balance;
          _machines = machines;
          _purchases = purchases;
          _payments = payments;
          _orders = orders;
          _orderBalances = orderBalances;
          _charges = charges;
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

  void _back() => context.canPop() ? context.pop() : context.go('/more/contacts');

  Future<void> _addOrder() async {
    final result = await context.push<OrderFormResult>('/more/orders/new?contact=${widget.contactId}');
    final saved = result?.order;
    if (saved != null && mounted) {
      context.push('/more/orders/${saved.id}');
    }
  }

  Future<void> _edit() async {
    final saved = await context.push<Contact>('/more/contacts/${widget.contactId}/edit', extra: _contact);
    if (saved != null && mounted) {
      setState(() => _contact = saved);
    }
  }

  Widget _debtSide({required String label, required int amountMinor, required String parts, required Money money, bool isDanger = false}) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(child: Text(label, style: context.text.value)),
              const SizedBox(width: 12),
              Text(money.format(amountMinor.abs()), style: context.text.periodTotal.copyWith(color: isDanger ? colors.danger : colors.ink)),
            ],
          ),
          Text(parts, style: context.text.numeric(context.text.note).copyWith(color: colors.muted)),
        ],
      ),
    );
  }

  Widget _balanceBlock(Contact contact, ContactBalance balance, Money money) {
    final texts = context.texts;
    final colors = context.colors;
    final net = balance.netMinor;
    final netLabel = net == 0 ? texts.contactsIdNetZero : (net > 0 ? texts.contactsIdNetOurs : texts.contactsIdNetTheirs);
    return PaperBlock(
      children: [
        _debtSide(
          label: balance.receivableMinor < 0 ? texts.contactsIdAdvanceFromContact : texts.contactsIdOwesUs,
          amountMinor: balance.receivableMinor,
          parts: texts.contactsIdReceivableParts(money.format(balance.chargedMinor), money.format(balance.openingReceivableMinor), money.format(balance.receivedMinor)),
          money: money,
        ),
        _debtSide(
          label: balance.payableMinor < 0 ? texts.contactsIdOurAdvance : texts.contactsIdWeOwe,
          amountMinor: balance.payableMinor,
          parts: texts.contactsIdPayableParts(money.format(balance.openingPayableMinor), money.format(balance.paidMinor), money.format(balance.purchasedMinor)),
          money: money,
          isDanger: balance.payableMinor > 0,
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Expanded(child: Text(netLabel, style: context.text.label.copyWith(color: colors.muted))),
                const SizedBox(width: 12),
                Text(money.format(net.abs()), style: context.text.numeric(context.text.label)),
              ],
            ),
          ),
        ),
        if (!contact.isArchived)
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(child: SecondaryButton(label: texts.paymentsIn, onPressed: () => context.push('/money/new?direction=in&contact=${contact.id}'))),
                const SizedBox(width: 8),
                Expanded(child: SecondaryButton(label: texts.paymentsOut, onPressed: () => context.push('/money/new?direction=out&contact=${contact.id}'))),
              ],
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final colors = context.colors;
    final money = moneyOf(context, ref);
    ref.listen(dataChangesProvider, (_, _) => _load());
    final contact = _contact;
    if (contact == null) {
      return PaperPage(
        children: [
          PaperTopBar(title: texts.contactsIdTitle, onBack: _back),
          if (_hasFailed) LoadFailed(onRetry: _load) else if (_hasLoaded) EmptyLine(text: texts.errorsContactNotFound) else const SkeletonRows(),
        ],
      );
    }
    final balance = _balance;
    final archivedAt = contact.archivedAt;
    final oldDebts = [
      if (contact.openingReceivableMinor != 0) texts.contactsIdOldOwesUs(money.format(contact.openingReceivableMinor)),
      if (contact.openingPayableMinor != 0) texts.contactsIdOldWeOwe(money.format(contact.openingPayableMinor)),
      if (contact.openingNote.isNotEmpty) contact.openingNote,
    ].join(' · ');
    final noteStyle = context.text.note.copyWith(color: colors.muted);
    return PaperPage(
      onRefresh: _load,
      bottomSpace: 24,
      children: [
        PaperTopBar(title: contact.name, onBack: _back, trailing: LinkText(label: texts.commonEdit, onTap: _edit)),
        if (archivedAt != null) ...[
          PaperBlock(
            background: colors.paper,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    texts.contactsIdArchivedTitle(DateFormat.yMMMd(intlLocale(context.localeCode)).format(DateTime.parse(archivedAt).toLocal())),
                    style: context.text.listTitleStrong,
                  ),
                  Text(texts.contactsIdArchivedText, style: noteStyle),
                ],
              ),
            ],
          ),
          const SizedBox(height: PaperSize.blockGap),
        ],
        if (balance != null) ...[_balanceBlock(contact, balance, money), const SizedBox(height: PaperSize.blockGap)],
        CardFields(
          rows: [
            (label: texts.contactsIdContactName, value: contact.contactName, isQuiet: false),
            (label: texts.contactsIdPhone, value: contact.phone, isQuiet: false),
            (label: texts.contactsIdNotes, value: contact.notes, isQuiet: true),
            (label: texts.contactsIdOldDebts, value: oldDebts, isQuiet: true),
          ],
          onFill: _edit,
        ),
        SectionHead(title: texts.contactsIdOrdersTitle, onAdd: contact.isArchived ? null : _addOrder),
        if (_orders.isNotEmpty)
          PaperBlock(
            children: [
              for (final order in _orders)
                Builder(
                  builder: (context) {
                    final price = order.unitPriceMinor;
                    final debt = _orderBalances[order.id]?.balanceMinor ?? 0;
                    return OrderRow(
                      title: order.title,
                      lines: [
                        [
                          formatRate(texts, order.pricingMethod, price == null || price == 0 ? null : money.format(price)),
                          if (order.isCompleted) texts.ordersCompleted,
                        ].join(' · '),
                      ],
                      amount: debt == 0 ? null : money.format(debt.abs()),
                      amountLabel: debt > 0 ? texts.contactsIdOrderOwes : texts.contactsIdOrderAdvance,
                      onTap: () => context.push('/more/orders/${order.id}'),
                    );
                  },
                ),
            ],
          )
        else
          EmptyLine(text: texts.contactsIdNoOrders),
        if (_charges.isNotEmpty) ...[
          SectionHead(title: texts.contactsIdChargesTitle),
          ChargeList(
            charges: _charges.take(_recentLimit).toList(),
            machines: _machines,
            orders: _orders,
            onOpen: (charge) => context.push('/more/charges/entry/${charge.id}'),
          ),
          if (_charges.length > _recentLimit)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
              child: Text(texts.contactsIdRecentOnly('$_recentLimit'), style: noteStyle),
            ),
        ],
        SectionHead(
          title: texts.contactsIdPurchases,
          onAdd: contact.isArchived ? null : () => context.push('/expenses/new?contact=${contact.id}'),
        ),
        if (_purchases.isNotEmpty) ...[
          ExpenseList(
            expenses: _purchases.take(_recentLimit).toList(),
            machines: _machines,
            onOpen: (expense) => context.push('/expenses/entry/${expense.id}'),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
            child: Text(
              [
                texts.contactsIdPurchasesTotal(money.format(sumExpenses(_purchases))),
                if (_purchases.length > _recentLimit) texts.contactsIdRecentOnly('$_recentLimit'),
              ].join(' · '),
              style: noteStyle,
            ),
          ),
        ] else
          EmptyLine(text: texts.contactsIdNoPurchases),
        SectionHead(title: texts.contactsIdPaymentsTitle),
        if (_payments.isNotEmpty) ...[
          PaymentList(
            payments: _payments.take(_recentLimit).toList(),
            expenseDescriptions: {for (final expense in _purchases) expense.id: expense.description},
            isPartyHidden: true,
            onOpen: (payment) => context.push(paymentLocation(payment)),
          ),
          if (_payments.length > _recentLimit)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
              child: Text(texts.contactsIdRecentOnly('$_recentLimit'), style: noteStyle),
            ),
        ] else
          EmptyLine(text: texts.contactsIdNoPayments),
      ],
    );
  }
}
