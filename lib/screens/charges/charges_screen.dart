import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/account.dart';
import '../../data/changes.dart';
import '../../data/expenses.dart';
import '../../data/money.dart';
import '../../data/orders.dart';
import '../../data/work.dart';
import '../../l10n/l10n.dart';
import '../../logic/equipment.dart';
import '../../logic/errors.dart';
import '../../logic/expenses.dart';
import '../../logic/orders.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';
import 'charge_list.dart';

/// Charges of a week or a month with filters and the total.
class ChargesScreen extends ConsumerStatefulWidget {
  const ChargesScreen({super.key});

  @override
  ConsumerState<ChargesScreen> createState() => _ChargesScreenState();
}

class _ChargesScreenState extends ConsumerState<ChargesScreen> {
  List<Equipment> _machines = const [];
  List<Contact> _contacts = const [];
  List<Order> _orders = const [];
  List<Charge> _charges = const [];
  bool _hasLoaded = false;
  bool _hasFailed = false;
  int _loadRound = 0;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    await Future.wait([_loadLists(), _loadCharges()]);
  }

  Future<void> _loadLists() async {
    try {
      final (machines, contacts, orders) = await (
        ref.read(workDataProvider).machines(),
        ref.read(expensesDataProvider).contacts(),
        ref.read(ordersDataProvider).orders(),
      ).wait;
      if (mounted) {
        setState(() {
          _machines = machines;
          _contacts = contacts;
          _orders = orders;
        });
      }
    } on Object {
      // The list still works without the names; the next refresh loads them again.
    }
  }

  Future<void> _loadCharges() async {
    final round = ++_loadRound;
    try {
      final charges = await ref.read(ordersDataProvider).charges(ref.read(chargeFiltersProvider), today: companyToday(ref));
      // A newer request for other filters has started meanwhile: its answer wins.
      if (!mounted || round != _loadRound) {
        return;
      }
      setState(() {
        _charges = charges;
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

  void _setFilters(ChargeFilters filters) => ref.read(chargeFiltersProvider.notifier).set(filters);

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
    final filters = ref.watch(chargeFiltersProvider);
    ref.listen(chargeFiltersProvider, (_, _) => _loadCharges());
    ref.listen(dataChangesProvider, (_, _) => _loadAll());
    final period = filters.period(companyToday(ref));
    final clientIds = {for (final order in _orders) order.contactId};
    final clientItems = [
      for (final contact in _contacts)
        if (clientIds.contains(contact.id)) PickerItem(value: contact.id, label: contact.name),
    ];
    final reviewCount = _charges.where((charge) => charge.needsReview).length;
    final noteStyle = context.text.note.copyWith(color: colors.muted);
    return PaperPage(
      onRefresh: _loadAll,
      bottomSpace: 24,
      children: [
        PaperTopBar(
          title: texts.chargesIndexTitle,
          onBack: () => context.go('/more'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              LinkText(label: texts.chargesIndexOrders, onTap: () => context.go('/more/orders')),
              const SizedBox(width: 4),
              SmallButton(label: texts.commonAdd, icon: LucideIcons.plus, onPressed: () => context.push('/more/charges/new')),
            ],
          ),
        ),
        SecondaryButton(label: texts.chargesIndexChargeWeek, icon: LucideIcons.receiptText, onPressed: () => context.go('/more/charges-week')),
        const SizedBox(height: PaperSize.blockGap),
        if (filters.isReviewOnly)
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: Text(texts.chargesIndexReviewAllDates, style: noteStyle)),
            ),
          )
        else
          PeriodNav(period: period, onChanged: (next) => _setFilters(filters.withPeriod(next))),
        FilterRow(
          children: [
            FilterChipButton(
              label: texts.commonNeedsReview,
              icon: LucideIcons.pencil,
              isSelected: filters.isReviewOnly,
              onTap: () => _setFilters(filters.withReviewOnly(!filters.isReviewOnly)),
            ),
            _pickerChip(
              title: texts.chargesIndexAnyMachine,
              items: [
                PickerItem(value: chargesWithoutMachine, label: texts.chargesIndexNoMachine),
                for (final machine in _machines) PickerItem(value: machine.id, label: machine.name),
              ],
              value: filters.equipmentId,
              onChanged: (value) => _setFilters(filters.withEquipment(value)),
            ),
            if (clientItems.isNotEmpty)
              _pickerChip(
                title: texts.chargesIndexAnyClient,
                items: clientItems,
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
                        Text(texts.chargesIndexClearFilters, style: context.text.label.copyWith(color: colors.muted)),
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
                  Expanded(child: Text(texts.chargesIndexTotal, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.label.copyWith(color: colors.muted))),
                  const SizedBox(width: 8),
                  Text(money.format(sumCharges(_charges)), style: context.text.periodTotal),
                ],
              ),
            ),
            if (reviewCount > 0)
              Padding(padding: const EdgeInsets.fromLTRB(4, 0, 4, 8), child: Text(texts.chargesIndexReviewNote('$reviewCount'), style: noteStyle)),
          ],
          if (_charges.isNotEmpty)
            ChargeList(charges: _charges, machines: _machines, orders: _orders, onOpen: (charge) => context.push('/more/charges/entry/${charge.id}'))
          else
            EmptyLine(text: filters.hasFilters ? texts.chargesIndexNothingFound : texts.chargesIndexEmpty),
        ],
      ],
    );
  }
}
