import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/account.dart';
import '../../data/attachments.dart';
import '../../data/expenses.dart';
import '../../data/money.dart';
import '../../data/orders.dart';
import '../../data/work.dart';
import '../../l10n/l10n.dart';
import '../../logic/attachments.dart';
import '../../logic/equipment.dart';
import '../../logic/errors.dart';
import '../../logic/expenses.dart';
import '../../logic/money.dart';
import '../../logic/order_format.dart';
import '../../logic/orders.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';

/// What the order card hands to the form: the order it shows and its rates by machine.
class OrderEdit {
  const OrderEdit({required this.order, required this.rates});

  final Order order;
  final List<OrderRate> rates;
}

/// What the order form closed with: the saved order and its rates, or a mark that the order was deleted.
class OrderFormResult {
  const OrderFormResult.saved(Order this.order, this.rates) : isDeleted = false;
  const OrderFormResult.deleted()
    : order = null,
      rates = const [],
      isDeleted = true;

  final Order? order;
  final List<OrderRate> rates;
  final bool isDeleted;
}

class _RateRow {
  _RateRow({this.equipmentId, required this.method, String unitPrice = ''}) : unitPrice = TextEditingController(text: unitPrice);

  String? equipmentId;
  String method;
  final TextEditingController unitPrice;
}

/// The form of an order: a new one, or an existing one with the delete row at the end.
class OrderFormScreen extends ConsumerStatefulWidget {
  const OrderFormScreen({super.key, this.edit, this.initialContactId});

  final OrderEdit? edit;
  final String? initialContactId;

  @override
  ConsumerState<OrderFormScreen> createState() => _OrderFormScreenState();
}

class _OrderFormScreenState extends ConsumerState<OrderFormScreen> {
  late final Order? _order = widget.edit?.order;
  late String? _contactId = _order?.contactId ?? widget.initialContactId;
  late final _title = TextEditingController(text: _order?.title ?? '');
  late final _place = TextEditingController(text: _order?.place ?? '');
  late String _method = _order?.pricingMethod ?? 'hourly';
  late final _unitPrice = TextEditingController(text: amountInputText(_order?.unitPriceMinor, _minorUnit));
  late int _roundingStep = _order?.roundingStepMinutes ?? defaultRoundingStep;
  late final _terms = TextEditingController(text: _order?.termsText ?? '');
  late String _startsOn = _order?.startsOn ?? '';
  late String _endsOn = _order?.endsOn ?? '';
  late final List<_RateRow> _rates = [
    for (final rate in widget.edit?.rates ?? const <OrderRate>[])
      _RateRow(equipmentId: rate.equipmentId, method: rate.pricingMethod, unitPrice: amountInputText(rate.unitPriceMinor, _minorUnit)),
  ];
  // A new order saved without its rates is changed, not created again, on the next try.
  late String? _savedOrderId = _order?.id;
  List<Contact> _contacts = const [];
  List<Equipment> _machines = const [];
  Map<String, OrderProblem> _problems = const {};
  bool _isSaving = false;

  int get _minorUnit => ref.read(accountProvider).value?.company?.currencyMinorUnit ?? 2;

  bool get _isFixed => _method == fixedMethod;

  @override
  void initState() {
    super.initState();
    _place.addListener(_refresh);
    _loadLists();
  }

  @override
  void dispose() {
    for (final controller in [_title, _place, _unitPrice, _terms, for (final rate in _rates) rate.unitPrice]) {
      controller.dispose();
    }
    super.dispose();
  }

  // The suggested title follows the place as it is typed.
  void _refresh() => setState(() {});

  Map<String, OrderProblem> _check() {
    return orderProblems(
      contactId: _contactId,
      method: _method,
      unitPriceText: _unitPrice.text,
      startsOn: _startsOn,
      endsOn: _endsOn,
      rates: [for (final rate in _rates) (equipmentId: rate.equipmentId, unitPriceText: rate.unitPrice.text)],
      minorUnit: _minorUnit,
    );
  }

