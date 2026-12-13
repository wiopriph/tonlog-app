import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../data/account.dart';
import '../../data/changes.dart';
import '../../data/money.dart';
import '../../data/orders.dart';
import '../../data/work.dart';
import '../../l10n/l10n.dart';
import '../../logic/dates.dart';
import '../../logic/equipment.dart';
import '../../logic/errors.dart';
import '../../logic/formats.dart';
import '../../logic/money.dart';
import '../../logic/order_format.dart';
import '../../logic/orders.dart';
import '../../logic/period.dart';
import '../../logic/work_format.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';

// One proposed charge with the numbers typed into its row.
class _Proposal {
  _Proposal(this.group, {required int minorUnit})
    : isSelected = group.hasRate,
      unitPrice = TextEditingController(text: amountInputText(group.unitPriceMinor, minorUnit));

  // The id is chosen here, so a save that is sent twice creates one charge.
  final String id = const Uuid().v4();
  final ProposalGroup group;
  final TextEditingController unitPrice;
  final quantity = TextEditingController();
  final amount = TextEditingController();
  final reason = TextEditingController();
  bool isSelected;
  bool isQuantityManual = false;
  bool isAmountManual = false;

  String get entryIds => [for (final entry in group.entries) entry.id].join(',');

  void dispose() {
    for (final controller in [unitPrice, quantity, amount, reason]) {
      controller.dispose();
    }
  }
}

/// "Charge the week": proposed charges for every order and machine, work without an order and what is charged by hand.
class ChargeWeekScreen extends ConsumerStatefulWidget {
  const ChargeWeekScreen({super.key, this.week});

  final String? week;

  @override
  ConsumerState<ChargeWeekScreen> createState() => _ChargeWeekScreenState();
}

class _ChargeWeekScreenState extends ConsumerState<ChargeWeekScreen> {
  late String _monday = weekStart(widget.week ?? companyToday(ref));
  List<Order> _orders = const [];
  List<Equipment> _machines = const [];
  List<OrderRate> _rates = const [];
  Map<String, OrderBalance> _balances = const {};
  List<WorkEntry> _entries = const [];
  List<_Proposal> _proposals = [];
  bool _hasLoaded = false;
  bool _hasFailed = false;
  bool _isSaving = false;
  String? _assigningId;
  int _loadRound = 0;

  int get _minorUnit => ref.read(accountProvider).value?.company?.currencyMinorUnit ?? 2;

  String get _sunday => addDays(_monday, 6);

  String get _chargeDate => cappedAtToday(_sunday, companyToday(ref));

  List<WorkEntry> get _clearEntries => [
    for (final entry in _entries)
      if (!entry.needsReview) entry,
  ];

  List<_Proposal> get _selected => [
    for (final proposal in _proposals)
      if (proposal.isSelected) proposal,
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final proposal in _proposals) {
      proposal.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final round = ++_loadRound;
    final data = ref.read(ordersDataProvider);
    try {
      final (orders, machines, rates, entries, balances) = await (
        data.orders(),
        ref.read(workDataProvider).machines(),
        data.rates(),
        data.weekUncharged(_monday),
        data.balances(),
      ).wait;
      if (!mounted || round != _loadRound) {
        return;
      }
      setState(() {
        _orders = orders;
        _machines = machines;
        _rates = rates;
        _entries = entries;
        _balances = balances;
        _buildProposals();
        _hasLoaded = true;
        _hasFailed = false;
      });
    } on Object {
      if (mounted && round == _loadRound) {
        setState(() => _hasFailed = !_hasLoaded);
      }
    }
  }

  void _showWeek(String monday) {
    setState(() {
      _monday = monday;
      _hasLoaded = false;
    });
    _load();
  }

