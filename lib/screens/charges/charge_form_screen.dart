import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../data/account.dart';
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
import '../../logic/work_format.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';
import '../orders/order_row.dart';

/// A new charge. With an order it opens the form on the oldest uncharged work; without one it asks for the order first.
class ChargeNewScreen extends ConsumerStatefulWidget {
  const ChargeNewScreen({super.key, this.orderId, this.equipmentId, this.from, this.to});

  final String? orderId;
  final String? equipmentId;
  final String? from;
  final String? to;

  @override
  ConsumerState<ChargeNewScreen> createState() => _ChargeNewScreenState();
}

class _ChargeNewScreenState extends ConsumerState<ChargeNewScreen> {
  late String? _orderId = widget.orderId;
  Order? _order;
  ChargeDraft? _draft;
  List<OrderRate> _rates = const [];
  List<Equipment> _machines = const [];
  List<Order> _activeOrders = const [];
  bool _hasLoaded = false;
  bool _hasFailed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = ref.read(ordersDataProvider);
    final orderId = _orderId;
    if (_hasLoaded || _hasFailed) {
      setState(() {
        _hasLoaded = false;
        _hasFailed = false;
      });
    }
    try {
      if (orderId == null) {
        final orders = await data.orders();
        if (mounted) {
          setState(() {
            _activeOrders = [
              for (final order in orders)
                if (!order.isCompleted) order,
            ];
            _hasLoaded = true;
          });
        }
        return;
      }
      final (order, balance, rates, uncharged, machines) = await (
        data.order(orderId),
        data.balance(orderId),
        data.rates(orderId: orderId),
        data.unchargedOrderEntries(orderId),
        ref.read(workDataProvider).machines(),
      ).wait;
      if (mounted) {
        setState(() {
          _order = order;
          _rates = rates;
          _machines = machines;
          _draft = order == null
              ? null
              : chargeDraft(
                  order: order,
                  chargedMinor: balance?.chargedMinor ?? 0,
                  uncharged: uncharged,
                  equipmentId: widget.equipmentId,
                  from: widget.from,
                  to: widget.to,
                );
          _hasLoaded = true;
        });
      }
    } on Object {
      if (mounted) {
        setState(() => _hasFailed = true);
      }
    }
  }

  void _choose(Order order) {
    _orderId = order.id;
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final money = moneyOf(context, ref);
    final order = _order;
    final draft = _draft;
    if (_hasLoaded && order != null && draft != null) {
      return ChargeFormScreen(order: order, machines: _machines, rates: _rates, draft: draft);
    }
    return Scaffold(
      body: PaperPage(
        children: [
          PaperTopBar(title: texts.chargesNewTitle, onBack: () => Navigator.of(context).pop()),
          if (_hasFailed)
            LoadFailed(onRetry: _load)
          else if (!_hasLoaded)
            const SkeletonRows()
          else if (_orderId != null)
            EmptyLine(text: texts.errorsOrderNotFound)
          else ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
              child: Text(texts.chargesNewChooseOrder, style: context.text.note.copyWith(color: context.colors.muted)),
            ),
            if (_activeOrders.isNotEmpty)
              PaperBlock(
                children: [
                  for (final order in _activeOrders)
                    Builder(
                      builder: (context) {
                        final price = order.unitPriceMinor;
                        final rate = formatRate(texts, order.pricingMethod, price == null || price == 0 ? null : money.format(price));
                        return OrderRow(
                          title: order.title,
                          lines: [[order.place, rate].where((part) => part.isNotEmpty).join(' · ')],
                          onTap: () => _choose(order),
                        );
                      },
                    ),
                ],
              )
            else
              PrimaryButton(label: texts.chargesNewAddOrder, icon: LucideIcons.plus, onPressed: () => context.pushReplacement('/more/orders/new')),
          ],
        ],
      ),
    );
  }
}

/// A saved charge by its id: loads the charge and its order, then shows the form.
class ChargeEditScreen extends ConsumerStatefulWidget {
  const ChargeEditScreen({super.key, required this.chargeId});

  final String chargeId;

  @override
  ConsumerState<ChargeEditScreen> createState() => _ChargeEditScreenState();
}

