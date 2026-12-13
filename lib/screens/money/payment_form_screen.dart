import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../data/account.dart';
import '../../data/expenses.dart';
import '../../data/money.dart';
import '../../data/payments.dart';
import '../../data/work.dart';
import '../../l10n/l10n.dart';
import '../../logic/errors.dart';
import '../../logic/expenses.dart';
import '../../logic/formats.dart';
import '../../logic/money.dart';
import '../../logic/payments.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';

/// Opens an existing payment by its id. A payment that came with an expense only points to that expense.
class PaymentEditScreen extends ConsumerStatefulWidget {
  const PaymentEditScreen({super.key, required this.paymentId});

  final String paymentId;

  @override
  ConsumerState<PaymentEditScreen> createState() => _PaymentEditScreenState();
}

class _PaymentEditScreenState extends ConsumerState<PaymentEditScreen> {
  Payment? _payment;
  bool _hasLoaded = false;
  bool _hasFailed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final payment = await ref.read(paymentsDataProvider).payment(widget.paymentId);
      if (mounted) {
        setState(() {
          _payment = payment;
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
    final payment = _payment;
    final expenseId = payment?.expenseId;
    if (payment != null && !payment.isAuto) {
      return PaymentFormScreen(payment: payment);
    }
    return Scaffold(
      body: PaperPage(
        children: [
          PaperTopBar(title: texts.moneyIdTitle, onBack: () => Navigator.of(context).pop()),
          if (_hasFailed)
            LoadFailed(onRetry: _load)
          else if (!_hasLoaded)
            const SkeletonRows()
          else if (payment == null)
            EmptyLine(text: texts.errorsPaymentNotFound)
          else
            PaperBlock(
              padding: const EdgeInsets.all(12),
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(texts.moneyIdAutoText, style: context.text.label.copyWith(color: context.colors.muted)),
                    if (expenseId != null) ...[
                      const SizedBox(height: 12),
                      PrimaryButton(
                        label: texts.moneyIdOpenExpense,
                        icon: LucideIcons.receipt,
                        onPressed: () => context.pushReplacement('/expenses/entry/$expenseId'),
                      ),
                    ],
                  ],
                ),
              ],
            ),
        ],
      ),
    );
  }
}

enum _PartyKind { contact, employee }

/// The form of a payment. Closes with the saved or deleted payment, back on the screen it was opened from.
class PaymentFormScreen extends ConsumerStatefulWidget {
  const PaymentFormScreen({
    super.key,
    this.payment,
    this.initialDirection,
    this.initialContactId,
    this.initialExpenseId,
    this.initialEmployeeId,
    this.initialOrderId,
    this.initialAmountMinor,
  });

  final Payment? payment;
  final String? initialDirection;
  final String? initialContactId;
  final String? initialExpenseId;
  final String? initialEmployeeId;
  final String? initialOrderId;
  final int? initialAmountMinor;

  @override
  ConsumerState<PaymentFormScreen> createState() => _PaymentFormScreenState();
}

class _PaymentFormScreenState extends ConsumerState<PaymentFormScreen> {
  final _scroll = ScrollController();
  late final TextEditingController _amount;
  late final TextEditingController _description;
  late final TextEditingController _reference;
  late String _direction;
  late String _paymentDate;
  late _PartyKind _partyKind;
  String? _contactId;
  String? _employeeId;
  String? _expenseId;
  String? _orderId;
  late bool _needsReview;

  List<Contact> _contacts = const [];
  List<EmployeeOption> _employees = const [];
  List<Expense> _unpaidExpenses = const [];
  Map<String, int> _paidAmounts = const {};
  List<OrderOption> _orders = const [];
  Map<String, int> _orderDebts = const {};
  List<ContactBalance> _contactBalances = const [];
  Map<String, int> _employeeBalances = const {};
  Map<PaymentField, PaymentProblem> _problems = const {};
  // The id is chosen here, so a save that is sent twice creates one payment.
  String _draftId = const Uuid().v4();
  bool _isSaving = false;
  bool _shouldAddAnother = false;
  int _formRound = 0;

  int get _minorUnit => ref.read(accountProvider).value?.company?.currencyMinorUnit ?? 2;

  String? get _startDate => ref.read(accountProvider).value?.company?.trackingStartOn;

  bool get _isOut => _direction == paymentOut;

