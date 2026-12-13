import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/account.dart';
import '../../data/money.dart';
import '../../data/payroll.dart';
import '../../l10n/l10n.dart';
import '../../logic/errors.dart';
import '../../logic/formats.dart';
import '../../logic/money.dart';
import '../../logic/payroll.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';
import 'timesheet_status.dart';

/// One day of one employee in a window from the bottom. Completes with true when the day was saved or cleared.
Future<bool> showTimesheetDaySheet(BuildContext context, {required Employee employee, required String date, required TimesheetDay? day}) async {
  final dayText = formatWorkDate(context.localeCode, date, weekday: WeekdayStyle.short, hasDay: true, month: MonthStyle.short);
  final hasChanged = await showPaperSheet<bool>(
    context,
    title: '${employee.name} · $dayText',
    builder: (sheetContext) => _DayForm(employee: employee, date: date, day: day),
  );
  return hasChanged ?? false;
}

class _DayForm extends ConsumerStatefulWidget {
  const _DayForm({required this.employee, required this.date, required this.day});

  final Employee employee;
  final String date;
  final TimesheetDay? day;

  @override
  ConsumerState<_DayForm> createState() => _DayFormState();
}

class _DayFormState extends ConsumerState<_DayForm> {
  late String? _status = widget.day?.status ?? proposedStatus(widget.date);
  late final _amount = TextEditingController(text: widget.day?.status == otherStatus ? signedAmountInputText(widget.day?.amountMinor, _minorUnit) : '');
  late final _bonus = TextEditingController(text: (widget.day?.bonusMinor ?? 0) > 0 ? amountInputText(widget.day?.bonusMinor, _minorUnit) : '');
  late final _note = TextEditingController(text: widget.day?.note ?? '');
  Map<DayField, DayProblem> _problems = const {};
  bool _isSaving = false;
  // Which button was pressed; the form is checked for that outcome.
  bool _shouldConfirm = false;

  int get _minorUnit => ref.read(accountProvider).value?.company?.currencyMinorUnit ?? 2;

  bool get _isOther => _status == otherStatus;

  bool get _isConfirmed => widget.day?.isConfirmed ?? false;

  @override
  void dispose() {
    for (final controller in [_amount, _bonus, _note]) {
      controller.dispose();
    }
    super.dispose();
  }

  String? _problemText(AppLocalizations texts, DayField field) {
    return switch (_problems[field]) {
      DayProblem.required => texts.validationRequired,
      DayProblem.amountRequired => texts.errorsTimesheetAmountRequired,
      DayProblem.noteRequired => texts.errorsTimesheetNoteRequired,
      DayProblem.number => texts.validationNumber,
      null => null,
    };
  }

  // A confirmed day paid by the rate keeps the amount it was confirmed with.
  String _frozenText(AppLocalizations texts, Money money) {
    final saved = widget.day;
    final status = _status;
    final amountMinor = saved?.amountMinor;
    final isFrozen = saved != null && saved.isConfirmed && isRateStatus(saved.status) && status != null && isRateStatus(status);
    return isFrozen && amountMinor != null ? texts.timesheetDaySheetFrozen(money.format(amountMinor)) : '';
  }

  // What the day pays without the bonus, as text under the status buttons.
  String _payText(AppLocalizations texts, Money money, String frozenText) {
    final status = _status;
    if (status == null) {
      return '';
    }
    if (_isOther) {
      return texts.timesheetDaySheetAmountHelp;
    }
    if (!isRateStatus(status)) {
      return texts.timesheetDaySheetUnpaid;
    }
    if (frozenText.isNotEmpty) {
      return '';
    }
    final rate = widget.employee.dailyRateMinor;
    return widget.employee.hasRate && rate != null ? texts.timesheetDaySheetByRate(money.format(rate)) : texts.timesheetDaySheetNoRate;
  }

  Future<void> _save({required bool shouldConfirm}) async {
    final texts = context.texts;
    final status = _status;
    final problems = dayProblems(
      status: status,
      amountText: _amount.text,
      bonusText: _bonus.text,
      note: _note.text,
      shouldConfirm: shouldConfirm,
      minorUnit: _minorUnit,
    );
    setState(() => _problems = problems);
    if (problems.isNotEmpty || status == null || _isSaving) {
      return;
    }
    setState(() {
      _isSaving = true;
      _shouldConfirm = shouldConfirm;
    });
    try {
      await ref.read(payrollDataProvider).saveDay(
        {
          'status': status,
          'amount_minor': _isOther && _amount.text.trim().isNotEmpty ? nonNegativeAmount(_amount.text, _minorUnit) : null,
          'bonus_minor': _bonus.text.trim().isEmpty ? 0 : nonNegativeAmount(_bonus.text, _minorUnit),
          'note': _note.text,
          'is_confirmed': shouldConfirm,
        },
        employeeId: widget.employee.id,
        workDate: widget.date,
        id: widget.day?.id,
      );
      _finish(shouldConfirm ? texts.timesheetDaySheetConfirmedToast : texts.commonSaved);
    } on Object catch (error) {
      _fail(error);
    }
  }