class _ChargeEditScreenState extends ConsumerState<ChargeEditScreen> {
  Charge? _charge;
  Order? _order;
  List<Equipment> _machines = const [];
  bool _hasLoaded = false;
  bool _hasFailed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = ref.read(ordersDataProvider);
    try {
      final (charge, machines) = await (data.charge(widget.chargeId), ref.read(workDataProvider).machines()).wait;
      final order = charge == null ? null : await data.order(charge.orderId);
      if (mounted) {
        setState(() {
          _charge = charge;
          _order = order;
          _machines = machines;
          _hasLoaded = true;
          _hasFailed = false;
        });
      }
    } on Object {
      if (mounted) {
        setState(() => _hasFailed = true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final charge = _charge;
    final order = _order;
    if (charge != null && order != null) {
      return ChargeFormScreen(order: order, machines: _machines, charge: charge);
    }
    return Scaffold(
      body: PaperPage(
        children: [
          PaperTopBar(title: texts.chargesIdTitle, onBack: () => Navigator.of(context).pop()),
          if (_hasFailed) LoadFailed(onRetry: _load) else if (_hasLoaded) EmptyLine(text: texts.errorsChargeNotFound) else const SkeletonRows(),
        ],
      ),
    );
  }
}

/// The form of one charge: the work of a machine ticked for a period, the quantity and the amount by it or by hand.
/// Closes with true when the charge was saved or deleted.
class ChargeFormScreen extends ConsumerStatefulWidget {
  const ChargeFormScreen({super.key, required this.order, required this.machines, this.charge, this.rates = const [], this.draft});

  final Order order;
  final List<Equipment> machines;
  final Charge? charge;
  final List<OrderRate> rates;
  final ChargeDraft? draft;

  @override
  ConsumerState<ChargeFormScreen> createState() => _ChargeFormScreenState();
}

class _ChargeFormScreenState extends ConsumerState<ChargeFormScreen> {
  late final Charge? _charge = widget.charge;
  late final String _today = companyToday(ref);
  late String? _equipmentId = widget.charge == null ? widget.draft?.equipmentId : widget.charge?.equipmentId;
  late String _periodTo = _charge?.periodTo ?? widget.draft?.to ?? _today;
  late String _periodFrom = _charge?.periodFrom ?? widget.draft?.from ?? weekStart(_today);
  late final Pricing _initialPricing = pricingFor(widget.order, widget.rates, widget.draft?.equipmentId);
  late String _method = _charge?.pricingMethod ?? _initialPricing.method;
  late final _unitPrice = TextEditingController(text: amountInputText(widget.charge == null ? _initialPricing.unitPriceMinor : widget.charge?.unitPriceMinor, _minorUnit));
  late final _quantity = TextEditingController(text: switch (widget.charge) { final charge? => quantityInputText(charge.quantity), null => '' });
  late final _amount = TextEditingController(text: amountInputText(_charge?.amountMinor ?? widget.draft?.amountMinor, _minorUnit));
  late final _reason = TextEditingController(text: _charge?.reason ?? '');
  late final _description = TextEditingController(text: _charge?.description ?? '');
  late String _chargeDate = _charge?.chargeDate ?? cappedAtToday(_periodTo, _today);
  late bool _needsReview = _charge?.needsReview ?? false;
  List<WorkEntry> _entries = const [];
  Set<String> _selectedIds = const {};
  int _reviewCount = 0;
  bool _hasLoadedEntries = false;
  int _loadRound = 0;
  // A saved charge keeps its numbers until the first list of work shows whether they were typed by hand.
  late bool _isQuantityManual = _charge != null;
  late bool _isAmountManual = _charge != null || widget.order.isFixed;
  late bool _isChargeDateManual = _charge != null;
  // A new charge follows the pricing of the chosen machine until the method or the rate is changed by hand.
  late bool _isPricingManual = _charge != null;
  // The id is chosen here, so a save that is sent twice creates one charge.
  final _draftId = const Uuid().v4();
  Map<ChargeField, ChargeProblem> _problems = const {};
  bool _isSaving = false;

  int get _minorUnit => ref.read(accountProvider).value?.company?.currencyMinorUnit ?? 2;

  bool get _isFixed => _method == fixedMethod;

  int? get _unitPriceMinor => parseAmountInput(_unitPrice.text, _minorUnit);

  List<WorkEntry> get _candidates => [
    for (final entry in _entries)
      if (fitsMethod(entry, _method)) entry,
  ];

  List<WorkEntry> get _selectedEntries => [
    for (final entry in _candidates)
      if (_selectedIds.contains(entry.id)) entry,
  ];

  ChargeCalculation get _calculation => calculateCharge(_method, _selectedEntries, _unitPriceMinor ?? 0, widget.order.roundingStepMinutes);

  int get _proposedAmountMinor => proposedAmountMinor(
    isQuantityManual: _isQuantityManual,
    quantity: parseQuantityInput(_quantity.text),
    unitPriceMinor: _unitPriceMinor,
    calculation: _calculation,
  );

  bool get _isByHand {
    final quantity = parseQuantityInput(_quantity.text);
    final amountMinor = parseAmountInput(_amount.text, _minorUnit);
    if (_isFixed || (quantity == null && amountMinor == null)) {
      return false;
    }
    return isChargeByHand(quantity: quantity, amountMinor: amountMinor, calculation: _calculation);
  }

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  @override
  void dispose() {
    for (final controller in [_unitPrice, _quantity, _amount, _reason, _description]) {
      controller.dispose();
    }
    super.dispose();
  }

  // Numbers that were not typed by hand follow the ticked work.
  void _applyCalculation() {
    if (_isFixed) {
      return;
    }
    if (!_isQuantityManual) {
      final quantity = _calculation.quantity;
      _quantity.text = quantity > 0 ? quantityInputText(quantity) : '';
    }
    if (!_isAmountManual) {
      _amount.text = amountInputText(_proposedAmountMinor, _minorUnit);
    }
  }

  void _changed(VoidCallback change) {
    setState(() {
      change();
      _applyCalculation();
      if (_problems.isNotEmpty) {
        _problems = _check();
      }
    });
  }

  void _setMethod(String method) {
    if (method == _method) {
      return;
    }
    _method = method;
    _isQuantityManual = false;
    _isAmountManual = method == fixedMethod;
  }

  void _setEquipment(String? equipmentId) {
    _changed(() {
      _equipmentId = equipmentId;
      if (!_isPricingManual) {
        final pricing = pricingFor(widget.order, widget.rates, equipmentId);
        _setMethod(pricing.method);
        _unitPrice.text = amountInputText(pricing.unitPriceMinor, _minorUnit);
      }
    });
    _loadEntries();
  }

  void _setPeriod({String? from, String? to}) {
    _changed(() {
      _periodFrom = from ?? _periodFrom;
      if (to != null) {
        _periodTo = to;
        if (!_isChargeDateManual && isIsoDate(to)) {
          _chargeDate = cappedAtToday(to, _today);
        }
      }
    });
    _loadEntries();
  }

  void _toggleEntry(String entryId) {
    _changed(() {
      _selectedIds = _selectedIds.contains(entryId) ? {..._selectedIds}.difference({entryId}) : {..._selectedIds, entryId};
    });
  }

  void _backToCalculation() {
    _changed(() {
      _isQuantityManual = false;
      _isAmountManual = false;
      _reason.clear();
    });
  }

  // Work of the machine in the period that can go into this charge: clarified, not charged elsewhere, of this order or of none.
  Future<void> _loadEntries() async {
    final round = ++_loadRound;
    final wasLoaded = _hasLoadedEntries;
    final equipmentId = _equipmentId;
    if (equipmentId == null || !isChargePeriodValid(_periodFrom, _periodTo)) {
      _changed(() {
        _entries = const [];
        _selectedIds = const {};
        _reviewCount = 0;
      });
      return;
    }
    final List<WorkEntry> rows;
    try {
      rows = await ref.read(ordersDataProvider).machineEntries(equipmentId, from: _periodFrom, to: _periodTo);
    } on Object catch (error) {
      if (mounted && round == _loadRound) {
        showPaperMessage(context, errorText(context.texts, error), isError: true);
      }
      return;
    }
    if (!mounted || round != _loadRound) {
      return;
    }
    final ownChargeId = _charge?.id;
    final available = chargeableEntries(rows, orderId: widget.order.id, ownChargeId: ownChargeId);
    final knownIds = {for (final entry in _entries) entry.id};
    final previousIds = _selectedIds;
    _changed(() {
      _reviewCount = available.where((entry) => entry.needsReview).length;
      _entries = [
        for (final entry in available)
          if (!entry.needsReview) entry,
      ];
      _selectedIds = {
        for (final entry in _entries)
          if (knownIds.contains(entry.id)
              ? previousIds.contains(entry.id)
              // A saved charge opens with its own work; new work of the order is ticked, work without an order is only offered.
              : (ownChargeId != null && !wasLoaded ? entry.chargeId == ownChargeId : entry.orderId == widget.order.id))
            entry.id,
      };
      _hasLoadedEntries = true;
      if (ownChargeId != null && !wasLoaded) {
        _isQuantityManual = !_isFixed && parseQuantityInput(_quantity.text) != _calculation.quantity;
        _isAmountManual = _isFixed || parseAmountInput(_amount.text, _minorUnit) != _proposedAmountMinor;
      }
    });
  }

  Map<ChargeField, ChargeProblem> _check() {
    return chargeProblems(
      method: _method,
      equipmentId: _equipmentId,
      periodFrom: _periodFrom,
      periodTo: _periodTo,
      chargeDate: _chargeDate,
      today: _today,
      unitPriceText: _unitPrice.text,
      quantityText: _quantity.text,
      amountText: _amount.text,
      reason: _reason.text,
      calculation: _calculation,
      minorUnit: _minorUnit,
    );
  }

  String? _problemText(AppLocalizations texts, ChargeField field) {
    return switch (_problems[field]) {
      ChargeProblem.equipmentRequired => texts.errorsChargeEquipmentRequired,
      ChargeProblem.invalidPeriod => texts.errorsInvalidChargePeriod,
      ChargeProblem.date => texts.validationDate,
      ChargeProblem.dateInFuture => texts.validationDateInFuture,
      ChargeProblem.rateRequired => texts.errorsChargeRateRequired,
      ChargeProblem.quantityRequired => texts.errorsChargeQuantityRequired,
      ChargeProblem.amount => texts.validationAmount,
      ChargeProblem.reasonRequired => texts.errorsChargeReasonRequired,
      null => null,
    };
  }

  Future<void> _save() async {
    final texts = context.texts;
    FocusScope.of(context).unfocus();
    final problems = _check();
    setState(() => _problems = problems);
    final amountMinor = parseAmountInput(_amount.text, _minorUnit);
    if (problems.isNotEmpty || amountMinor == null || _isSaving) {
      return;
    }
    setState(() => _isSaving = true);
    try {
      final saved = await ref.read(ordersDataProvider).saveCharges([
        {
          'id': _charge?.id ?? _draftId,
          'order_id': widget.order.id,
          'equipment_id': _equipmentId,
          'period_from': _periodFrom,
          'period_to': _periodTo,
          'charge_date': _chargeDate,
          'pricing_method': _method,
          'quantity': _isFixed ? 1 : parseQuantityInput(_quantity.text),
          'unit_price_minor': _isFixed ? null : _unitPriceMinor,
          'amount_minor': amountMinor,
          'reason': _isByHand ? _reason.text : '',
          'description': _description.text,
          'needs_review': _needsReview,
          'work_entry_ids': _equipmentId == null ? const <String>[] : [for (final entry in _selectedEntries) entry.id],
        },
      ]);
      if (!mounted) {
        return;
      }
      if (saved.isEmpty) {
        setState(() => _isSaving = false);
        showPaperMessage(context, texts.errorsUnknown, isError: true);
        return;
      }
      showPaperMessage(context, texts.commonSaved);
      Navigator.of(context).pop(true);
    } on Object catch (error) {
      if (mounted) {
        setState(() => _isSaving = false);
        showPaperMessage(context, errorText(texts, error), isError: true);
      }
    }
  }

  Future<void> _confirmDelete() async {
    final charge = _charge;
    if (charge == null) {
      return;
    }
    final texts = context.texts;
    final isConfirmed = await showPaperSheet<bool>(
      context,
      title: texts.chargeFormDeleteTitle,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(12, 0, 12, 12 + MediaQuery.viewPaddingOf(sheetContext).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
              child: Text(texts.chargeFormDeleteText, style: sheetContext.text.label.copyWith(color: sheetContext.colors.muted)),
            ),
            Row(
              children: [
                Expanded(child: SecondaryButton(label: texts.commonCancel, onPressed: () => Navigator.of(sheetContext).pop(false))),
                const SizedBox(width: 8),
                Expanded(child: DangerButton(label: texts.commonDelete, onPressed: () => Navigator.of(sheetContext).pop(true))),
              ],
            ),
          ],
        ),
      ),
    );
    if (isConfirmed != true || !mounted) {
      return;
    }
    try {
      await ref.read(ordersDataProvider).deleteCharge(charge.id);
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on Object catch (error) {
      if (mounted) {
        showPaperMessage(context, errorText(texts, error), isError: true);
      }
    }
  }

