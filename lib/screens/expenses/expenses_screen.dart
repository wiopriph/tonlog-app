import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/account.dart';
import '../../data/attachments.dart';
import '../../data/changes.dart';
import '../../data/expenses.dart';
import '../../data/money.dart';
import '../../data/work.dart';
import '../../l10n/l10n.dart';
import '../../logic/equipment.dart';
import '../../logic/errors.dart';
import '../../logic/expense_format.dart';
import '../../logic/expenses.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';
import 'expense_list.dart';

/// The Expenses section: a week or a month, filters, the total and the list.
class ExpensesScreen extends ConsumerStatefulWidget {
  const ExpensesScreen({super.key});

  @override
  ConsumerState<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends ConsumerState<ExpensesScreen> {
  List<Equipment> _machines = const [];
  List<Repair> _repairs = const [];
  List<Contact> _contacts = const [];
  List<Expense> _expenses = const [];
  Map<String, int> _paidAmounts = const {};
  Map<String, int> _attachmentCounts = const {};
  bool _hasLoaded = false;
  bool _hasFailed = false;
  int _loadRound = 0;

  ExpenseFilters get _filters => ref.read(expenseFiltersProvider);

  @override
  void initState() {
    super.initState();
    _loadAll();
    _recoverLostPhoto();
  }

  Future<void> _loadAll() async {
    await Future.wait([_loadLists(), _loadExpenses()]);
  }

  Future<void> _loadLists() async {
    try {
      final (machines, repairs, contacts) = await (
        ref.read(workDataProvider).machines(),
        ref.read(expensesDataProvider).repairs(),
        ref.read(expensesDataProvider).contacts(),
      ).wait;
      if (mounted) {
        setState(() {
          _machines = machines;
          _repairs = repairs;
          _contacts = contacts;
        });
      }
    } on Object {
      // The list still works without the names; the next refresh loads them again.
    }
  }

  Future<void> _loadExpenses() async {
    final round = ++_loadRound;
    final filters = _filters;
    final data = ref.read(expensesDataProvider);
    try {
      var expenses = await data.expenses(filters, today: companyToday(ref));
      final paidAmounts = await data.paidAmounts(expenses);
      if (filters.isUnpaidOnly) {
        expenses = stillUnpaid(expenses, paidAmounts);
      }
      final attachmentCounts = await data.attachmentCounts(expenses);
      // A newer request for other filters has started meanwhile: its answer wins.
      if (!mounted || round != _loadRound) {
        return;
      }
      setState(() {
        _expenses = expenses;
        _paidAmounts = paidAmounts;
        _attachmentCounts = attachmentCounts;
        _hasLoaded = true;
        _hasFailed = false;
      });
    } on Object catch (error) {
      if (!mounted || round != _loadRound) {
        return;
      }
      if (_hasLoaded) {
        showPaperMessage(context, errorText(context.texts, error), isError: true);
      } else {
        setState(() => _hasFailed = true);
      }
    }
  }

  void _setFilters(ExpenseFilters filters) => ref.read(expenseFiltersProvider.notifier).set(filters);

  Future<void> _photographReceipt() async {
    final photo = await takePhoto(context, ref);
    if (photo != null && mounted) {
      ref.read(pendingReceiptProvider.notifier).set(photo);
      await context.push('/expenses/new');
    }
  }

  // Android may close the app while the camera is open; the photo taken then is picked up on the next start.
  Future<void> _recoverLostPhoto() async {
    try {
      final photo = await ref.read(filePickingProvider).lostPhoto();
      if (photo != null && mounted) {
        ref.read(pendingReceiptProvider.notifier).set(photo);
        await context.push('/expenses/new');
      }
    } on Object {
      // Nothing was lost, or the system does not keep lost photos.
    }
  }

  Widget _pickerChip({required String title, required List<PickerItem> items, required String? value, required ValueChanged<String?> onChanged}) {
    String? selectedLabel;
    for (final item in items) {
      if (item.value == value) {
        selectedLabel = item.label;
      }
    }
    return FilterChipButton(
      label: selectedLabel ?? title,
      isSelected: selectedLabel != null,
      hasArrow: true,
      onTap: () async {
        final result = await showPicker(context, title: title, items: items, value: value, placeholder: context.texts.commonAll, isClearable: true);
        if (result != null) {
          onChanged(result.value);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final colors = context.colors;
    final money = moneyOf(context, ref);
    ref.watch(accountProvider);
    final filters = ref.watch(expenseFiltersProvider);
    ref.listen(expenseFiltersProvider, (_, _) => _loadExpenses());
    ref.listen(dataChangesProvider, (_, _) => _loadAll());

    final period = filters.period(companyToday(ref));
    final total = sumExpenses(_expenses);
    final liters = sumLiters(_expenses);
    final reviewCount = _expenses.where((expense) => expense.needsReview).length;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AddButton(label: texts.expensesIndexPhotographReceipt, icon: LucideIcons.camera, isSecondary: true, onPressed: _photographReceipt),
          const SizedBox(height: 12),
          AddButton(label: texts.commonAdd, onPressed: () => context.push('/expenses/new')),
        ],
      ),
      body: PaperPage(
        onRefresh: _loadAll,
        bottomSpace: 160,
        children: [
          PaperTopBar(
            title: texts.expensesIndexTitle,
            trailing: LinkText(label: texts.expensesIndexRepairs, onTap: () => context.go('/expenses/repairs')),
          ),
          if (filters.isReviewOnly)
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 40),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(texts.expensesIndexReviewAllDates, style: context.text.note.copyWith(color: colors.muted)),
                ),
              ),
            )
          else
            PeriodNav(period: period, onChanged: (next) => _setFilters(filters.withPeriod(next))),
          FilterRow(
            children: [
              FilterChipButton(
                label: texts.expensesIndexUnpaidOnly,
                isSelected: filters.isUnpaidOnly,
                onTap: () => _setFilters(filters.withUnpaidOnly(!filters.isUnpaidOnly)),
              ),
              FilterChipButton(
                label: texts.commonNeedsReview,
                icon: LucideIcons.pencil,
                isSelected: filters.isReviewOnly,
                onTap: () => _setFilters(filters.withReviewOnly(!filters.isReviewOnly)),
              ),
              _pickerChip(
                title: texts.expensesIndexAnyMachine,
                items: [
                  PickerItem(value: sharedExpenses, label: texts.expensesIndexSharedOnly),
                  for (final machine in _machines) PickerItem(value: machine.id, label: machine.name),
                ],
                value: filters.equipmentId,
                onChanged: (value) => _setFilters(filters.withEquipment(value)),
              ),
              _pickerChip(
                title: texts.expensesIndexAnyCategory,
                items: [for (final category in expenseCategories) PickerItem(value: category, label: expenseCategoriesText(texts, category) ?? category)],
                value: filters.category,
                onChanged: (value) => _setFilters(filters.withCategory(value)),
              ),
              if (_repairs.isNotEmpty)
                _pickerChip(
                  title: texts.expensesIndexAnyRepair,
                  items: [for (final repair in _repairs) PickerItem(value: repair.id, label: repair.title)],
                  value: filters.repairId,
                  onChanged: (value) => _setFilters(filters.withRepair(value)),
                ),
              if (_contacts.isNotEmpty)
                _pickerChip(
                  title: texts.expensesIndexAnyContact,
                  items: [for (final contact in _contacts) PickerItem(value: contact.id, label: contact.name)],
                  value: filters.contactId,
                  onChanged: (value) => _setFilters(filters.withContact(value)),
                ),
              if (filters.hasFilters)
                Tap(
                  onTap: () => _setFilters(filters.cleared()),
                  child: Center(
                    widthFactor: 1,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(LucideIcons.x, size: 16, color: colors.muted),
                          const SizedBox(width: 4),
                          Text(texts.expensesIndexClearFilters, style: context.text.label.copyWith(color: colors.muted)),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (_hasFailed)
            LoadFailed(onRetry: _loadAll)
          else if (!_hasLoaded)
            const SkeletonRows()
          else ...[
            if (!filters.isReviewOnly) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(
                      child: Text(
                        liters > 0 ? texts.expensesIndexSummaryFuel(formatLiters(texts, liters)) : texts.expensesIndexSummary,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.label.copyWith(color: colors.muted),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(money.format(total), style: context.text.periodTotal),
                  ],
                ),
              ),
              if (reviewCount > 0)
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                  child: Text(texts.expensesIndexReviewNote('$reviewCount'), style: context.text.note.copyWith(color: colors.muted)),
                ),
            ],
            if (_expenses.isNotEmpty)
              ExpenseList(
                expenses: _expenses,
                machines: _machines,
                paidAmounts: _paidAmounts,
                attachmentCounts: _attachmentCounts,
                onOpen: (expense) => context.push('/expenses/entry/${expense.id}'),
              )
            else
              EmptyLine(text: filters.hasFilters ? texts.expensesIndexNothingFound : texts.expensesIndexEmpty),
          ],
        ],
      ),
    );
  }
}
