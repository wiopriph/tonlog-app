import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/work.dart';
import '../../l10n/l10n.dart';
import '../../logic/equipment.dart';
import '../../logic/errors.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';

const _maxAliases = 20;
const _maxAliasLength = 60;

/// The form of a machine: a new one, or an existing one with the archive row at the end.
/// Closes with the saved machine.
class EquipmentFormScreen extends ConsumerStatefulWidget {
  const EquipmentFormScreen({super.key, this.machine});

  final Equipment? machine;

  @override
  ConsumerState<EquipmentFormScreen> createState() => _EquipmentFormScreenState();
}

class _EquipmentFormScreenState extends ConsumerState<EquipmentFormScreen> {
  late final _name = TextEditingController(text: widget.machine?.name ?? '');
  late final _brand = TextEditingController(text: widget.machine?.brand ?? '');
  late final _model = TextEditingController(text: widget.machine?.model ?? '');
  late final _plateNumber = TextEditingController(text: widget.machine?.plateNumber ?? '');
  late final _notes = TextEditingController(text: widget.machine?.notes ?? '');
  final _alias = TextEditingController();
  final _aliasFocus = FocusNode();
  late String _type = widget.machine?.type ?? equipmentTypes.first;
  late bool _isExternal = widget.machine?.isExternal ?? false;
  late final List<String> _aliases = [...?widget.machine?.aliases];
  String? _nameError;
  String? _aliasesError;
  bool _isSaving = false;
  bool _isArchiving = false;

  @override
  void initState() {
    super.initState();
    // Like the web field: what is typed becomes a name when the field loses focus.
    _aliasFocus.addListener(() {
      if (!_aliasFocus.hasFocus) {
        _addAlias();
      }
    });
  }

  @override
  void dispose() {
    for (final controller in [_name, _brand, _model, _plateNumber, _notes, _alias]) {
      controller.dispose();
    }
    _aliasFocus.dispose();
    super.dispose();
  }

  void _addAlias() {
    final typed = _alias.text.trim();
    if (typed.isEmpty) {
      return;
    }
    setState(() {
      if (!_aliases.contains(typed)) {
        _aliases.add(typed);
      }
      _alias.clear();
    });
  }

  bool _validate() {
    final texts = context.texts;
    final name = _name.text.trim();
    setState(() {
      _nameError = name.isEmpty ? texts.validationRequired : (name.length > 80 ? texts.validationTooLong : null);
      final hasLongAlias = _aliases.any((alias) => alias.length > _maxAliasLength);
      _aliasesError = _aliases.length > _maxAliases || hasLongAlias ? texts.validationTooLong : null;
    });
    return _nameError == null && _aliasesError == null;
  }

  Future<void> _save() async {
    _addAlias();
    if (!_validate() || _isSaving) {
      return;
    }
    final texts = context.texts;
    setState(() => _isSaving = true);
    try {
      final saved = await ref.read(workDataProvider).saveMachine({
        'name': _name.text,
        'type': _type,
        'is_external': _isExternal,
        'aliases': _aliases,
        'brand': _brand.text,
        'model': _model.text,
        'plate_number': _plateNumber.text,
        'notes': _notes.text,
      }, id: widget.machine?.id);
      if (!mounted) {
        return;
      }
      showPaperMessage(context, texts.commonSaved);
      Navigator.of(context).pop(saved);
    } on Object catch (error) {
      if (mounted) {
        setState(() => _isSaving = false);
        showPaperMessage(context, errorText(texts, error), isError: true);
      }
    }
  }

  Future<void> _setArchived(bool shouldArchive) async {
    final machine = widget.machine;
    if (machine == null || _isArchiving) {
      return;
    }
    final texts = context.texts;
    setState(() => _isArchiving = true);
    try {
      final saved = await ref.read(workDataProvider).setMachineArchived(machine.id, shouldArchive: shouldArchive);
      if (!mounted) {
        return;
      }
      showPaperMessage(context, shouldArchive ? texts.equipmentIdArchivedToast : texts.equipmentIdRestoredToast);
      Navigator.of(context).pop(saved);
    } on Object catch (error) {
      if (mounted) {
        setState(() => _isArchiving = false);
        showPaperMessage(context, errorText(texts, error), isError: true);
      }
    }
  }