  bool get _isEmployee => _partyKind == _PartyKind.employee;

  int? get _amountMinor => parseAmountInput(_amount.text, _minorUnit);

  // The payment was started from a card, so the Money list is not where the user returns.
  bool get _hasOrigin => widget.initialContactId != null || widget.initialExpenseId != null || widget.initialEmployeeId != null || widget.initialOrderId != null;

  @override
  void initState() {
    super.initState();
    final payment = widget.payment;
    _amount = TextEditingController(text: amountInputText(payment?.amountMinor ?? widget.initialAmountMinor, _minorUnit));
    _description = TextEditingController(text: payment?.description ?? '');
    _reference = TextEditingController(text: payment?.reference ?? '');
    _direction = payment?.direction ?? (widget.initialDirection == paymentOut ? paymentOut : paymentIn);
    _paymentDate = payment?.paymentDate ?? companyToday(ref);
    _contactId = payment?.contactId ?? widget.initialContactId;
    _employeeId = payment?.employeeId ?? widget.initialEmployeeId;
    _partyKind = _employeeId != null ? _PartyKind.employee : _PartyKind.contact;
    _expenseId = payment?.expenseId ?? widget.initialExpenseId;
    _orderId = payment?.orderId ?? widget.initialOrderId;
    _needsReview = payment?.needsReview ?? false;
    _amount.addListener(_recheck);
    _loadLists();
  }

  @override
  void dispose() {
    for (final controller in [_amount, _description, _reference]) {
      controller.dispose();
    }
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _loadLists() async {
    final data = ref.read(paymentsDataProvider);
    try {
      final (contacts, employees, unpaidExpenses, paidAmounts, orders, orderDebts) = await (
        ref.read(expensesDataProvider).contacts(),
        data.employees(),
        data.unpaidExpenses(),
        data.paidAmounts(),
        ref.read(workDataProvider).orders(),
        data.orderDebts(),
      ).wait;
      if (!mounted) {
        return;
      }
      setState(() {
        _contacts = contacts;
        _employees = employees;
        _unpaidExpenses = unpaidExpenses;
        _paidAmounts = paidAmounts;
        _orders = orders;
        _orderDebts = orderDebts;
      });
      _followParty();
    } on Object {
      if (mounted) {
        showPaperMessage(context, context.texts.errorsUnknown, isError: true);
      }
      return;
    }
    // The debts are only a hint under the chosen party, so the form works without them.
    try {
      final (contactBalances, employeeBalances) = await (data.contactBalances(), data.employeeBalances()).wait;
      if (mounted) {
        setState(() {
          _contactBalances = contactBalances;
          _employeeBalances = employeeBalances;
        });
      }
    } on Object {
      // No hints this time.
    }
  }

  Map<PaymentField, PaymentProblem> _check() {
    return paymentProblems(
      paymentDate: _paymentDate,
      today: companyToday(ref),
      startDate: _startDate,
      partyId: _isEmployee ? _employeeId : _contactId,
      amountMinor: _amountMinor,
    );
  }

  // After a failed save the errors follow the fields, so a corrected field loses its error at once.
  void _recheck() {
    if (_problems.isNotEmpty && mounted) {
      setState(() => _problems = _check());
    }
  }

  Expense? get _linkedExpense {
    for (final expense in _unpaidExpenses) {
      if (expense.id == _expenseId) {
        return expense;
      }
    }
    return null;
  }

  int _remaining(Expense expense) => remainingToPay(expense, _paidAmounts, edited: widget.payment);

  // A purchase is paid to its own contact and an order is paid by its own client:
  // the link does not survive another party or the other direction.
  void _followParty() {
    final expense = _linkedExpense;
    final hasWrongExpense = expense != null && (!_isOut || _isEmployee || expense.contactId != _contactId);
    var hasWrongOrder = false;
    for (final order in _orders) {
      if (order.id == _orderId && (_isOut || _isEmployee || order.contactId != _contactId)) {
        hasWrongOrder = true;
      }
    }
    _recheck();
    if (hasWrongExpense || hasWrongOrder) {
      setState(() {
        _expenseId = hasWrongExpense ? null : _expenseId;
        _orderId = hasWrongOrder ? null : _orderId;
      });
    }
    _offerRemaining();
  }

  // Choosing a purchase offers what is left to pay for it.
  void _offerRemaining() {
    final expense = _linkedExpense;
    if (expense != null && _amount.text.trim().isEmpty && _remaining(expense) > 0) {
      _amount.text = amountInputText(_remaining(expense), _minorUnit);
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
        setState(() => _contactId = contact.id);
        _followParty();
        return;
      }
    }
    try {
      final created = await ref.read(expensesDataProvider).createContact(trimmed);
      if (mounted) {
        setState(() {
          _contacts = [..._contacts, created];
          _contactId = created.id;
        });
        _followParty();
      }
    } on Object catch (error) {
      if (mounted) {
        showPaperMessage(context, errorText(context.texts, error), isError: true);
      }
    }
  }