  // A corrected field loses its error at once, without waiting for the next save.
  void _changed(VoidCallback change) {
    setState(() {
      change();
      if (_problems.isNotEmpty) {
        _problems = _check();
      }
    });
  }

  Future<void> _loadLists() async {
    try {
      final (contacts, machines) = await (ref.read(expensesDataProvider).contacts(), ref.read(workDataProvider).machines()).wait;
      if (mounted) {
        setState(() {
          _contacts = contacts;
          _machines = machines;
        });
      }
    } on Object catch (error) {
      if (mounted) {
        showPaperMessage(context, errorText(context.texts, error), isError: true);
      }
    }
  }

  Future<void> _createContact(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    // The same name typed again selects its card instead of failing.
    for (final contact in _contacts) {
      if (contact.name.toLowerCase() == trimmed.toLowerCase()) {
        _changed(() => _contactId = contact.id);
        return;
      }
    }
    try {
      final created = await ref.read(expensesDataProvider).createContact(trimmed);
      if (mounted) {
        _changed(() {
          _contacts = [..._contacts, created];
          _contactId = created.id;
        });
      }
    } on Object catch (error) {
      if (mounted) {
        showPaperMessage(context, errorText(context.texts, error), isError: true);
      }
    }
  }

  String? _problemText(AppLocalizations texts, String field) {
    return switch (_problems[field]) {
      OrderProblem.required => texts.validationRequired,
      OrderProblem.amount => texts.validationAmount,
      OrderProblem.invalidDates => texts.errorsInvalidOrderDates,
      null => null,
    };
  }

  int? _priceOf(TextEditingController controller) => controller.text.trim().isEmpty ? null : parseAmountInput(controller.text, _minorUnit);

  Future<void> _save() async {
    final texts = context.texts;
    FocusScope.of(context).unfocus();
    final problems = _check();
    setState(() => _problems = problems);
    final contactId = _contactId;
    if (problems.isNotEmpty || contactId == null || _isSaving) {
      return;
    }
    setState(() => _isSaving = true);
    final data = ref.read(ordersDataProvider);
    try {
      final saved = await data.saveOrder({
        'contact_id': contactId,
        'title': _title.text,
        'place': _place.text,
        'pricing_method': _method,
        'unit_price_minor': _priceOf(_unitPrice),
        'rounding_step_minutes': _roundingStep,
        'terms_text': _terms.text,
        'starts_on': _startsOn.isEmpty ? null : _startsOn,
        'ends_on': _endsOn.isEmpty ? null : _endsOn,
      }, id: _savedOrderId);
      _savedOrderId = saved.id;
      _title.text = saved.title;
      // A fixed price is charged as one amount, so its rates by machine are dropped.
      final rates = await data.setRates(saved.id, [
        if (!_isFixed)
          for (final rate in _rates) {'equipment_id': rate.equipmentId, 'pricing_method': rate.method, 'unit_price_minor': _priceOf(rate.unitPrice)},
      ]);
      if (!mounted) {
        return;
      }
      showPaperMessage(context, texts.commonSaved);
      Navigator.of(context).pop(OrderFormResult.saved(saved, rates));
    } on Object catch (error) {
      if (mounted) {
        setState(() => _isSaving = false);
        showPaperMessage(context, errorText(texts, error), isError: true);
      }
    }
  }