  // Rows are rebuilt after every load; a row with the same work keeps the numbers typed into it.
  void _buildProposals() {
    final typed = {for (final proposal in _proposals) proposal.group.key: proposal};
    final kept = <_Proposal>{};
    _proposals = [
      for (final group in proposalGroups(clearEntries: _clearEntries, orders: _orders, rates: _rates))
        () {
          final previous = typed[group.key];
          final next = _Proposal(group, minorUnit: _minorUnit);
          if (previous != null && previous.entryIds == next.entryIds) {
            next.dispose();
            kept.add(previous);
            return previous;
          }
          _refresh(next);
          return next;
        }(),
    ];
    for (final proposal in typed.values) {
      if (!kept.contains(proposal)) {
        proposal.dispose();
      }
    }
  }

  ChargeCalculation _calculationOf(_Proposal proposal) {
    return proposal.group.calculation(parseAmountInput(proposal.unitPrice.text, _minorUnit) ?? 0);
  }

  bool _isByHand(_Proposal proposal) {
    return isChargeByHand(
      quantity: parseQuantityInput(proposal.quantity.text),
      amountMinor: parseAmountInput(proposal.amount.text, _minorUnit),
      calculation: _calculationOf(proposal),
    );
  }

  ChargeProblem? _problemOf(_Proposal proposal) {
    return proposalProblem(
      unitPriceText: proposal.unitPrice.text,
      quantityText: proposal.quantity.text,
      amountText: proposal.amount.text,
      reason: proposal.reason.text,
      calculation: _calculationOf(proposal),
      minorUnit: _minorUnit,
    );
  }

  String _problemText(AppLocalizations texts, ChargeProblem problem) {
    return switch (problem) {
      ChargeProblem.rateRequired => texts.errorsChargeRateRequired,
      ChargeProblem.quantityRequired => texts.errorsChargeQuantityRequired,
      ChargeProblem.reasonRequired => texts.errorsChargeReasonRequired,
      _ => texts.validationAmount,
    };
  }

  // A quantity typed by hand is still multiplied by the rate until the amount is typed too.
  void _refresh(_Proposal proposal) {
    final calculation = _calculationOf(proposal);
    if (!proposal.isQuantityManual) {
      proposal.quantity.text = quantityInputText(calculation.quantity);
    }
    if (proposal.isAmountManual) {
      return;
    }
    final amountMinor = proposedAmountMinor(
      isQuantityManual: proposal.isQuantityManual,
      quantity: parseQuantityInput(proposal.quantity.text),
      unitPriceMinor: parseAmountInput(proposal.unitPrice.text, _minorUnit),
      calculation: calculation,
    );
    proposal.amount.text = amountInputText(amountMinor, _minorUnit);
  }

  void _reset(_Proposal proposal) {
    setState(() {
      proposal.isQuantityManual = false;
      proposal.isAmountManual = false;
      proposal.reason.clear();
      _refresh(proposal);
    });
  }

  Future<void> _assignOrder(WorkEntry entry) async {
    final texts = context.texts;
    final result = await showPicker(
      context,
      title: texts.chargesWeekChooseOrder,
      items: [
        for (final order in _orders)
          if (!order.isCompleted) PickerItem(value: order.id, label: order.title),
      ],
    );
    final orderId = result?.value;
    if (orderId == null || !mounted) {
      return;
    }
    setState(() => _assigningId = entry.id);
    try {
      // The saved change reloads the week; rows with the same work keep what was typed.
      await ref.read(ordersDataProvider).assignOrder(entry.id, orderId);
    } on Object catch (error) {
      if (mounted) {
        showPaperMessage(context, errorText(texts, error), isError: true);
      }
    }
    if (mounted) {
      setState(() => _assigningId = null);
    }
  }