  String? _problemText(AppLocalizations texts, PaymentField field) {
    return switch (_problems[field]) {
      PaymentProblem.date => texts.validationDate,
      PaymentProblem.dateInFuture => texts.validationDateInFuture,
      PaymentProblem.dateBeforeStart => texts.validationDateBeforeStart,
      PaymentProblem.partyRequired => texts.errorsPaymentPartyRequired,
      PaymentProblem.amount => texts.validationAmount,
      null => null,
    };
  }

  void _resetForNext() {
    setState(() {
      _draftId = const Uuid().v4();
      _contactId = null;
      _employeeId = null;
      _amount.clear();
      _expenseId = null;
      _orderId = null;
      _description.clear();
      _reference.clear();
      _needsReview = false;
      _problems = const {};
      _formRound += 1;
    });
    if (_scroll.hasClients) {
      _scroll.jumpTo(0);
    }
    // The next payment sees what the saved one has just paid.
    _loadLists();
  }

  // The Money list shows the period of the saved payment, with its filters kept.
  void _showInList(Payment payment) {
    if (_hasOrigin) {
      return;
    }
    final filters = ref.read(moneyFiltersProvider);
    final period = filters.period(companyToday(ref));
    if (payment.paymentDate.compareTo(period.from) < 0 || payment.paymentDate.compareTo(period.to) > 0) {
      ref.read(moneyFiltersProvider.notifier).set(filters.withPeriod(period.shiftedTo(payment.paymentDate)));
    }
  }

  Future<void> _save({required bool shouldAddAnother}) async {
    final texts = context.texts;
    FocusScope.of(context).unfocus();
    final partyId = _isEmployee ? _employeeId : _contactId;
    final amountMinor = _amountMinor;
    final problems = _check();
    setState(() => _problems = problems);
    if (problems.isNotEmpty || partyId == null || amountMinor == null || _isSaving) {
      return;
    }
    setState(() {
      _isSaving = true;
      _shouldAddAnother = shouldAddAnother;
    });
    try {
      final saved = await ref.read(paymentsDataProvider).savePayment(
        {
          'payment_date': _paymentDate,
          'direction': _direction,
          'amount_minor': amountMinor,
          'contact_id': _isEmployee ? null : partyId,
          'employee_id': _isEmployee ? partyId : null,
          'expense_id': _isOut && !_isEmployee ? _expenseId : null,
          'order_id': !_isOut && !_isEmployee ? _orderId : null,
          'description': _description.text,
          'reference': _reference.text,
          'needs_review': _needsReview,
        },
        id: widget.payment?.id,
        draftId: _draftId,
      );
      if (!mounted) {
        return;
      }
      setState(() => _isSaving = false);
      _showInList(saved);
      showPaperMessage(context, texts.commonSaved);
      if (shouldAddAnother) {
        _resetForNext();
        return;
      }
      Navigator.of(context).pop(saved);
    } on Object catch (error) {
      if (mounted) {
        setState(() => _isSaving = false);
        showPaperMessage(context, errorText(texts, error), isError: true);
      }
    }
  }