  Widget _aliasesField() {
    final colors = context.colors;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final alias in _aliases)
          Container(
            padding: const EdgeInsets.only(left: 10),
            decoration: BoxDecoration(color: colors.fill, borderRadius: BorderRadius.circular(PaperSize.fieldRadius)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(alias, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.label),
                ),
                Tap(
                  onTap: () => setState(() => _aliases.remove(alias)),
                  label: '${context.texts.commonDelete}: $alias',
                  minSize: 32,
                  radius: 16,
                  child: Icon(LucideIcons.x, size: 14, color: colors.muted),
                ),
              ],
            ),
          ),
        SizedBox(
          width: 140,
          child: TextField(
            controller: _alias,
            focusNode: _aliasFocus,
            textInputAction: TextInputAction.done,
            textCapitalization: TextCapitalization.none,
            inputFormatters: [LengthLimitingTextInputFormatter(_maxAliasLength)],
            onSubmitted: (_) {
              _addAlias();
              _aliasFocus.requestFocus();
            },
            style: context.text.value.copyWith(color: colors.ink),
            decoration: InputDecoration(
              isCollapsed: true,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 7),
              hintText: context.texts.equipmentFormAliasesAdd,
              hintStyle: context.text.value.copyWith(color: colors.faint),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final colors = context.colors;
    final machine = widget.machine;
    final isArchived = machine?.isArchived ?? false;
    return Scaffold(
      body: PaperPage(
        bottomSpace: 24,
        children: [
          PaperTopBar(title: machine == null ? texts.equipmentNewTitle : texts.equipmentIdEditTitle, onBack: () => Navigator.of(context).pop()),
          PaperBlock(
            children: [
              FieldRow(
                label: texts.equipmentFormName,
                error: _nameError,
                child: PlainField(controller: _name, placeholder: texts.equipmentFormNameHelp, maxLength: 80),
              ),
              FieldRow(
                label: texts.equipmentFormType,
                child: PickerField(
                  title: texts.equipmentFormType,
                  items: [for (final type in equipmentTypes) PickerItem(value: type, label: equipmentTypesText(texts, type) ?? type)],
                  value: _type,
                  onChanged: (chosen) => setState(() => _type = chosen ?? _type),
                ),
              ),
              FieldRow(label: texts.equipmentFormAliasesHelp, isStacked: true, error: _aliasesError, child: _aliasesField()),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 16, 4, 6),
            child: Text(texts.equipmentFormPassport, style: context.text.caption.copyWith(color: colors.muted)),
          ),
          PaperBlock(
            children: [
              FieldRow(
                label: texts.equipmentFormBrand,
                child: PlainField(controller: _brand, maxLength: 80),
              ),
              FieldRow(
                label: texts.equipmentFormModel,
                child: PlainField(controller: _model, maxLength: 80),
              ),
              FieldRow(
                label: texts.equipmentFormPlateNumber,
                child: PlainField(controller: _plateNumber, maxLength: 40, textCapitalization: TextCapitalization.characters),
              ),
            ],
          ),
          const SizedBox(height: PaperSize.blockGap),
          PaperBlock(
            children: [
              SwitchRow(
                label: texts.equipmentFormIsExternal,
                hint: texts.equipmentFormIsExternalHelp,
                isOn: _isExternal,
                onChanged: (isOn) => setState(() => _isExternal = isOn),
              ),
              CollapseRow(
                label: texts.equipmentFormNotes,
                hasValue: _notes.text.isNotEmpty,
                child: PlainField(controller: _notes, maxLines: 6, maxLength: 2000),
              ),
            ],
          ),
          if (machine != null) ...[
            const SizedBox(height: PaperSize.blockGap),
            Tap(
              onTap: _isArchiving ? null : () => _setArchived(!isArchived),
              child: SizedBox(
                height: PaperSize.row,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(isArchived ? LucideIcons.archiveRestore : LucideIcons.archive, size: 18, color: _isArchiving ? colors.faint : colors.ink),
                    const SizedBox(width: 8),
                    Text(
                      isArchived ? texts.commonRestore : texts.commonArchive,
                      style: context.text.value.copyWith(color: _isArchiving ? colors.faint : colors.ink),
                    ),
                  ],
                ),
              ),
            ),
            if (!isArchived)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  texts.equipmentIdArchiveHelp,
                  textAlign: TextAlign.center,
                  style: context.text.note.copyWith(color: colors.muted),
                ),
              ),
          ],
        ],
      ),
      bottomNavigationBar: KeyboardActionBar(
        children: [PrimaryButton(label: texts.commonSave, onPressed: _save, isLoading: _isSaving)],
      ),
    );
  }
}