  Future<void> _clear() async {
    final day = widget.day;
    if (day == null || _isSaving) {
      return;
    }
    final texts = context.texts;
    setState(() => _isSaving = true);
    try {
      await ref.read(payrollDataProvider).clearDay(day.id);
      _finish(texts.timesheetDaySheetClearedToast);
    } on Object catch (error) {
      _fail(error);
    }
  }

  void _finish(String message) {
    if (!mounted) {
      return;
    }
    showPaperMessage(context, message);
    Navigator.of(context).pop(true);
  }

  void _fail(Object error) {
    if (mounted) {
      setState(() => _isSaving = false);
      showPaperMessage(context, errorText(context.texts, error), isError: true);
    }
  }

  Widget _statusButton(String status) {
    final colors = context.colors;
    final isChosen = _status == status;
    final foreground = isChosen ? colors.card : colors.ink;
    return Tap(
      onTap: () => setState(() {
        _status = status;
        _problems = const {};
      }),
      radius: PaperSize.fieldRadius,
      child: Container(
        height: PaperSize.minTap,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: isChosen ? colors.ink : colors.card,
          borderRadius: BorderRadius.circular(PaperSize.fieldRadius),
          border: Border.all(color: isChosen ? colors.ink : colors.line),
        ),
        child: Row(
          children: [
            Icon(timesheetStatusIcon(status), size: 18, color: foreground),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                timesheetStatusesText(context.texts, status) ?? status,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.text.label.copyWith(color: foreground, height: 1.15, fontWeight: isChosen ? FontWeight.w500 : FontWeight.w400),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _amountField(TextEditingController controller, String currencyCode) {
    return Row(
      children: [
        Expanded(child: PlainField(controller: controller, placeholder: '0', keyboardType: const TextInputType.numberWithOptions(decimal: true))),
        const SizedBox(width: 8),
        Text(currencyCode, style: context.text.label.copyWith(color: context.colors.muted)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final colors = context.colors;
    final money = moneyOf(context, ref);
    final isFuture = widget.date.compareTo(companyToday(ref)) > 0;
    final frozenText = _frozenText(texts, money);
    final payText = _payText(texts, money, frozenText);
    final statusError = _problemText(texts, DayField.status);
    final noteStyle = context.text.note.copyWith(color: colors.muted);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(12, 0, 12, 12 + MediaQuery.viewPaddingOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            label: texts.timesheetDaySheetStatus,
            child: Column(
              children: [
                for (var index = 0; index < timesheetStatuses.length; index += 2)
                  Padding(
                    padding: EdgeInsets.only(top: index == 0 ? 0 : 6),
                    child: Row(
                      children: [
                        Expanded(child: _statusButton(timesheetStatuses[index])),
                        const SizedBox(width: 6),
                        Expanded(child: _statusButton(timesheetStatuses[index + 1])),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          if (statusError != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
              child: Text(statusError, style: context.text.note.copyWith(color: colors.danger)),
            ),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 36),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              child: Text.rich(
                TextSpan(
                  children: [
                    if (_isConfirmed) ...[
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: Padding(padding: const EdgeInsets.only(right: 4), child: Icon(LucideIcons.checkCheck, size: 16, color: colors.ink)),
                      ),
                      TextSpan(text: frozenText.isEmpty ? texts.timesheetDaySheetConfirmedTitle : frozenText, style: TextStyle(color: colors.ink)),
                      if (payText.isNotEmpty) const TextSpan(text: ' · '),
                    ],
                    TextSpan(text: payText),
                  ],
                ),
                style: noteStyle,
              ),
            ),
          ),
          PaperBlock(
            children: [
              if (_isOther)
                FieldRow(
                  label: texts.timesheetDaySheetAmount,
                  error: _problemText(texts, DayField.amount),
                  child: _amountField(_amount, money.currencyCode),
                ),
              FieldRow(
                label: texts.timesheetDaySheetBonus,
                error: _problemText(texts, DayField.bonus),
                child: _amountField(_bonus, money.currencyCode),
              ),
              FieldRow(
                label: texts.timesheetDaySheetNote,
                error: _problemText(texts, DayField.note),
                child: PlainField(controller: _note, maxLength: 500),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
            child: Text(
              isFuture ? texts.timesheetDaySheetFutureHelp : (_isConfirmed ? texts.timesheetDaySheetReopenHelp : texts.timesheetDaySheetBonusHelp),
              style: noteStyle,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SecondaryButton(
                  label: _isConfirmed ? texts.timesheetDaySheetReopen : texts.timesheetDaySheetSaveDraft,
                  isLoading: _isSaving && !_shouldConfirm,
                  onPressed: () => _save(shouldConfirm: false),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: PrimaryButton(
                  label: _isConfirmed ? texts.commonSave : texts.timesheetDaySheetConfirm,
                  isLoading: _isSaving && _shouldConfirm,
                  onPressed: isFuture ? null : () => _save(shouldConfirm: true),
                ),
              ),
            ],
          ),
          if (widget.day != null)
            Tap(
              onTap: _isSaving ? null : _clear,
              child: SizedBox(
                height: PaperSize.minTap,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(LucideIcons.eraser, size: 18, color: colors.danger),
                    const SizedBox(width: 8),
                    Text(texts.timesheetDaySheetClear, style: context.text.value.copyWith(color: colors.danger)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
