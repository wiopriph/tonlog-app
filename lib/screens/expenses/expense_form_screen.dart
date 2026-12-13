import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../data/account.dart';
import '../../data/attachments.dart';
import '../../data/expenses.dart';
import '../../data/money.dart';
import '../../data/payments.dart';
import '../../data/work.dart';
import '../../l10n/l10n.dart';
import '../../logic/attachments.dart';
import '../../logic/equipment.dart';
import '../../logic/errors.dart';
import '../../logic/expenses.dart';
import '../../logic/formats.dart';
import '../../logic/money.dart';
import '../../logic/payments.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';
import '../money/payment_list.dart';

/// Opens an existing expense by its id: what is paid of a purchase on credit, then the form.
class ExpenseEditScreen extends ConsumerStatefulWidget {
  const ExpenseEditScreen({super.key, required this.expenseId});

  final String expenseId;

  @override
  ConsumerState<ExpenseEditScreen> createState() => _ExpenseEditScreenState();
}

class _ExpenseEditScreenState extends ConsumerState<ExpenseEditScreen> {
  Expense? _expense;
  List<Payment> _payments = const [];
  bool _hasLoaded = false;
  bool _hasFailed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = ref.read(expensesDataProvider);
    try {
      final expense = await data.expense(widget.expenseId);
      final payments = expense != null && !expense.isPaidNow ? await ref.read(paymentsDataProvider).expensePayments(expense.id) : const <Payment>[];
      if (mounted) {
        setState(() {
          _expense = expense;
          _payments = payments;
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

  // The payment form closes back here; the block then shows what is paid now.
  Future<void> _openPayment(String location) async {
    await context.push(location);
    if (mounted) {
      await _load();
    }
  }

  // A purchase on credit is paid by payments to its contact; payments to clarify do not count yet.
  Widget _creditBlock(Expense expense) {
    final texts = context.texts;
    final colors = context.colors;
    final money = moneyOf(context, ref);
    var paidTotal = 0;
    for (final payment in _payments) {
      paidTotal += payment.needsReview ? 0 : payment.amountMinor;
    }
    final left = leftToPay(expense, {expense.id: paidTotal});
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PaperBlock(
          padding: const EdgeInsets.all(12),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        texts.expensesIdPaid(money.format(paidTotal), money.format(expense.amountMinor ?? 0)),
                        style: context.text.numeric(context.text.note).copyWith(color: colors.muted),
                      ),
                      Text(
                        left > 0 ? texts.expensesIdLeftToPay(money.format(left)) : texts.expensesIdPaidInFull,
                        style: context.text.numeric(context.text.value).copyWith(fontWeight: FontWeight.w600, color: left > 0 ? colors.danger : colors.ink),
                      ),
                    ],
                  ),
                ),
                if (left > 0) ...[
                  const SizedBox(width: 12),
                  SmallButton(
                    label: texts.expensesIdPay,
                    icon: LucideIcons.arrowUpRight,
                    onPressed: () => _openPayment('/money/new?direction=out&contact=${expense.contactId}&expense=${expense.id}'),
                  ),
                ],
              ],
            ),
          ],
        ),
        if (_payments.isNotEmpty) ...[
          const SizedBox(height: PaperSize.blockGap),
          PaymentList(payments: _payments, isPartyHidden: true, onOpen: (payment) => _openPayment('/money/entry/${payment.id}')),
        ],
        const SizedBox(height: PaperSize.blockGap),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final expense = _expense;
    if (expense != null) {
      final isOnCredit = !expense.isPaidNow && expense.contactId != null;
      return ExpenseFormScreen(expense: expense, header: isOnCredit ? _creditBlock(expense) : null);
    }
    return Scaffold(
      body: PaperPage(
        children: [
          PaperTopBar(title: texts.expensesIdTitle, onBack: () => Navigator.of(context).pop()),
          if (_hasFailed) LoadFailed(onRetry: _load) else if (_hasLoaded) EmptyLine(text: texts.errorsExpenseNotFound) else const SkeletonRows(),
        ],
      ),
    );
  }
}

/// The form of an expense. Closes with the saved or deleted expense.
class ExpenseFormScreen extends ConsumerStatefulWidget {
  const ExpenseFormScreen({
    super.key,
    this.expense,
    this.header,
    this.initialDate,
    this.initialEquipmentId,
    this.initialRepairId,
    this.initialContactId,
  });