  Future<void> _confirmDelete() async {
    final order = _order;
    if (order == null) {
      return;
    }
    final texts = context.texts;
    final isConfirmed = await showPaperSheet<bool>(
      context,
      title: texts.orderFormDeleteTitle,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(12, 0, 12, 12 + MediaQuery.viewPaddingOf(sheetContext).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
              child: Text(texts.orderFormDeleteText, style: sheetContext.text.label.copyWith(color: sheetContext.colors.muted)),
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
    final files = ref.read(attachmentsDataProvider);
    try {
      final attachments = await files.list(AttachmentParent.order(order.id));
      await ref.read(ordersDataProvider).deleteOrder(order.id);
      await files.removeStored(attachments);
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(const OrderFormResult.deleted());
    } on Object catch (error) {
      if (mounted) {
        showPaperMessage(context, errorText(texts, error), isError: true);
      }
    }
  }

  void _addRate() {
    setState(() => _rates.add(_RateRow(method: _isFixed ? 'hourly' : _method)));
  }

  void _removeRate(_RateRow rate) {
    _changed(() => _rates.remove(rate));
    rate.unitPrice.dispose();
  }

  // A machine is listed once: the machines of the other rows are not offered.
  List<PickerItem> _machineItemsFor(_RateRow row) {
    final takenIds = {
      for (final rate in _rates)
        if (rate != row) rate.equipmentId,
    };
    return [
      for (final machine in _machines)
        if ((!machine.isArchived || machine.id == row.equipmentId) && !takenIds.contains(machine.id))
          PickerItem(value: machine.id, label: machine.name, description: machine.aliases.join(', '), searchText: equipmentSearchText(machine)),
    ];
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

  Widget _rateBlock(int index, _RateRow rate, List<PickerItem> machineMethodItems, String currencyCode) {
    final texts = context.texts;
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: PaperSize.blockGap),
      child: PaperBlock(
        children: [
          FieldRow(
            label: texts.orderFormMachine,
            error: _problemText(texts, 'rates.$index.equipmentId'),
            child: Row(
              children: [
                Expanded(
                  child: PickerField(
                    title: texts.orderFormMachine,
                    items: _machineItemsFor(rate),
                    value: rate.equipmentId,
                    placeholder: texts.orderFormChooseMachine,
                    recentKey: 'machine',
                    onChanged: (chosen) => _changed(() => rate.equipmentId = chosen ?? rate.equipmentId),
                  ),
                ),
                Tap(onTap: () => _removeRate(rate), label: texts.orderFormRemoveRate, minSize: 40, child: Icon(LucideIcons.x, size: 20, color: colors.muted)),
              ],
            ),
          ),
          FieldRow(
            label: texts.orderFormMethod,
            child: PickerField(
              title: texts.orderFormMethod,
              items: machineMethodItems,
              value: rate.method,
              onChanged: (chosen) => setState(() => rate.method = chosen ?? rate.method),
            ),
          ),
          FieldRow(
            label: texts.orderFormRate,
            error: _problemText(texts, 'rates.$index.unitPrice'),
            child: _withUnit(PlainField(controller: rate.unitPrice, keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (_) => _changed(() {})), currencyCode),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final colors = context.colors;
    final money = moneyOf(context, ref);
    final today = companyToday(ref);
    final order = _order;
    final noteStyle = context.text.note.copyWith(color: colors.muted);
    final contactItems = [
      for (final contact in _contacts)
        if (!contact.isArchived || contact.id == _contactId)
          PickerItem(value: contact.id, label: contact.name, description: contact.contactName.isEmpty ? null : contact.contactName),
    ];
    final methodItems = [for (final method in pricingMethods) PickerItem(value: method, label: pricingMethodsText(texts, method) ?? method)];
    final machineMethodItems = [for (final method in machinePricingMethods) PickerItem(value: method, label: pricingMethodsText(texts, method) ?? method)];
    final roundingItems = [
      for (final step in roundingSteps) PickerItem(value: '$step', label: step == 0 ? texts.orderFormNoRounding : texts.unitsMinutes('$step')),
    ];
    final hasHourly = _method == 'hourly' || (!_isFixed && _rates.any((rate) => rate.method == 'hourly'));
    String? contactName;
    for (final contact in _contacts) {
      if (contact.id == _contactId) {
        contactName = contact.name;
      }
    }
    final suggestedTitle = suggestedOrderTitle(contactName, _place.text);
    return Scaffold(
      body: PaperPage(
        bottomSpace: 24,
        children: [
          PaperTopBar(title: order == null ? texts.ordersNewTitle : texts.ordersIdEditTitle, onBack: () => Navigator.of(context).pop()),
          PaperBlock(
            children: [
              FieldRow(
                label: texts.orderFormClient,
                error: _problemText(texts, 'contactId'),
                child: PickerField(
                  title: texts.orderFormClient,
                  items: contactItems,
                  value: _contactId,
                  placeholder: texts.orderFormChooseClient,
                  recentKey: 'contact',
                  onChanged: (chosen) => _changed(() => _contactId = chosen ?? _contactId),
                  onCreate: _createContact,
                ),
              ),
              FieldRow(
                label: texts.orderFormPlace,
                child: PlainField(controller: _place, maxLength: 120),
              ),
              FieldRow(
                label: texts.orderFormTitle,
                child: PlainField(controller: _title, maxLength: 160, placeholder: suggestedTitle.isEmpty ? texts.orderFormTitleHelp : suggestedTitle),
              ),
            ],
          ),
          const SizedBox(height: PaperSize.blockGap),
          PaperBlock(
            children: [
              FieldRow(
                label: texts.orderFormMethod,
                child: PickerField(
                  title: texts.orderFormMethod,
                  items: methodItems,
                  value: _method,
                  onChanged: (chosen) => _changed(() => _method = chosen ?? _method),
                ),
              ),
              FieldRow(
                label: _isFixed ? texts.orderFormContractAmount : texts.orderFormRate,
                error: _problemText(texts, 'unitPrice'),
                child: _withUnit(PlainField(controller: _unitPrice, keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (_) => _changed(() {})), money.currencyCode),
              ),
              if (hasHourly)
                FieldRow(
                  label: texts.orderFormRounding,
                  child: PickerField(
                    title: texts.orderFormRoundingTitle,
                    items: roundingItems,
                    value: '$_roundingStep',
                    onChanged: (chosen) => setState(() => _roundingStep = int.tryParse(chosen ?? '') ?? _roundingStep),
                  ),
                ),
            ],
          ),
          Padding(padding: const EdgeInsets.fromLTRB(4, 6, 4, 0), child: Text(methodHelp(texts, _method), style: noteStyle)),
          if (!_isFixed) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 16, 4, 6),
              child: Text(texts.orderFormRatesTitle, style: context.text.caption.copyWith(color: colors.muted)),
            ),
            for (final (index, rate) in _rates.indexed) _rateBlock(index, rate, machineMethodItems, money.currencyCode),
            Align(
              alignment: Alignment.centerLeft,
              child: SmallButton(label: texts.orderFormAddRate, icon: LucideIcons.plus, onPressed: _addRate),
            ),
            Padding(padding: const EdgeInsets.fromLTRB(4, 6, 4, 0), child: Text(texts.orderFormRatesHelp, style: noteStyle)),
          ],
          const SizedBox(height: PaperSize.blockGap),
          PaperBlock(
            children: [
              FieldRow(
                label: texts.orderFormTerms,
                isStacked: true,
                child: PlainField(controller: _terms, maxLines: 8, maxLength: 4000, placeholder: texts.orderFormTermsHelp),
              ),
              FieldRow(
                label: texts.orderFormStartsOn,
                child: DateField(
                  date: _startsOn,
                  today: today,
                  placeholder: texts.orderFormNotSet,
                  isClearable: true,
                  onChanged: (date) => _changed(() => _startsOn = date),
                ),
              ),
              FieldRow(
                label: texts.orderFormEndsOn,
                error: _problemText(texts, 'endsOn'),
                child: DateField(
                  date: _endsOn,
                  today: today,
                  min: _startsOn.isEmpty ? null : _startsOn,
                  placeholder: texts.orderFormNotSet,
                  isClearable: true,
                  onChanged: (date) => _changed(() => _endsOn = date),
                ),
              ),
            ],
          ),
          if (order != null)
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
