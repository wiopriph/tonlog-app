import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/account.dart';
import '../../data/money.dart';
import '../../data/payroll.dart';
import '../../l10n/l10n.dart';
import '../../logic/errors.dart';
import '../../logic/money.dart';
import '../../logic/payments.dart';
import '../../logic/payroll.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';

/// The form of an employee: a new one, or an existing one with the archive row at the end. Closes with the saved employee.
class EmployeeFormScreen extends ConsumerStatefulWidget {
  const EmployeeFormScreen({super.key, this.employee});

  final Employee? employee;

  @override
  ConsumerState<EmployeeFormScreen> createState() => _EmployeeFormScreenState();
}

class _EmployeeFormScreenState extends ConsumerState<EmployeeFormScreen> {
  late final _name = TextEditingController(text: widget.employee?.name ?? '');
  late final _dailyRate = TextEditingController(text: amountInputText(widget.employee?.dailyRateMinor, _minorUnit));
  late final _phone = TextEditingController(text: widget.employee?.phone ?? '');
  late final _notes = TextEditingController(text: widget.employee?.notes ?? '');
  // Zero is shown as an empty field: most employees have no old debt.
  late final _openingBalance = TextEditingController(
    text: signedAmountInputText((widget.employee?.openingBalanceMinor ?? 0) == 0 ? null : widget.employee?.openingBalanceMinor, _minorUnit),
  );
  late final _openingNote = TextEditingController(text: widget.employee?.openingBalanceNote ?? '');
  Map<EmployeeField, EmployeeProblem> _problems = const {};
  bool _isSaving = false;
  bool _isArchiving = false;

  int get _minorUnit => ref.read(accountProvider).value?.company?.currencyMinorUnit ?? 2;

  @override
  void dispose() {
    for (final controller in [_name, _dailyRate, _phone, _notes, _openingBalance, _openingNote]) {
      controller.dispose();
    }
    super.dispose();
  }

  String? _problemText(AppLocalizations texts, EmployeeField field) {
    return switch (_problems[field]) {
      EmployeeProblem.required => texts.validationRequired,
      EmployeeProblem.tooLong => texts.validationTooLong,
      EmployeeProblem.amount => texts.validationAmount,
      EmployeeProblem.signedAmount => texts.validationSignedAmount,
      null => null,
    };
  }

  Future<void> _save() async {
    final texts = context.texts;
    FocusScope.of(context).unfocus();
    final problems = employeeProblems(
      name: _name.text,
      dailyRateText: _dailyRate.text,
      openingBalanceText: _openingBalance.text,
      minorUnit: _minorUnit,
    );
    setState(() => _problems = problems);
    if (problems.isNotEmpty || _isSaving) {
      return;
    }
    setState(() => _isSaving = true);
    try {
      final saved = await ref.read(payrollDataProvider).saveEmployee({
        'name': _name.text,
        'daily_rate_minor': _dailyRate.text.trim().isEmpty ? null : parseAmountInput(_dailyRate.text, _minorUnit),
        'phone': _phone.text,
        'notes': _notes.text,
        'opening_balance_minor': openingAmount(_openingBalance.text, _minorUnit) ?? 0,
        'opening_balance_note': _openingNote.text,
      }, id: widget.employee?.id);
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
    final employee = widget.employee;
    if (employee == null || _isArchiving) {
      return;
    }
    final texts = context.texts;
    setState(() => _isArchiving = true);
    try {
      final saved = await ref.read(payrollDataProvider).setEmployeeArchived(employee.id, shouldArchive: shouldArchive);
      if (!mounted) {
        return;
      }
      showPaperMessage(context, texts.commonSaved);
      Navigator.of(context).pop(saved);
    } on Object catch (error) {
      if (mounted) {
        setState(() => _isArchiving = false);
        showPaperMessage(context, errorText(texts, error), isError: true);
      }
    }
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
    final money = moneyOf(context, ref);
    final employee = widget.employee;
    final isArchived = employee?.isArchived ?? false;
    final noteStyle = context.text.note.copyWith(color: colors.muted);
    return Scaffold(
      body: PaperPage(
        bottomSpace: 24,
        children: [
          PaperTopBar(title: employee == null ? texts.employeesNewTitle : texts.employeesIdEditTitle, onBack: () => Navigator.of(context).pop()),
          PaperBlock(
            children: [
              FieldRow(
                label: texts.employeeFormName,
                error: _problemText(texts, EmployeeField.name),
                child: PlainField(controller: _name, maxLength: 120, textCapitalization: TextCapitalization.words),
              ),
              FieldRow(
                label: texts.employeeFormDailyRate,
                error: _problemText(texts, EmployeeField.dailyRate),
                child: _withUnit(PlainField(controller: _dailyRate, keyboardType: const TextInputType.numberWithOptions(decimal: true)), texts.employeeFormPerDay(money.currencyCode)),
              ),
              FieldRow(
                label: texts.employeeFormPhone,
                child: PlainField(controller: _phone, maxLength: 40, keyboardType: TextInputType.phone),
              ),
              CollapseRow(
                label: texts.employeeFormNotes,
                hasValue: _notes.text.isNotEmpty,
                child: PlainField(controller: _notes, maxLines: 6, maxLength: 2000),
              ),
            ],
          ),
          Padding(padding: const EdgeInsets.fromLTRB(4, 6, 4, 0), child: Text(texts.employeeFormDailyRateHelp, style: noteStyle)),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 16, 4, 6),
            child: Text(texts.employeeFormOpeningTitle, style: context.text.caption.copyWith(color: colors.muted)),
          ),
          PaperBlock(
            children: [
              FieldRow(
                label: texts.employeeFormOpeningBalance,
                error: _problemText(texts, EmployeeField.openingBalance),
                // The minus of an advance is not on every number keyboard, so the keyboard is the full one.
                child: _withUnit(
                  PlainField(controller: _openingBalance, placeholder: '0', keyboardType: TextInputType.text, textCapitalization: TextCapitalization.none),
                  money.currencyCode,
                ),
              ),
              FieldRow(
                label: texts.employeeFormOpeningNote,
                child: PlainField(controller: _openingNote, maxLength: 500),
              ),
            ],
          ),
          Padding(padding: const EdgeInsets.fromLTRB(4, 6, 4, 0), child: Text(texts.employeeFormOpeningHelp, style: noteStyle)),
          if (employee != null) ...[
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
                    Text(isArchived ? texts.commonRestore : texts.commonArchive, style: context.text.value.copyWith(color: _isArchiving ? colors.faint : colors.ink)),
                  ],
                ),
              ),
            ),
            if (!isArchived)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(texts.employeesIdArchiveHelp, textAlign: TextAlign.center, style: noteStyle),
              ),
          ],
        ],
      ),
      bottomNavigationBar: KeyboardActionBar(children: [PrimaryButton(label: texts.commonSave, onPressed: _save, isLoading: _isSaving)]),
    );
  }
}
