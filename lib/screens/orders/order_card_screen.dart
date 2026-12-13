import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/account.dart';
import '../../data/changes.dart';
import '../../data/money.dart';
import '../../data/orders.dart';
import '../../data/payments.dart';
import '../../data/work.dart';
import '../../l10n/l10n.dart';
import '../../logic/attachments.dart';
import '../../logic/equipment.dart';
import '../../logic/errors.dart';
import '../../logic/expenses.dart';
import '../../logic/formats.dart';
import '../../logic/order_format.dart';
import '../../logic/orders.dart';
import '../../logic/payments.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';
import '../charges/charge_list.dart';
import '../money/payment_list.dart';
import '../work/work_entry_list.dart';
import 'order_form_screen.dart';

const _recentLimit = 30;

/// The card of an order for reading: the debt, the terms, charges, work, payments and files.
class OrderCardScreen extends ConsumerStatefulWidget {
  const OrderCardScreen({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<OrderCardScreen> createState() => _OrderCardScreenState();
}

class _OrderCardScreenState extends ConsumerState<OrderCardScreen> {
  Order? _order;
  Contact? _contact;
  OrderBalance? _balance;
  List<Equipment> _machines = const [];
  List<OrderRate> _rates = const [];
  List<WorkEntry> _entries = const [];
  List<Charge> _charges = const [];
  List<Payment> _payments = const [];
  bool _hasLoaded = false;
  bool _hasFailed = false;
  bool _isChangingStatus = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = ref.read(ordersDataProvider);
    final startDate = ref.read(accountProvider).value?.company?.trackingStartOn;
    try {
      final (order, balance, machines, rates, entries, charges, payments) = await (
        data.order(widget.orderId),
        data.balance(widget.orderId),
        ref.read(workDataProvider).machines(),
        data.rates(orderId: widget.orderId),
        data.orderEntries(widget.orderId),
        data.chargesOf(orderId: widget.orderId, startDate: startDate),
        data.orderPayments(widget.orderId, startDate: startDate),
      ).wait;
      final contact = order == null ? null : await ref.read(paymentsDataProvider).contact(order.contactId);
      if (mounted) {
        setState(() {
          _order = order;
          _contact = contact;
          _balance = balance;
          _machines = machines;
          _rates = rates;
          _entries = entries;
          _charges = charges;
          _payments = payments;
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

  void _back() => context.canPop() ? context.pop() : context.go('/more/orders');

  Future<void> _edit() async {
    final order = _order;
    if (order == null) {
      return;
    }
    final result = await context.push<OrderFormResult>('/more/orders/${widget.orderId}/edit', extra: OrderEdit(order: order, rates: _rates));
    if (result == null || !mounted) {
      return;
    }
    if (result.isDeleted) {
      context.go('/more/orders');
      return;
    }
    setState(() {
      _order = result.order;
      _rates = result.rates;
    });
    await _load();
  }

  Future<void> _setStatus(String status) async {
    final texts = context.texts;
    setState(() => _isChangingStatus = true);
    try {
      final saved = await ref.read(ordersDataProvider).setStatus(widget.orderId, status);
      if (mounted) {
        setState(() => _order = saved);
        showPaperMessage(context, texts.commonSaved);
      }
    } on Object catch (error) {
      if (mounted) {
        showPaperMessage(context, errorText(texts, error), isError: true);
      }
    }
    if (mounted) {
      setState(() => _isChangingStatus = false);
    }
  }

  String _machineName(String equipmentId) {
    for (final machine in _machines) {
      if (machine.id == equipmentId) {
        return machine.name;
      }
    }
    return '';
  }

  String _rateText(String method, int? unitPriceMinor, Money money) {
    return formatRate(context.texts, method, unitPriceMinor == null || unitPriceMinor == 0 ? null : money.format(unitPriceMinor));
  }

  Widget _balanceBlock(Order order, OrderBalance balance, Money money) {
    final texts = context.texts;
    final colors = context.colors;
    final noteStyle = context.text.numeric(context.text.note).copyWith(color: colors.muted);
    final left = contractLeft(order, balance.chargedMinor);
    final total = money.format(order.unitPriceMinor ?? 0);
    final debt = balance.balanceMinor > 0 ? '&amount=${balance.balanceMinor}' : '';
    return PaperBlock(
      padding: const EdgeInsets.all(12),
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(balance.balanceMinor < 0 ? texts.ordersIdAdvance : texts.ordersIdOwes, style: context.text.note.copyWith(color: colors.muted)),
            Text(money.format(balance.balanceMinor.abs()), style: context.text.formAmount),
            Text(texts.ordersIdBalanceParts(money.format(balance.chargedMinor), money.format(balance.receivedMinor)), style: noteStyle),
            if (left != null)
              Text(left >= 0 ? texts.ordersIdContractLeft(money.format(left), total) : texts.ordersIdContractOver(money.format(-left), total), style: noteStyle),
            if (balance.unchargedCount > 0) Text(texts.ordersUncharged('${balance.unchargedCount}'), style: noteStyle),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: PrimaryButton(label: texts.ordersIdCharge, onPressed: () => context.push('/more/charges/new?order=${order.id}'))),
                const SizedBox(width: 8),
                Expanded(
                  child: SecondaryButton(
                    label: texts.paymentsIn,
                    onPressed: () => context.push('/money/new?direction=in&contact=${order.contactId}&order=${order.id}$debt'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final colors = context.colors;
    final locale = context.localeCode;
    final money = moneyOf(context, ref);
    ref.listen(dataChangesProvider, (_, _) => _load());
    final order = _order;
    if (order == null) {
      return PaperPage(
        children: [
          PaperTopBar(title: texts.ordersIdTitle, onBack: _back),
          if (_hasFailed) LoadFailed(onRetry: _load) else if (_hasLoaded) EmptyLine(text: texts.errorsOrderNotFound) else const SkeletonRows(),
        ],
      );
    }
    final balance = _balance;
    final contact = _contact;
    final shownRates = order.isFixed ? const <OrderRate>[] : _rates;
    final hasHourly = order.pricingMethod == 'hourly' || shownRates.any((rate) => rate.pricingMethod == 'hourly');
    final dates = [
      for (final date in [order.startsOn, order.endsOn])
        if (date != null) formatWorkDate(locale, date, hasDay: true, month: MonthStyle.short, hasYear: true),
    ].join(' - ');
    final noteStyle = context.text.note.copyWith(color: colors.muted);
    return PaperPage(
      onRefresh: _load,
      bottomSpace: 24,
      children: [
        PaperTopBar(title: order.title, onBack: _back, trailing: LinkText(label: texts.commonEdit, onTap: _edit)),
        if (order.isCompleted) ...[
          PaperBlock(
            background: colors.paper,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(padding: const EdgeInsets.only(top: 2, right: 8), child: Icon(LucideIcons.circleCheck, size: 18, color: colors.ink)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(texts.ordersCompleted, style: context.text.listTitleStrong),
                        Text(texts.ordersIdCompletedText, style: noteStyle),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: PaperSize.blockGap),
        ],
        if (balance != null) ...[_balanceBlock(order, balance, money), const SizedBox(height: PaperSize.blockGap)],
        CardFields(
          rows: [
            (label: texts.ordersIdClient, value: contact?.name, isQuiet: false),
            (label: texts.ordersIdPlace, value: order.place, isQuiet: false),
            (label: texts.ordersIdMethod, value: _rateText(order.pricingMethod, order.unitPriceMinor, money), isQuiet: false),
            (
              label: texts.ordersIdRates,
              value: [for (final rate in shownRates) '${_machineName(rate.equipmentId)}: ${_rateText(rate.pricingMethod, rate.unitPriceMinor, money)}'].join('\n'),
              isQuiet: true,
            ),
            (label: texts.ordersIdRounding, value: hasHourly && order.roundingStepMinutes > 0 ? texts.unitsMinutes('${order.roundingStepMinutes}') : null, isQuiet: true),
            (label: texts.ordersIdTerms, value: order.termsText, isQuiet: false),
            (label: texts.ordersIdDates, value: dates, isQuiet: true),
          ],
          onFill: _edit,
          onOpen: {if (contact != null) texts.ordersIdClient: () => context.push('/more/contacts/${contact.id}')},
        ),
        SectionHead(title: texts.ordersIdChargesTitle),
        if (_charges.isNotEmpty)
          ChargeList(charges: _charges, machines: _machines, onOpen: (charge) => context.push('/more/charges/entry/${charge.id}'))
        else
          EmptyLine(text: texts.ordersIdNoCharges),
        SectionHead(title: texts.ordersIdWorkTitle, onAdd: order.isCompleted ? null : () => context.push('/work/new?order=${order.id}')),
        if (_entries.isNotEmpty) ...[
          WorkEntryList(
            entries: _entries.take(_recentLimit).toList(),
            machines: _machines,
            isDateShown: true,
            onOpen: (entry) => context.push('/work/entry/${entry.id}'),
          ),
          if (_entries.length > _recentLimit)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
              child: Text(texts.ordersIdRecentOnly('$_recentLimit'), style: noteStyle),
            ),
        ] else
          EmptyLine(text: texts.ordersIdNoWork),
        SectionHead(title: texts.ordersIdPaymentsTitle),
        if (_payments.isNotEmpty)
          PaymentList(payments: _payments, isPartyHidden: true, onOpen: (payment) => context.push(paymentLocation(payment)))
        else
          EmptyLine(text: texts.ordersIdNoPayments),
        const SizedBox(height: PaperSize.blockGap),
        PaperBlock(
          padding: const EdgeInsets.all(12),
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(texts.ordersIdFilesTitle, style: context.text.label.copyWith(color: colors.muted)),
                Text(texts.ordersIdFilesText, style: noteStyle),
                const SizedBox(height: 8),
                AttachmentList(parent: AttachmentParent.order(order.id)),
              ],
            ),
          ],
        ),
        Tap(
          onTap: _isChangingStatus ? null : () => _setStatus(order.isCompleted ? orderActive : orderCompleted),
          child: SizedBox(
            height: PaperSize.row,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(order.isCompleted ? LucideIcons.rotateCcw : LucideIcons.circleCheck, size: 18, color: _isChangingStatus ? colors.faint : colors.ink),
                const SizedBox(width: 8),
                Text(
                  order.isCompleted ? texts.ordersIdReopen : texts.ordersIdComplete,
                  style: context.text.value.copyWith(color: _isChangingStatus ? colors.faint : colors.ink),
                ),
              ],
            ),
          ),
        ),
        if (!order.isCompleted)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(texts.ordersIdCompleteHelp, textAlign: TextAlign.center, style: noteStyle),
          ),
      ],
    );
  }
}