  Future<void> _chargeSelected() async {
    final texts = context.texts;
    final money = moneyOf(context, ref);
    final selected = _selected;
    if (selected.isEmpty || selected.any((proposal) => _problemOf(proposal) != null) || _isSaving) {
      return;
    }
    FocusScope.of(context).unfocus();
    final total = _selectedTotal;
    setState(() => _isSaving = true);
    try {
      final saved = await ref.read(ordersDataProvider).saveCharges([
        for (final proposal in selected)
          {
            'id': proposal.id,
            'order_id': proposal.group.order.id,
            'equipment_id': proposal.group.equipmentId,
            'period_from': _monday,
            'period_to': _sunday,
            'charge_date': _chargeDate,
            'pricing_method': proposal.group.method,
            'quantity': parseQuantityInput(proposal.quantity.text),
            'unit_price_minor': parseAmountInput(proposal.unitPrice.text, _minorUnit),
            'amount_minor': parseAmountInput(proposal.amount.text, _minorUnit),
            'reason': _isByHand(proposal) ? proposal.reason.text : '',
            'work_entry_ids': [for (final entry in proposal.group.entries) entry.id],
          },
      ]);
      if (mounted) {
        showPaperMessage(context, texts.chargesWeekChargedToast(money.format(total), '${saved.length}'));
      }
    } on Object catch (error) {
      if (mounted) {
        showPaperMessage(context, errorText(texts, error), isError: true);
      }
    }
    if (mounted) {
      setState(() => _isSaving = false);
    }
  }

  int get _selectedTotal {
    var total = 0;
    for (final proposal in _selected) {
      total += parseAmountInput(proposal.amount.text, _minorUnit) ?? 0;
    }
    return total;
  }

  String _machineName(String equipmentId) {
    for (final machine in _machines) {
      if (machine.id == equipmentId) {
        return machine.name;
      }
    }
    return '';
  }

  String _dayText(String isoDate) {
    return formatWorkDate(context.localeCode, isoDate, weekday: WeekdayStyle.short, hasDay: true, month: MonthStyle.short);
  }

