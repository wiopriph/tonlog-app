import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/changes.dart';
import '../../data/work.dart';
import '../../l10n/l10n.dart';
import '../../logic/equipment.dart';
import '../../logic/period.dart';
import '../../logic/formats.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';
import '../work/work_entry_list.dart';
import 'equipment_costs.dart';

/// The card of a machine for reading: its fields and recent work. The fields are changed on the form screen.
class EquipmentCardScreen extends ConsumerStatefulWidget {
  const EquipmentCardScreen({super.key, required this.machineId, this.initialMode = PeriodMode.week, this.initialAnchor});

  final String machineId;

  /// The period the home screen was showing when the machine was opened from it.
  final PeriodMode initialMode;
  final String? initialAnchor;

  @override
  ConsumerState<EquipmentCardScreen> createState() => _EquipmentCardScreenState();
}

class _EquipmentCardScreenState extends ConsumerState<EquipmentCardScreen> {
  Equipment? _machine;
  List<WorkEntry> _recentEntries = const [];
  bool _hasLoaded = false;
  bool _hasFailed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = ref.read(workDataProvider);
    try {
      final (machine, entries) = await (data.machine(widget.machineId), data.recentEntries(widget.machineId)).wait;
      if (mounted) {
        setState(() {
          _machine = machine;
          _recentEntries = entries;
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

  Future<void> _edit() async {
    final saved = await context.push<Equipment>('/more/equipment/${widget.machineId}/edit', extra: _machine);
    if (saved != null && mounted) {
      setState(() => _machine = saved);
    }
  }

  Future<void> _openWork(String location) async {
    await context.push(location);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final colors = context.colors;
    final machine = _machine;
    ref.listen(dataChangesProvider, (_, _) => _load());
    void back() => context.canPop() ? context.pop() : context.go('/more/equipment');
    if (machine == null) {
      return PaperPage(
        children: [
          PaperTopBar(title: texts.equipmentIdTitle, onBack: back),
          if (_hasFailed) LoadFailed(onRetry: _load) else if (_hasLoaded) EmptyLine(text: texts.errorsEquipmentNotFound) else const SkeletonRows(),
        ],
      );
    }
    final archivedAt = machine.archivedAt;
    return PaperPage(
      onRefresh: _load,
      bottomSpace: 24,
      children: [
        PaperTopBar(
          title: machine.name,
          onBack: back,
          trailing: LinkText(label: texts.commonEdit, onTap: _edit),
        ),
        if (archivedAt != null) ...[
          PaperBlock(
            background: colors.paper,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    texts.equipmentIdArchivedTitle(DateFormat.yMMMd(intlLocale(context.localeCode)).format(DateTime.parse(archivedAt).toLocal())),
                    style: context.text.listTitleStrong,
                  ),
                  Text(texts.equipmentIdArchivedText, style: context.text.note.copyWith(color: colors.muted)),
                ],
              ),
            ],
          ),
          const SizedBox(height: PaperSize.blockGap),
        ],
        CardFields(
          rows: [
            (
              label: texts.equipmentIdType,
              value: [
                equipmentTypesText(texts, machine.type) ?? '',
                if (machine.isExternal) texts.equipmentIdExternal,
              ].where((part) => part.isNotEmpty).join(' · '),
              isQuiet: false,
            ),
            (label: texts.equipmentIdAliases, value: machine.aliases.join(', '), isQuiet: false),
            (label: texts.equipmentIdBrand, value: machine.brand, isQuiet: false),
            (label: texts.equipmentIdModel, value: machine.model, isQuiet: false),
            (label: texts.equipmentIdPlateNumber, value: machine.plateNumber, isQuiet: false),
            (label: texts.equipmentIdNotes, value: machine.notes, isQuiet: true),
          ],
          onFill: _edit,
        ),
        EquipmentCosts(machine: machine, initialMode: widget.initialMode, initialAnchor: widget.initialAnchor),
        SectionHead(title: texts.equipmentIdRecentWork, onAdd: machine.isArchived ? null : () => _openWork('/work/new?equipment=${machine.id}')),
        if (_recentEntries.isNotEmpty)
          WorkEntryList(entries: _recentEntries, isDateShown: true, onOpen: (entry) => _openWork('/work/entry/${entry.id}'))
        else
          EmptyLine(text: texts.equipmentIdNoWork),
      ],
    );
  }
}
