import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/attachments.dart';
import '../../data/expenses.dart';
import '../../data/money.dart';
import '../../data/work.dart';
import '../../l10n/l10n.dart';
import '../../logic/attachments.dart';
import '../../logic/equipment.dart';
import '../../logic/errors.dart';
import '../../logic/expenses.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';

/// What the repair form closed with: the saved repair, or a mark that the repair was deleted.
class RepairFormResult {
  const RepairFormResult.saved(Repair this.repair) : isDeleted = false;
  const RepairFormResult.deleted()
    : repair = null,
      isDeleted = true;

  final Repair? repair;
  final bool isDeleted;
}

/// The form of a repair: a new one, or an existing one with the delete row at the end.
class RepairFormScreen extends ConsumerStatefulWidget {
  const RepairFormScreen({super.key, this.repair, this.initialEquipmentId});

  final Repair? repair;
  final String? initialEquipmentId;

  @override
  ConsumerState<RepairFormScreen> createState() => _RepairFormScreenState();
}

class _RepairFormScreenState extends ConsumerState<RepairFormScreen> {
  late final _title = TextEditingController(text: widget.repair?.title ?? '');
  late final _description = TextEditingController(text: widget.repair?.description ?? '');
  late String? _equipmentId = widget.repair?.equipmentId ?? widget.initialEquipmentId;
  late String _startedOn = widget.repair?.startedOn ?? companyToday(ref);
  late String _completedOn = widget.repair?.completedOn ?? '';
  List<Equipment> _machines = const [];
  Map<RepairField, RepairProblem> _problems = const {};
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadMachines();
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _loadMachines() async {
    try {
      final machines = await ref.read(workDataProvider).machines();
      if (mounted) {
        setState(() => _machines = machines);
      }
    } on Object catch (error) {
      if (mounted) {
        showPaperMessage(context, errorText(context.texts, error), isError: true);
      }
    }
  }

  String? _problemText(AppLocalizations texts, RepairField field) {
    return switch (_problems[field]) {
      RepairProblem.required => texts.validationRequired,
      RepairProblem.date => texts.validationDate,
      RepairProblem.dateInFuture => texts.validationDateInFuture,
      RepairProblem.invalidRepairDates => texts.errorsInvalidRepairDates,
      null => null,
    };
  }

  Future<void> _save() async {
    final texts = context.texts;
    FocusScope.of(context).unfocus();
    final problems = repairProblems(
      equipmentId: _equipmentId,
      title: _title.text,
      startedOn: _startedOn,
      completedOn: _completedOn,
      today: companyToday(ref),
    );
    setState(() => _problems = problems);
    final equipmentId = _equipmentId;
    if (problems.isNotEmpty || equipmentId == null || _isSaving) {
      return;
    }
    setState(() => _isSaving = true);
    try {
      final saved = await ref.read(expensesDataProvider).saveRepair({
        'equipment_id': equipmentId,
        'title': _title.text,
        'started_on': _startedOn,
        'completed_on': _completedOn.isEmpty ? null : _completedOn,
        'description': _description.text,
      }, id: widget.repair?.id);
      if (!mounted) {
        return;
      }
      showPaperMessage(context, texts.commonSaved);
      // A new repair closes with the repair itself, so the list can open its card.
      Navigator.of(context).pop<Object>(widget.repair == null ? saved : RepairFormResult.saved(saved));
    } on Object catch (error) {
      if (mounted) {
        setState(() => _isSaving = false);
        showPaperMessage(context, errorText(texts, error), isError: true);
      }
    }
  }

  Future<void> _confirmDelete() async {
    final repair = widget.repair;
    if (repair == null) {
      return;
    }
    final texts = context.texts;
    final isConfirmed = await showPaperSheet<bool>(
      context,
      title: texts.repairsIdDeleteTitle,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(12, 0, 12, 12 + MediaQuery.viewPaddingOf(sheetContext).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
              child: Text(texts.repairsIdDeleteText, style: sheetContext.text.label.copyWith(color: sheetContext.colors.muted)),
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
      final attachments = await files.list(AttachmentParent.repair(repair.id));
      await ref.read(expensesDataProvider).deleteRepair(repair.id);
      await files.removeStored(attachments);
      if (!mounted) {
        return;
      }
      showPaperMessage(context, texts.repairsIdDeletedToast);
      Navigator.of(context).pop<Object>(const RepairFormResult.deleted());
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
    final repair = widget.repair;
    final today = companyToday(ref);
    final machineItems = [
      for (final machine in _machines)
        if (!machine.isArchived || machine.id == repair?.equipmentId)
          PickerItem(value: machine.id, label: machine.name, description: machine.aliases.join(', '), searchText: equipmentSearchText(machine)),
    ];
    return Scaffold(
      body: PaperPage(
        bottomSpace: 24,
        children: [
          PaperTopBar(title: repair == null ? texts.repairsNewTitle : texts.repairsIdEditTitle, onBack: () => Navigator.of(context).pop()),
          PaperBlock(
            children: [
              FieldRow(
                label: texts.repairFormMachine,
                error: _problemText(texts, RepairField.equipmentId),
                child: PickerField(
                  title: texts.repairFormMachine,
                  items: machineItems,
                  value: _equipmentId,
                  placeholder: texts.repairFormChooseMachine,
                  recentKey: 'machine',
                  onChanged: (chosen) => setState(() => _equipmentId = chosen ?? _equipmentId),
                ),
              ),
              FieldRow(
                label: texts.repairFormTitle,
                isStacked: true,
                error: _problemText(texts, RepairField.title),
                child: PlainField(controller: _title, maxLength: 120, placeholder: texts.repairFormTitleHelp),
              ),
              FieldRow(
                label: texts.repairFormStartedOn,
                error: _problemText(texts, RepairField.startedOn),
                child: DateField(date: _startedOn, today: today, max: today, onChanged: (date) => setState(() => _startedOn = date)),
              ),
              FieldRow(
                label: texts.repairFormCompletedOn,
                error: _problemText(texts, RepairField.completedOn),
                child: DateField(
                  date: _completedOn,
                  today: today,
                  min: _startedOn,
                  max: today,
                  placeholder: texts.repairFormCompletedOnHelp,
                  isClearable: true,
                  onChanged: (date) => setState(() => _completedOn = date),
                ),
              ),
              FieldRow(
                label: texts.repairFormDescription,
                isStacked: true,
                child: PlainField(controller: _description, maxLines: 6, maxLength: 2000, placeholder: texts.repairFormDescriptionHelp),
              ),
            ],
          ),
          if (repair != null) ...[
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(texts.repairsIdDeleteHelp, textAlign: TextAlign.center, style: context.text.note.copyWith(color: colors.muted)),
            ),
          ],
        ],
      ),
      bottomNavigationBar: KeyboardActionBar(children: [PrimaryButton(label: texts.commonSave, onPressed: _save, isLoading: _isSaving)]),
    );
  }
}