  Future<void> _confirmDelete() async {
    final payment = widget.payment;
    if (payment == null) {
      return;
    }
    final texts = context.texts;
    final isConfirmed = await showPaperSheet<bool>(
      context,
      title: texts.paymentFormDeleteTitle,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(12, 0, 12, 12 + MediaQuery.viewPaddingOf(sheetContext).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
              child: Text(texts.paymentFormDeleteText, style: sheetContext.text.label.copyWith(color: sheetContext.colors.muted)),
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
      await ref.read(paymentsDataProvider).deletePayment(payment.id);
      if (!mounted) {
        return;
      }
      showPaperMessage(context, texts.moneyIdDeletedToast);
      Navigator.of(context).pop(payment);
    } on Object catch (error) {
      if (mounted) {
        showPaperMessage(context, errorText(texts, error), isError: true);
      }
    }
  }

  // The debt of the chosen contact, on the side this payment changes.
  String? _contactHint(AppLocalizations texts, Money money) {
    for (final balance in _contactBalances) {
      if (balance.contactId == _contactId) {
        if (_isOut) {
          return balance.payableMinor > 0 ? texts.paymentFormWeOwe(money.format(balance.payableMinor)) : null;
        }
        return balance.receivableMinor > 0 ? texts.paymentFormOwes(money.format(balance.receivableMinor)) : null;
      }
    }
    return null;
  }

  String? _employeeHint(AppLocalizations texts, Money money) {
    final owed = _employeeBalances[_employeeId] ?? 0;
    if (owed == 0) {
      return null;
    }
    return owed > 0 ? texts.paymentFormWeOwe(money.format(owed)) : texts.paymentFormAdvance(money.format(-owed));
  }

  String _leftToPayText(AppLocalizations texts, Money money, Expense expense) {
    final remaining = _remaining(expense);
    return texts.paymentFormLeftToPay(money.format(remaining > 0 ? remaining : 0));
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final colors = context.colors;
    final locale = context.localeCode;
    final money = moneyOf(context, ref);
    final payment = widget.payment;
    final today = companyToday(ref);
    final partyLabel = _isOut ? texts.paymentFormContactTo : texts.paymentFormContactFrom;

    final contactItems = [
      for (final contact in _contacts)
        if (!contact.isArchived || contact.id == _contactId)
          PickerItem(value: contact.id, label: contact.name, description: contact.contactName.isEmpty ? null : contact.contactName),
    ];
    final employeeItems = [
      for (final employee in _employees)
        if (!employee.isArchived || employee.id == _employeeId) PickerItem(value: employee.id, label: employee.name),
    ];
    final expenseItems = [
      if (!_isEmployee)
        for (final expense in _unpaidExpenses)
          if (expense.contactId == _contactId && (_remaining(expense) > 0 || expense.id == _expenseId))
            PickerItem(
              value: expense.id,
              label: expense.description,
              description: [
                formatWorkDate(locale, expense.expenseDate, hasDay: true, month: MonthStyle.short),
                _leftToPayText(texts, money, expense),
              ].join(' · '),
            ),
    ];
    // Money received from a client can name one of that client's orders.
    final orderItems = [
      if (!_isOut && !_isEmployee)
        for (final order in _orders)
          if (order.contactId == _contactId && (order.isActive || (_orderDebts[order.id] ?? 0) > 0 || order.id == _orderId))
            PickerItem(
              value: order.id,
              label: order.title,
              description: (_orderDebts[order.id] ?? 0) > 0 ? texts.paymentFormOwes(money.format(_orderDebts[order.id] ?? 0)) : null,
            ),
    ];
    final linkedExpense = _linkedExpense;
    final orderDebt = _orderDebts[_orderId] ?? 0;

    return Scaffold(
      body: PaperPage(
        controller: _scroll,
        bottomSpace: 24,
        children: [
          PaperTopBar(title: payment == null ? texts.moneyNewTitle : texts.moneyIdTitle, onBack: () => Navigator.of(context).pop()),
          PaperBlock(
            key: ValueKey('main-$_formRound'),
            children: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: Semantics(
                  label: texts.paymentFormDirection,
                  child: Segmented<String>(
                    items: {paymentIn: texts.paymentsIn, paymentOut: texts.paymentsOut},
                    value: _direction,
                    isFull: true,
                    onChanged: (direction) {
                      setState(() => _direction = direction);
                      _followParty();
                    },
                  ),
                ),
              ),
              FieldRow(
                label: texts.paymentFormAmount(money.currencyCode),
                isStacked: true,
                error: _problemText(texts, PaymentField.amount),
                child: PlainField(controller: _amount, isAmount: true, placeholder: '0'),
              ),
              FieldRow(
                label: texts.paymentFormDate,
                error: _problemText(texts, PaymentField.paymentDate),
                child: DateField(date: _paymentDate, today: today, min: _startDate, max: today, onChanged: (date) {
                    setState(() => _paymentDate = date);
                    _recheck();
                  }),
              ),
            ],
          ),
          const SizedBox(height: PaperSize.blockGap),
          PaperBlock(
            children: [
              if (_employees.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Semantics(
                    label: texts.paymentFormPartyKind,
                    child: Segmented<_PartyKind>(
                      items: {_PartyKind.contact: texts.paymentFormPartyKindsContact, _PartyKind.employee: texts.paymentFormPartyKindsEmployee},
                      value: _partyKind,
                      isFull: true,
                      onChanged: (kind) {
                        setState(() => _partyKind = kind);
                        _followParty();
                      },
                    ),
                  ),
                ),
              if (_isEmployee)
                FieldRow(
                  label: partyLabel,
                  error: _problemText(texts, PaymentField.party),
                  child: PickerField(
                    title: partyLabel,
                    items: employeeItems,
                    value: _employeeId,
                    placeholder: texts.paymentFormChooseEmployee,
                    hint: _employeeHint(texts, money),
                    onChanged: (chosen) {
                      setState(() => _employeeId = chosen ?? _employeeId);
                      _recheck();
                    },
                  ),
                )
              else
                FieldRow(
                  label: partyLabel,
                  error: _problemText(texts, PaymentField.party),
                  child: PickerField(
                    title: partyLabel,
                    items: contactItems,
                    value: _contactId,
                    placeholder: texts.paymentFormChooseContact,
                    hint: _contactHint(texts, money),
                    recentKey: 'contact',
                    onChanged: (chosen) {
                      setState(() => _contactId = chosen ?? _contactId);
                      _followParty();
                    },
                    onCreate: _createContact,
                  ),
                ),
              if (_isOut && expenseItems.isNotEmpty)
                FieldRow(
                  label: texts.paymentFormExpense,
                  child: PickerField(
                    title: texts.paymentFormExpense,
                    items: expenseItems,
                    value: _expenseId,
                    placeholder: texts.paymentFormNoExpense,
                    hint: linkedExpense == null ? null : _leftToPayText(texts, money, linkedExpense),
                    isClearable: true,
                    onChanged: (chosen) {
                      setState(() => _expenseId = chosen);
                      _offerRemaining();
                    },
                  ),
                ),
              if (!_isOut && orderItems.isNotEmpty)
                FieldRow(
                  label: texts.paymentFormOrder,
                  child: PickerField(
                    title: texts.paymentFormOrder,
                    items: orderItems,
                    value: _orderId,
                    placeholder: texts.ordersNoOrder,
                    hint: orderDebt > 0 ? texts.paymentFormOwes(money.format(orderDebt)) : null,
                    isClearable: true,
                    onChanged: (chosen) => setState(() => _orderId = chosen),
                  ),
                ),
            ],
          ),
          if (_isEmployee)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
              child: Text(_isOut ? texts.paymentFormEmployeeOutHelp : texts.paymentFormEmployeeInHelp, style: context.text.note.copyWith(color: colors.muted)),
            ),
          const SizedBox(height: PaperSize.blockGap),
          PaperBlock(
            key: ValueKey('notes-$_formRound'),
            children: [
              FieldRow(
                label: texts.paymentFormDescription,
                child: PlainField(controller: _description, maxLength: 500),
              ),
              FieldRow(
                label: texts.paymentFormReference,
                child: PlainField(controller: _reference, maxLength: 120, textCapitalization: TextCapitalization.none),
              ),
            ],
          ),
          const SizedBox(height: PaperSize.blockGap),
          ReviewSwitch(
            hint: _needsReview ? texts.paymentFormNeedsReviewOn : texts.paymentFormNeedsReviewOff,
            isOn: _needsReview,
            onChanged: (isOn) => setState(() => _needsReview = isOn),
          ),
          if (payment != null)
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
      bottomNavigationBar: KeyboardActionBar(
        children: [
          if (payment == null)
            SecondaryButton(
              label: texts.paymentFormSaveAndAdd,
              isLoading: _isSaving && _shouldAddAnother,
              onPressed: () => _save(shouldAddAnother: true),
            ),
          PrimaryButton(label: texts.commonSave, isLoading: _isSaving && !_shouldAddAnother, onPressed: () => _save(shouldAddAnother: false)),
        ],
      ),
    );
  }
}