  Widget _numberCell(String label, TextEditingController controller, ValueChanged<String> onChanged, {bool isStrong = false}) {
    final colors = context.colors;
    final style = context.text.numeric(context.text.value).copyWith(color: colors.ink, fontWeight: isStrong ? FontWeight.w600 : null);
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.note.copyWith(color: colors.muted)),
            TextField(
              controller: controller,
              onChanged: onChanged,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: style,
              decoration: const InputDecoration(isCollapsed: true, border: InputBorder.none, contentPadding: EdgeInsets.symmetric(vertical: 6)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _proposalBlock(_Proposal proposal, Money money) {
    final texts = context.texts;
    final colors = context.colors;
    final group = proposal.group;
    final calculation = _calculationOf(proposal);
    final problem = proposal.isSelected ? _problemOf(proposal) : null;
    final noteStyle = context.text.numeric(context.text.note).copyWith(color: colors.muted);
    final divider = Container(width: 1, color: colors.line);
    return Padding(
      padding: const EdgeInsets.only(bottom: PaperSize.blockGap),
      child: PaperBlock(
        children: [
          Semantics(
            checked: proposal.isSelected,
            child: Tap(
              onTap: () => setState(() => proposal.isSelected = !proposal.isSelected),
              child: Container(
                constraints: const BoxConstraints(minHeight: 56),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                child: Row(
                  children: [
                    CheckMark(isOn: proposal.isSelected),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(group.order.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.listTitleStrong),
                          Text(
                            [_machineName(group.equipmentId), pricingMethodsText(texts, group.method) ?? group.method].where((part) => part.isNotEmpty).join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: noteStyle,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final entry in group.entries)
                  Row(
                    children: [
                      Transform.translate(
                        offset: const Offset(-4, 0),
                        child: LinkText(label: _dayText(entry.workDate), onTap: () => context.push('/work/entry/${entry.id}')),
                      ),
                      const Spacer(),
                      Text(formatWorkAmount(texts, entry), style: noteStyle),
                    ],
                  ),
                Text(
                  calculation.amountMinor > 0
                      ? texts.chargesWeekCalculated(money.format(calculation.amountMinor), formatQuantity(texts, context.localeCode, group.method, calculation.quantity))
                      : texts.chargesWeekNoRate,
                  style: noteStyle,
                ),
              ],
            ),
          ),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _numberCell(texts.chargesWeekQuantity, proposal.quantity, (_) {
                  setState(() {
                    proposal.isQuantityManual = true;
                    _refresh(proposal);
                  });
                }),
                divider,
                _numberCell(texts.chargesWeekRate, proposal.unitPrice, (_) => setState(() => _refresh(proposal))),
                divider,
                _numberCell(texts.chargesWeekAmount(money.currencyCode), proposal.amount, (_) => setState(() => proposal.isAmountManual = true), isStrong: true),
              ],
            ),
          ),
          if (_isByHand(proposal))
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(texts.chargesWeekReason, style: context.text.note.copyWith(color: colors.muted)),
                  PlainField(controller: proposal.reason, maxLength: 500, onChanged: (_) => setState(() {})),
                  Transform.translate(
                    offset: const Offset(-4, 0),
                    child: LinkText(label: texts.chargesWeekBackToCalculation, onTap: () => _reset(proposal)),
                  ),
                ],
              ),
            ),
          if (problem != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Text(_problemText(texts, problem), style: context.text.note.copyWith(color: colors.danger)),
            ),
        ],
      ),
    );
  }

  Widget _looseRow(WorkEntry entry, bool hasOrders) {
    final texts = context.texts;
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 7, 12, 7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Tap(
            onTap: () => context.push('/work/entry/${entry.id}'),
            minSize: 40,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(_machineName(entry.equipmentId), maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.listTitleStrong),
                      Text(
                        [_dayText(entry.workDate), entry.place].where((part) => part.isNotEmpty).join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.note.copyWith(color: colors.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(formatWorkAmount(texts, entry), style: context.text.numeric(context.text.listTitleStrong)),
              ],
            ),
          ),
          if (hasOrders)
            FilterChipButton(
              label: texts.chargesWeekChooseOrder,
              isSelected: false,
              hasArrow: true,
              onTap: () {
                if (_assigningId == null) {
                  _assignOrder(entry);
                }
              },
            ),
        ],
      ),
    );
  }

  Widget _caption(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 6),
      child: Text(text, style: context.text.caption.copyWith(color: context.colors.muted)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final colors = context.colors;
    final money = moneyOf(context, ref);
    ref.listen(dataChangesProvider, (_, _) => _load());
    final today = companyToday(ref);
    final startDate = ref.watch(accountProvider).value?.company?.trackingStartOn;
    final period = Period(mode: PeriodMode.week, today: today, anchor: _monday);
    final clearEntries = _clearEntries;
    final reviewCount = _entries.length - clearEntries.length;
    final looseEntries = [
      for (final entry in clearEntries)
        if (entry.orderId == null) entry,
    ];
    final manual = manualOrders(
      clearEntries: clearEntries,
      proposals: [for (final proposal in _proposals) proposal.group],
      orders: _orders,
      chargedMinor: {for (final balance in _balances.values) balance.orderId: balance.chargedMinor},
    );
    final hasActiveOrders = _orders.any((order) => !order.isCompleted);
    final isEmpty = _proposals.isEmpty && looseEntries.isEmpty && manual.isEmpty && reviewCount == 0;
    final selected = _selected;
    final hasErrors = selected.any((proposal) => _problemOf(proposal) != null);
    final noteStyle = context.text.note.copyWith(color: colors.muted);
    final chargeDate = _chargeDate;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: PaperPage(
        onRefresh: _load,
        bottomSpace: 24,
        children: [
          PaperTopBar(title: texts.chargesWeekTitle, onBack: () => context.go('/more/orders')),
          WeekNav(period: period, onChanged: _showWeek),
          if (_hasFailed)
            LoadFailed(onRetry: _load)
          else if (!_hasLoaded)
            const SkeletonRows()
          else ...[
            if (startDate != null && chargeDate.compareTo(startDate) < 0)
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                child: Text(
                  texts.chargesWeekBeforeStart(formatWorkDate(context.localeCode, startDate, weekday: WeekdayStyle.short, hasDay: true, month: MonthStyle.short, hasYear: true)),
                  style: context.text.note.copyWith(color: colors.danger),
                ),
              ),
            if (isEmpty)
              PaperBlock(
                padding: const EdgeInsets.all(12),
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(texts.chargesWeekEmptyTitle, style: context.text.value.copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text(texts.chargesWeekEmptyText, style: context.text.label.copyWith(color: colors.muted)),
                    ],
                  ),
                ],
              ),
            if (_proposals.isNotEmpty) ...[
              _caption(texts.chargesWeekProposalsTitle),
              for (final proposal in _proposals) _proposalBlock(proposal, money),
            ],
            if (looseEntries.isNotEmpty) ...[
              _caption(texts.chargesWeekLooseTitle),
              PaperBlock(children: [for (final entry in looseEntries) _looseRow(entry, hasActiveOrders)]),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
                child: Text(hasActiveOrders ? texts.chargesWeekLooseText : texts.chargesWeekLooseNoOrders, style: noteStyle),
              ),
              if (!hasActiveOrders) ...[
                const SizedBox(height: PaperSize.blockGap),
                PrimaryButton(label: texts.chargesWeekAddOrder, icon: LucideIcons.plus, onPressed: () => context.push('/more/orders/new')),
              ],
            ],
            if (manual.isNotEmpty) ...[
              _caption(texts.chargesWeekManualTitle),
              PaperBlock(
                children: [
                  for (final item in manual)
                    Builder(
                      builder: (context) {
                        final left = contractLeft(item.order, _balances[item.order.id]?.chargedMinor ?? 0);
                        final details = [
                          if (item.count > 0) texts.ordersUncharged('${item.count}'),
                          if (left != null) texts.chargesWeekContractLeft(money.format(left < 0 ? 0 : left)),
                        ].join(' · ');
                        return Container(
                          constraints: const BoxConstraints(minHeight: 52),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(item.order.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.listTitleStrong),
                                    Text(details, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.numeric(noteStyle)),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              SmallButton(
                                label: texts.chargesWeekCharge,
                                onPressed: () => context.push('/more/charges/new?order=${item.order.id}&from=$_monday&to=$chargeDate'),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                ],
              ),
              Padding(padding: const EdgeInsets.fromLTRB(4, 6, 4, 0), child: Text(texts.chargesWeekManualText, style: noteStyle)),
            ],
            if (reviewCount > 0) ...[
              const SizedBox(height: PaperSize.blockGap),
              PaperBlock(
                background: colors.reviewBg,
                frame: colors.reviewLine,
                children: [
                  Tap(
                    onTap: () => context.go('/work'),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 52),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      child: Row(
                        children: [
                          Icon(LucideIcons.pencil, size: 18, color: colors.reviewInk),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(texts.chargesWeekReviewSkipped('$reviewCount'), style: context.text.label),
                                Text(texts.chargesWeekOpenReview, style: context.text.note.copyWith(color: colors.reviewInk)),
                              ],
                            ),
                          ),
                          Icon(LucideIcons.chevronRight, size: 18, color: colors.reviewInk),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
      bottomNavigationBar: _hasLoaded && _proposals.isNotEmpty
          ? ActionBar(
              top: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: Text(
                      '${texts.chargesWeekSelectedTotal('${selected.length}')} · ${texts.chargesWeekChargeDateText(formatWorkDate(context.localeCode, chargeDate, weekday: WeekdayStyle.short, hasDay: true, month: MonthStyle.short, hasYear: true))}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.numeric(noteStyle),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(money.format(_selectedTotal), style: context.text.periodTotal),
                ],
              ),
              children: [
                PrimaryButton(label: texts.chargesWeekChargeSelected, onPressed: selected.isEmpty || hasErrors ? null : _chargeSelected, isLoading: _isSaving),
              ],
            )
          : null,
    );
  }
}
