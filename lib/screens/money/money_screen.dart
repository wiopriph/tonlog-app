import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/account.dart';
import '../../data/changes.dart';
import '../../data/expenses.dart';
import '../../data/money.dart';
import '../../data/payments.dart';
import '../../l10n/l10n.dart';
import '../../logic/errors.dart';
import '../../logic/expenses.dart';
import '../../logic/formats.dart';
import '../../logic/payment_format.dart';
import '../../logic/payments.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';
import 'payment_list.dart';

/// The Money section: what the company has today, four numbers of the period and the payments.
class MoneyScreen extends ConsumerStatefulWidget {
  const MoneyScreen({super.key});

  @override
  ConsumerState<MoneyScreen> createState() => _MoneyScreenState();
}

class _MoneyScreenState extends ConsumerState<MoneyScreen> {
  List<Contact> _contacts = const [];
  List<EmployeeOption> _employees = const [];
  List<Payment> _payments = const [];
  Map<String, String> _expenseDescriptions = const {};
  MoneySummary? _summary;
  bool _hasLoaded = false;
  bool _hasFailed = false;
  int _loadRound = 0;

  String? get _startDate => ref.read(accountProvider).value?.company?.trackingStartOn;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    await Future.wait([_loadParties(), _loadMoney()]);
  }

  Future<void> _loadParties() async {
    try {
      final (contacts, employees) = await (ref.read(expensesDataProvider).contacts(), ref.read(paymentsDataProvider).employees()).wait;
      if (mounted) {
        setState(() {
          _contacts = contacts;
          _employees = employees;
        });
      }
    } on Object {
      // The list still works without the names; the next refresh loads them again.
    }
  }

  Future<void> _loadMoney() async {
    final round = ++_loadRound;
    final filters = ref.read(moneyFiltersProvider);
    final data = ref.read(paymentsDataProvider);
    final today = companyToday(ref);
    try {
      final (summary, payments) = await (data.summary(filters.period(today)), data.payments(filters, today: today, startDate: _startDate)).wait;
      final expenseDescriptions = await data.expenseDescriptions(payments);
      // A newer request for other filters has started meanwhile: its answer wins.
      if (!mounted || round != _loadRound) {
        return;
      }
      setState(() {
        _summary = summary;
        _payments = payments;
        _expenseDescriptions = expenseDescriptions;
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

  void _setFilters(MoneyFilters filters) => ref.read(moneyFiltersProvider.notifier).set(filters);

  Widget _pickerChip({required String title, required List<PickerItem> items, required String? value, required ValueChanged<String?> onChanged, String? recentKey}) {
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
        final result = await showPicker(context, title: title, items: items, value: value, placeholder: context.texts.commonAll, recentKey: recentKey, isClearable: true);
        if (result != null) {
          onChanged(result.value);
        }
      },
    );
  }

  Widget _balance(MoneySummary summary, Money money, {required bool isOwner}) {
    final texts = context.texts;
    final colors = context.colors;
    final balanceToday = moneyBalance(summary, summary.totalMinor);
    final startDate = _startDate;
    final noteStyle = context.text.note.copyWith(color: colors.muted);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(texts.moneyIndexToday, style: noteStyle),
          if (balanceToday != null)
            Text(money.format(balanceToday), style: context.text.mainNumber.copyWith(color: balanceToday < 0 ? colors.danger : colors.ink))
          else ...[
            Text(texts.moneyIndexNotSet, style: context.text.sectionTitle),
            Text(isOwner ? texts.moneyIndexNotSetOwner : texts.moneyIndexNotSetManager, style: noteStyle),
          ],
          if (startDate != null)
            Text(texts.moneyIndexSince(formatWorkDate(context.localeCode, startDate, hasDay: true, month: MonthStyle.short, hasYear: true)), style: noteStyle),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final colors = context.colors;
    final money = moneyOf(context, ref);
    final account = ref.watch(accountProvider).value;
    final filters = ref.watch(moneyFiltersProvider);
    ref.listen(moneyFiltersProvider, (_, _) => _loadMoney());
    ref.listen(dataChangesProvider, (_, _) => _loadAll());

    final summary = _summary;
    final period = filters.period(companyToday(ref));
    final partyNames = {
      for (final contact in _contacts) contact.id: contact.name,
      for (final employee in _employees) employee.id: employee.name,
    };
    var listedIn = 0;
    var listedOut = 0;
    for (final payment in _payments) {
      if (!payment.needsReview) {
        if (payment.isOut) {
          listedOut += payment.amountMinor;
        } else {
          listedIn += payment.amountMinor;
        }
      }
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: AddButton(label: texts.commonAdd, onPressed: () => context.push('/money/new')),
      body: PaperPage(
        onRefresh: _loadAll,
        children: [
          PaperTopBar(
            title: texts.moneyIndexTitle,
            trailing: LinkText(label: texts.moneyIndexDebts, onTap: () => context.go('/money/debts')),
          ),
          if (summary != null) _balance(summary, money, isOwner: account?.isOwner ?? false),
          if (filters.isReviewOnly)
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 40),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(texts.moneyIndexReviewAllDates, style: context.text.note.copyWith(color: colors.muted)),
                ),
              ),
            )
          else
            PeriodNav(period: period, onChanged: (next) => _setFilters(filters.withPeriod(next))),
          if (summary != null && !filters.isReviewOnly) ...[
            const SizedBox(height: 4),
            NumberGrid(
              cells: [
                (
                  label: texts.moneyIndexAtStart,
                  value: switch (moneyBalance(summary, summary.beforeMinor)) {
                    final int atStart => money.format(atStart),
                    null => texts.moneyIndexNotSet,
                  },
                ),
                (label: texts.moneyIndexReceived, value: '+${money.format(summary.inMinor)}'),
                (label: texts.moneyIndexPaid, value: '-${money.format(summary.outMinor)}'),
                (label: texts.moneyIndexChange, value: signedAmount(money.format, summary.changeMinor)),
              ],
            ),
          ],
          FilterRow(
            children: [
              FilterChipButton(
                label: texts.commonNeedsReview,
                icon: LucideIcons.pencil,
                isSelected: filters.isReviewOnly,
                onTap: () => _setFilters(filters.withReviewOnly(!filters.isReviewOnly)),
              ),
              _pickerChip(
                title: texts.moneyIndexAnyDirection,
                items: [PickerItem(value: paymentIn, label: texts.paymentsIn), PickerItem(value: paymentOut, label: texts.paymentsOut)],
                value: filters.direction,
                onChanged: (value) => _setFilters(filters.withDirection(value)),
              ),
              if (_contacts.isNotEmpty)
                _pickerChip(
                  title: texts.moneyIndexAnyContact,
                  items: [for (final contact in _contacts) PickerItem(value: contact.id, label: contact.name)],
                  value: filters.contactId,
                  recentKey: 'contact',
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
                          Text(texts.moneyIndexClearFilters, style: context.text.label.copyWith(color: colors.muted)),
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
            if (filters.hasFilters && !filters.isReviewOnly && _payments.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                child: Text(texts.moneyIndexListed(money.format(listedOut), money.format(listedIn)), style: context.text.note.copyWith(color: colors.muted)),
              ),
            if (_payments.isNotEmpty)
              PaymentList(
                payments: _payments,
                partyNames: partyNames,
                expenseDescriptions: _expenseDescriptions,
                onOpen: (payment) => context.push(paymentLocation(payment)),
              )
            else
              EmptyLine(text: filters.hasFilters ? texts.moneyIndexNothingFound : texts.moneyIndexEmpty),
          ],
        ],
      ),
    );
  }
}