  final Expense? expense;

  /// Shown above the fields: what is paid of a purchase on credit.
  final Widget? header;
  final String? initialDate;
  final String? initialEquipmentId;
  final String? initialRepairId;
  final String? initialContactId;

  @override
  ConsumerState<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends ConsumerState<ExpenseFormScreen> {
  final _scroll = ScrollController();
  late final TextEditingController _amount;
  late final TextEditingController _description;
  late final TextEditingController _liters;
  late final TextEditingController _notes;
  late final TextEditingController _sourceText;
  late String _expenseDate;
  String? _category;
  String? _equipmentId;
  String? _repairId;
  String? _contactId;
  String? _orderId;
  late bool _isPaidNow;
  late bool _needsReview;

  List<Equipment> _machines = const [];
  List<Repair> _repairs = const [];
  List<Contact> _contacts = const [];
  List<OrderOption> _orders = const [];
  List<PickedFile> _pendingFiles = const [];
  Map<ExpenseField, ExpenseProblem> _problems = const {};
  // The id is chosen here, so a save that is sent twice creates one expense.
  String _draftId = const Uuid().v4();
  bool _isSaving = false;
  bool _shouldAddAnother = false;
  int _formRound = 0;

  int get _minorUnit => ref.read(accountProvider).value?.company?.currencyMinorUnit ?? 2;

  bool get _isFuel => _category == fuelCategory;

  int? get _amountMinor => parseAmountInput(_amount.text, _minorUnit);

  double? get _litersValue => parseLitersInput(_liters.text);

  @override
  void initState() {
    super.initState();
    final expense = widget.expense;
    final liters = expense?.fuelLiters;
    _amount = _watched(amountInputText(expense?.amountMinor, _minorUnit));
    _description = TextEditingController(text: expense?.description ?? '');
    _liters = _watched(liters != null && liters > 0 ? _litersText(liters) : '');
    _notes = TextEditingController(text: expense?.notes ?? '');
    _sourceText = TextEditingController(text: expense?.sourceText ?? '');
    _expenseDate = expense?.expenseDate ?? widget.initialDate ?? companyToday(ref);
    _category = expense?.category;
    _equipmentId = expense?.equipmentId ?? widget.initialEquipmentId;
    _repairId = expense?.repairId ?? widget.initialRepairId;
    _contactId = expense?.contactId ?? widget.initialContactId;
    _orderId = expense?.orderId;
    _isPaidNow = expense?.isPaidNow ?? true;
    _needsReview = expense?.needsReview ?? false;
    if (expense == null) {
      // A receipt photographed from the list comes already attached.
      final receipt = ref.read(pendingReceiptProvider);
      if (receipt != null) {
        _pendingFiles = [receipt];
        Future.microtask(() => ref.read(pendingReceiptProvider.notifier).set(null));
      }
    }
    _loadLists();
  }

  @override
  void dispose() {
    for (final controller in [_amount, _description, _liters, _notes, _sourceText]) {
      controller.dispose();
    }
    _scroll.dispose();
    super.dispose();
  }

  // The price of a liter follows every keystroke.
  TextEditingController _watched(String text) {
    return TextEditingController(text: text)..addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
  }

  // 50.0 -> '50', 30.5 -> '30.5', as the web form shows a saved number.
  String _litersText(double liters) => liters == liters.truncateToDouble() ? liters.toStringAsFixed(0) : '$liters';

  Future<void> _loadLists() async {
    final data = ref.read(expensesDataProvider);
    final work = ref.read(workDataProvider);
    try {
      final (machines, repairs, contacts, orders) = await (work.machines(), data.repairs(), data.contacts(), work.orders()).wait;
      if (mounted) {
        setState(() {
          _machines = machines;
          _repairs = repairs;
          _contacts = contacts;
          _orders = orders;
        });
        _followRepair();
      }
    } on Object {
      if (mounted) {
        showPaperMessage(context, context.texts.errorsUnknown, isError: true);
      }
    }
  }

  // A repair fixes the machine: its expenses always belong to the machine being repaired.
  void _followRepair() {
    for (final repair in _repairs) {
      if (repair.id == _repairId && _equipmentId != repair.equipmentId) {
        setState(() => _equipmentId = repair.equipmentId);
      }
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

  Future<void> _createContact(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    // The same shop typed again selects its card instead of failing.
    for (final contact in _contacts) {
      if (contact.name.toLowerCase() == trimmed.toLowerCase()) {
        setState(() => _contactId = contact.id);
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
      }
    } on Object catch (error) {
      if (mounted) {
        showPaperMessage(context, errorText(context.texts, error), isError: true);
      }
    }
  }

  String? _problemText(AppLocalizations texts, ExpenseField field) {
    return switch (_problems[field]) {
      ExpenseProblem.date => texts.validationDate,
      ExpenseProblem.dateInFuture => texts.validationDateInFuture,
      ExpenseProblem.required => texts.validationRequired,
      ExpenseProblem.amount => texts.validationAmount,
      ExpenseProblem.number => texts.validationNumber,
      ExpenseProblem.contactRequiredForUnpaid => texts.errorsContactRequiredForUnpaid,
      null => null,
    };
  }

  void _resetForNext() {
    setState(() {
      _draftId = const Uuid().v4();
      _pendingFiles = const [];
      _description.clear();
      _amount.clear();
      _liters.clear();
      _notes.clear();
      _sourceText.clear();
      _category = null;
      _equipmentId = null;
      _repairId = null;
      _contactId = null;
      _orderId = null;
      _isPaidNow = true;
      _needsReview = false;
      _problems = const {};
      _formRound += 1;
    });
    if (_scroll.hasClients) {
      _scroll.jumpTo(0);
    }
  }

  // Returns false when at least one file was left out; the expense itself is already saved.
  Future<bool> _uploadPending(String expenseId) async {
    final data = ref.read(attachmentsDataProvider);
    var hasFailure = false;
    for (final file in _pendingFiles) {
      try {
        await data.upload(file, AttachmentParent.expense(expenseId));
      } on Object {
        hasFailure = true;
      }
    }
    return !hasFailure;
  }

  // The list shows the period of the saved expense, with its filters kept.
  void _showInList(Expense expense) {
    if (widget.initialRepairId != null) {
      return;
    }
    final today = companyToday(ref);
    final filters = ref.read(expenseFiltersProvider);
    final period = filters.period(today);
    if (expense.expenseDate.compareTo(period.from) < 0 || expense.expenseDate.compareTo(period.to) > 0) {
      ref.read(expenseFiltersProvider.notifier).set(filters.withPeriod(period.shiftedTo(expense.expenseDate)));
    }
  }

  Future<void> _save({required bool shouldAddAnother}) async {
    final texts = context.texts;
    FocusScope.of(context).unfocus();
    final problems = expenseProblems(
      expenseDate: _expenseDate,
      today: companyToday(ref),
      description: _description.text,
      amountText: _amount.text,
      amountMinor: _amountMinor,
      category: _category,
      litersText: _liters.text,
      liters: _litersValue,
      contactId: _contactId,
      isPaidNow: _isPaidNow,
      needsReview: _needsReview,
    );
    setState(() => _problems = problems);
    final category = _category;
    if (problems.isNotEmpty || category == null || _isSaving) {
      return;
    }
    setState(() {
      _isSaving = true;
      _shouldAddAnother = shouldAddAnother;
    });
    final Expense saved;
    try {
      saved = await ref.read(expensesDataProvider).saveExpense(
        {
          'expense_date': _expenseDate,
          'description': _description.text,
          'amount_minor': _amountMinor,
          'category': category,
          'equipment_id': _equipmentId,
          'repair_id': _repairId,
          'contact_id': _contactId,
          'order_id': _orderId,
          'fuel_liters': _isFuel ? _litersValue : null,
          'is_paid_now': _isPaidNow,
          'needs_review': _needsReview,
          'source_text': _sourceText.text,
          'notes': _notes.text,
        },
        id: widget.expense?.id,
        draftId: _draftId,
      );
    } on Object catch (error) {
      if (mounted) {
        setState(() => _isSaving = false);
        showPaperMessage(context, errorText(texts, error), isError: true);
      }
      return;
    }
    final hasUploadedAll = await _uploadPending(saved.id);
    if (!mounted) {
      return;
    }
    setState(() => _isSaving = false);
    _showInList(saved);
    if (!hasUploadedAll) {
      // The expense is saved; its screen is where the missing files are added again.
      showPaperMessage(context, texts.attachmentsNotUploaded, isError: true);
      context.pushReplacement('/expenses/entry/${saved.id}');
      return;
    }
    showPaperMessage(context, texts.commonSaved);
    if (shouldAddAnother) {
      _resetForNext();
      return;
    }
    Navigator.of(context).pop(saved);
  }

  Future<void> _confirmDelete() async {
    final expense = widget.expense;
    if (expense == null) {
      return;
    }
    final texts = context.texts;
    final isConfirmed = await showPaperSheet<bool>(
      context,
      title: texts.expenseFormDeleteTitle,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(12, 0, 12, 12 + MediaQuery.viewPaddingOf(sheetContext).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
              child: Text(texts.expenseFormDeleteText, style: sheetContext.text.label.copyWith(color: sheetContext.colors.muted)),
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
      final attachments = await files.list(AttachmentParent.expense(expense.id));
      await ref.read(expensesDataProvider).deleteExpense(expense.id);
      await files.removeStored(attachments);
      if (!mounted) {
        return;
      }
      showPaperMessage(context, texts.expensesIdDeletedToast);
      Navigator.of(context).pop(expense);
    } on Object catch (error) {
      if (mounted) {
        showPaperMessage(context, errorText(texts, error), isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final colors = context.colors;
    final locale = context.localeCode;
    final money = moneyOf(context, ref);
    final expense = widget.expense;
    final today = companyToday(ref);

    final machineItems = [
      for (final machine in _machines)
        if (!machine.isArchived || machine.id == _equipmentId)
          PickerItem(value: machine.id, label: machine.name, description: machine.aliases.join(', '), searchText: equipmentSearchText(machine)),
    ];
    // Open repairs first; a finished one stays available because the mechanic's bill may come later.
    final repairItems = [
      for (final isOpen in [true, false])
        for (final repair in _repairs)
          if (repair.isOpen == isOpen)
            PickerItem(
              value: repair.id,
              label: repair.title,
              description: [
                _machineName(repair.equipmentId),
                formatWorkDate(locale, repair.startedOn, hasDay: true, month: MonthStyle.short),
              ].where((part) => part.isNotEmpty).join(' · '),
            ),
    ];
    final contactItems = [
      for (final contact in _contacts)
        if (!contact.isArchived || contact.id == _contactId)
          PickerItem(value: contact.id, label: contact.name, description: contact.contactName.isEmpty ? null : contact.contactName),
    ];
    final orderItems = [
      for (final order in _orders)
        if (order.isActive || order.id == _orderId) PickerItem(value: order.id, label: order.title),
    ];
    final literPrice = _isFuel ? pricePerLiterMinor(_amountMinor, _litersValue) : null;

    return Scaffold(
      body: PaperPage(
        controller: _scroll,
        bottomSpace: 24,
        children: [
          PaperTopBar(title: expense == null ? texts.expensesNewTitle : texts.expensesIdTitle, onBack: () => Navigator.of(context).pop()),
          ?widget.header,
          PaperBlock(
            key: ValueKey('main-$_formRound'),
            children: [
              FieldRow(
                label: texts.expenseFormAmount(money.currencyCode),
                isStacked: true,
                error: _problemText(texts, ExpenseField.amount),
                child: PlainField(controller: _amount, isAmount: true, placeholder: '0'),
              ),
              FieldRow(
                label: texts.expenseFormDescription,
                error: _problemText(texts, ExpenseField.description),
                child: PlainField(controller: _description, maxLength: 200, placeholder: texts.expenseFormDescriptionHelp),
              ),
              FieldRow(
                label: texts.expenseFormCategory,
                error: _problemText(texts, ExpenseField.category),
                child: PickerField(
                  title: texts.expenseFormCategory,
                  items: [for (final category in expenseCategories) PickerItem(value: category, label: expenseCategoriesText(texts, category) ?? category)],
                  value: _category,
                  placeholder: texts.expenseFormChooseCategory,
                  onChanged: (chosen) => setState(() => _category = chosen ?? _category),
                ),
              ),
              if (_isFuel)
                FieldRow(
                  label: texts.expenseFormLiters,
                  error: _problemText(texts, ExpenseField.liters),
                  child: Row(
                    children: [
                      ShortField(controller: _liters, label: texts.expenseFormLiters, isDecimal: true, maxLength: 13, width: 80),
                      if (literPrice != null)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: Text(
                              texts.expenseFormPricePerLiter(money.format(literPrice)),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.numeric(context.text.label).copyWith(color: colors.muted),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              FieldRow(
                label: texts.expenseFormDate,
                error: _problemText(texts, ExpenseField.expenseDate),
                child: DateField(date: _expenseDate, today: today, max: today, onChanged: (date) => setState(() => _expenseDate = date)),
              ),
            ],
          ),
          const SizedBox(height: PaperSize.blockGap),
          PaperBlock(
            children: [
              FieldRow(
                label: texts.expenseFormMachine,
                child: PickerField(
                  title: texts.expenseFormMachine,
                  items: machineItems,
                  value: _equipmentId,
                  placeholder: texts.expenseFormNoMachine,
                  recentKey: 'machine',
                  isClearable: true,
                  isDisabled: _repairId != null,
                  onChanged: (chosen) => setState(() => _equipmentId = chosen),
                ),
              ),
              if (repairItems.isNotEmpty)
                FieldRow(
                  label: texts.expenseFormRepair,
                  child: PickerField(
                    title: texts.expenseFormRepair,
                    items: repairItems,
                    value: _repairId,
                    placeholder: texts.expenseFormNoRepair,
                    isClearable: true,
                    onChanged: (chosen) {
                      setState(() => _repairId = chosen);
                      _followRepair();
                    },
                  ),
                ),
              FieldRow(
                label: texts.expenseFormContact,
                error: _problemText(texts, ExpenseField.contactId),
                child: PickerField(
                  title: texts.expenseFormContact,
                  items: contactItems,
                  value: _contactId,
                  placeholder: texts.expenseFormNoContact,
                  recentKey: 'contact',
                  isClearable: true,
                  onChanged: (chosen) => setState(() => _contactId = chosen),
                  onCreate: _createContact,
                ),
              ),
              if (orderItems.isNotEmpty)
                FieldRow(
                  label: texts.expenseFormOrder,
                  child: PickerField(
                    title: texts.expenseFormOrder,
                    items: orderItems,
                    value: _orderId,
                    placeholder: texts.ordersNoOrder,
                    recentKey: 'order',
                    isClearable: true,
                    onChanged: (chosen) => setState(() => _orderId = chosen),
                  ),
                ),
            ],
          ),
          const SizedBox(height: PaperSize.blockGap),
          PaperBlock(
            children: [
              SwitchRow(
                label: texts.expenseFormPaidNow,
                hint: _isPaidNow ? texts.expenseFormPaidNowOn : texts.expenseFormPaidNowOff,
                isOn: _isPaidNow,
                onChanged: (isOn) => setState(() => _isPaidNow = isOn),
              ),
            ],
          ),
          const SizedBox(height: PaperSize.blockGap),
          AttachmentsBlock(
            child: expense != null
                ? AttachmentList(parent: AttachmentParent.expense(expense.id))
                : PendingFileList(files: _pendingFiles, onChanged: (files) => setState(() => _pendingFiles = files)),
          ),
          const SizedBox(height: PaperSize.blockGap),
          PaperBlock(
            key: ValueKey('notes-$_formRound'),
            children: [
              CollapseRow(
                label: texts.expenseFormNotes,
                hasValue: _notes.text.isNotEmpty,
                child: PlainField(controller: _notes, maxLines: 6, maxLength: 2000),
              ),
              CollapseRow(
                label: texts.expenseFormSourceText,
                hasValue: _sourceText.text.isNotEmpty,
                child: PlainField(controller: _sourceText, maxLines: 8, maxLength: 4000, placeholder: texts.expenseFormSourceTextHelp),
              ),
            ],
          ),
          const SizedBox(height: PaperSize.blockGap),
          ReviewSwitch(
            hint: _needsReview ? texts.expenseFormNeedsReviewOn : texts.expenseFormNeedsReviewOff,
            isOn: _needsReview,
            onChanged: (isOn) => setState(() => _needsReview = isOn),
          ),
          if (expense != null)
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
          if (expense == null)
            SecondaryButton(
              label: texts.expenseFormSaveAndAdd,
              isLoading: _isSaving && _shouldAddAnother,
              onPressed: () => _save(shouldAddAnother: true),
            ),
          PrimaryButton(label: texts.commonSave, isLoading: _isSaving && !_shouldAddAnother, onPressed: () => _save(shouldAddAnother: false)),
        ],
      ),
    );
  }
}