  Widget _entryRow(WorkEntry entry) {
    final texts = context.texts;
    final colors = context.colors;
    final isTicked = _selectedIds.contains(entry.id);
    final details = [formatWorkAmount(texts, entry), entry.place, if (entry.orderId == null) texts.ordersNoOrder].where((part) => part.isNotEmpty).join(' · ');
    return Semantics(
      checked: isTicked,
      child: Tap(
        onTap: () => _toggleEntry(entry.id),
        child: Container(
          constraints: const BoxConstraints(minHeight: PaperSize.row),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            children: [
              CheckMark(isOn: isTicked),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      formatWorkDate(context.localeCode, entry.workDate, weekday: WeekdayStyle.short, hasDay: true, month: MonthStyle.short),
                      style: context.text.listTitleStrong,
                    ),
                    Text(details, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.numeric(context.text.note).copyWith(color: colors.muted)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _note(String text, {bool isDanger = false}) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
      child: Text(text, style: context.text.numeric(context.text.note).copyWith(color: isDanger ? colors.danger : colors.muted)),
    );
  }

  Widget _withUnit(Widget field, String unit) {
    return Row(
      children: [
        Expanded(child: field),
        const SizedBox(width: 8),
        Text(unit, style: context.text.label.copyWith(color: context.colors.muted)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final colors = context.colors;
    final locale = context.localeCode;
    final money = moneyOf(context, ref);
    final charge = _charge;
    final order = widget.order;
    final startDate = ref.watch(accountProvider).value?.company?.trackingStartOn;
    const decimal = TextInputType.numberWithOptions(decimal: true);
    final machineItems = [
      // Archived machines are not offered, except the one this charge already belongs to.
      for (final machine in widget.machines)
        if (!machine.isArchived || machine.id == _equipmentId)
          PickerItem(value: machine.id, label: machine.name, description: machine.aliases.join(', '), searchText: equipmentSearchText(machine)),
    ];
    final methodItems = [for (final method in pricingMethods) PickerItem(value: method, label: pricingMethodsText(texts, method) ?? method)];
    final candidates = _candidates;
    final calculation = _calculation;
    final isByHand = _isByHand;
    final isPeriodValid = isChargePeriodValid(_periodFrom, _periodTo);
    final unitPriceMinor = _unitPriceMinor;
    return Scaffold(
      body: PaperPage(
        bottomSpace: 24,
        children: [
          PaperTopBar(title: charge == null ? texts.chargesNewTitle : texts.chargesIdTitle, onBack: () => Navigator.of(context).pop()),
          PaperBlock(
            children: [
              Tap(
                onTap: () => context.go('/more/orders/${order.id}'),
                child: Container(
                  constraints: const BoxConstraints(minHeight: PaperSize.row),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      SizedBox(
                        width: PaperSize.labelWidth,
                        child: Text(charge == null ? texts.chargesNewOrder : texts.chargesIdOrder, style: context.text.label.copyWith(color: colors.muted)),
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(order.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.value)),
                      Icon(LucideIcons.chevronRight, size: 18, color: colors.faint),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: PaperSize.blockGap),
          PaperBlock(
            children: [
              FieldRow(
                label: texts.chargeFormMachine,
                error: _problemText(texts, ChargeField.equipmentId),
                child: PickerField(
                  title: texts.chargeFormMachine,
                  items: machineItems,
                  value: _equipmentId,
                  placeholder: texts.chargeFormChooseMachine,
                  recentKey: 'machine',
                  isClearable: _isFixed,
                  onChanged: (chosen) => _setEquipment(chosen ?? (_isFixed ? null : _equipmentId)),
                ),
              ),
              FieldRow(
                label: texts.chargeFormPeriodFrom,
                child: DateField(date: _periodFrom, today: _today, max: isIsoDate(_periodTo) ? _periodTo : null, onChanged: (date) => _setPeriod(from: date)),
              ),
              FieldRow(
                label: texts.chargeFormPeriodTo,
                error: _problemText(texts, ChargeField.periodTo),
                child: DateField(date: _periodTo, today: _today, min: isIsoDate(_periodFrom) ? _periodFrom : null, onChanged: (date) => _setPeriod(to: date)),
              ),
              FieldRow(
                label: texts.chargeFormMethod,
                child: PickerField(
                  title: texts.chargeFormMethodTitle,
                  items: methodItems,
                  value: _method,
                  onChanged: (chosen) {
                    if (chosen != null) {
                      _changed(() {
                        _setMethod(chosen);
                        _isPricingManual = true;
                      });
                    }
                  },
                ),
              ),
            ],
          ),
          if (_isFixed) _note(texts.chargeFormMachineOptional),
          if (_equipmentId != null && isPeriodValid && _hasLoadedEntries) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 16, 4, 6),
              child: Text(texts.chargeFormWorkTitle, style: context.text.caption.copyWith(color: colors.muted)),
            ),
            if (candidates.isNotEmpty) PaperBlock(children: [for (final entry in candidates) _entryRow(entry)]) else EmptyLine(text: texts.chargeFormNoWork),
            if (_reviewCount > 0) _note(texts.chargeFormReviewSkipped('$_reviewCount')),
          ],
          const SizedBox(height: PaperSize.blockGap),
          PaperBlock(
            children: [
              if (!_isFixed) ...[
                FieldRow(
                  label: texts.chargeFormQuantity,
                  error: _problemText(texts, ChargeField.quantity),
                  child: PlainField(controller: _quantity, keyboardType: decimal, onChanged: (_) => _changed(() => _isQuantityManual = true)),
                ),
                FieldRow(
                  label: rateLabel(texts, _method),
                  error: _problemText(texts, ChargeField.unitPrice),
                  child: _withUnit(
                    PlainField(controller: _unitPrice, keyboardType: decimal, onChanged: (_) => _changed(() => _isPricingManual = true)),
                    money.currencyCode,
                  ),
                ),
              ],
              FieldRow(
                label: texts.chargeFormAmount(money.currencyCode),
                isStacked: true,
                error: _problemText(texts, ChargeField.amount),
                child: PlainField(controller: _amount, isAmount: true, onChanged: (_) => _changed(() => _isAmountManual = true)),
              ),
              if (isByHand) ...[
                FieldRow(
                  label: texts.chargeFormReason,
                  isStacked: true,
                  error: _problemText(texts, ChargeField.reason),
                  child: PlainField(controller: _reason, maxLength: 500, onChanged: (_) => _changed(() {})),
                ),
                if (calculation.amountMinor > 0)
                  Tap(
                    onTap: _backToCalculation,
                    child: Container(
                      constraints: const BoxConstraints(minHeight: PaperSize.row),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        children: [
                          Icon(LucideIcons.rotateCcw, size: 16, color: colors.muted),
                          const SizedBox(width: 8),
                          Expanded(child: Text(texts.chargeFormBackToCalculation, style: context.text.label)),
                        ],
                      ),
                    ),
                  ),
              ],
            ],
          ),
          if (!_isFixed && _selectedEntries.isNotEmpty && unitPriceMinor != null)
            _note(texts.chargeFormCalculated(money.format(calculation.amountMinor), formatQuantity(texts, locale, _method, calculation.quantity))),
          if (isByHand) _note(texts.chargeFormReasonHelp),
          const SizedBox(height: PaperSize.blockGap),
          PaperBlock(
            children: [
              FieldRow(
                label: texts.chargeFormChargeDate,
                error: _problemText(texts, ChargeField.chargeDate),
                child: DateField(
                  date: _chargeDate,
                  today: _today,
                  max: _today,
                  onChanged: (date) => _changed(() {
                    _chargeDate = date;
                    _isChargeDateManual = true;
                  }),
                ),
              ),
              FieldRow(
                label: texts.chargeFormDescription,
                child: PlainField(controller: _description, maxLength: 500),
              ),
            ],
          ),
          _note(texts.chargeFormChargeDateHelp),
          if (startDate != null && isIsoDate(_chargeDate) && _chargeDate.compareTo(startDate) < 0)
            _note(texts.chargeFormBeforeStart(formatWorkDate(locale, startDate, weekday: WeekdayStyle.short, hasDay: true, month: MonthStyle.short, hasYear: true)), isDanger: true),
          const SizedBox(height: PaperSize.blockGap),
          ReviewSwitch(
            hint: _needsReview ? texts.chargeFormNeedsReviewOn : texts.chargeFormNeedsReviewOff,
            isOn: _needsReview,
            onChanged: (isOn) => setState(() => _needsReview = isOn),
          ),
          if (charge != null)
            Tap(
              onTap: _confirmDelete,
              child: SizedBox(
                height: PaperSize.row,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(LucideIcons.trash2, size: 18, color: colors.danger),
                    const SizedBox(width: 8),
                    Text(texts.commonDelete, style: context.text.value.copyWith(color: colors.danger)),
                  ],
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: KeyboardActionBar(children: [PrimaryButton(label: texts.commonSave, onPressed: _save, isLoading: _isSaving)]),
    );
  }
}
