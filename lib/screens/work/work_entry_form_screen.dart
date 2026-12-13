import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/account.dart';
import '../../data/work.dart';
import '../../l10n/l10n.dart';
import '../../logic/dates.dart';
import '../../logic/equipment.dart';
import '../../logic/errors.dart';
import '../../logic/work_form.dart';
import '../../logic/work_format.dart';
import '../../logic/work_time.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';

/// Opens an existing work entry by its id and shows its form.
class WorkEntryEditScreen extends ConsumerStatefulWidget {
  const WorkEntryEditScreen({super.key, required this.entryId});

  final String entryId;

  @override
  ConsumerState<WorkEntryEditScreen> createState() => _WorkEntryEditScreenState();
}

class _WorkEntryEditScreenState extends ConsumerState<WorkEntryEditScreen> {
  WorkEntry? _entry;
  bool _hasLoaded = false;
  bool _hasFailed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final entry = await ref.read(workDataProvider).entry(widget.entryId);
      if (mounted) {
        setState(() {
          _entry = entry;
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
    final entry = _entry;
    if (entry != null) {
      return WorkEntryFormScreen(entry: entry);
    }
    return Scaffold(
      body: PaperPage(
        children: [
          PaperTopBar(title: texts.workIdTitle, onBack: () => Navigator.of(context).pop()),
          if (_hasFailed) LoadFailed(onRetry: _load) else if (_hasLoaded) EmptyLine(text: texts.workIdNotFound) else const SkeletonRows(),
        ],
      ),
    );
  }
}

class _IntervalRow {
  _IntervalRow({String start = '', String end = ''}) : start = TextEditingController(text: start), end = TextEditingController(text: end);

  final TextEditingController start;
  final TextEditingController end;

  void dispose() {
    start.dispose();
    end.dispose();
  }
}

/// The form of a work entry. Closes with the saved or deleted entry, so the list can show its day.
class WorkEntryFormScreen extends ConsumerStatefulWidget {
  const WorkEntryFormScreen({super.key, this.entry, this.initialDate, this.initialEquipmentId, this.initialOrderId});

  final WorkEntry? entry;
  final String? initialDate;
  final String? initialEquipmentId;
  final String? initialOrderId;

  @override
  ConsumerState<WorkEntryFormScreen> createState() => _WorkEntryFormScreenState();
}

class _WorkEntryFormScreenState extends ConsumerState<WorkEntryFormScreen> {
  final _scroll = ScrollController();
  late String _workDate;
  String? _equipmentId;
  String? _orderId;
  late WorkEntryMode _mode;
  late List<_IntervalRow> _intervalRows;
  late final TextEditingController _hours;
  late final TextEditingController _minutes;
  late final TextEditingController _tripCount;
  late final TextEditingController _place;
  late final TextEditingController _description;
  late final TextEditingController _sourceText;
  late bool _needsReview;

  List<Equipment> _machines = const [];
  bool _hasLoadedMachines = false;
  List<OrderOption> _orders = const [];
  List<WorkInterval> _otherIntervals = const [];
  Map<String, String> _errors = const {};
  bool _isSaving = false;
  bool _shouldAddAnother = false;
  int _formRound = 0;

  String get _today => todayInTimeZone(ref.read(accountProvider).value?.company?.timeZone ?? 'UTC');

  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    final manualMinutes = entry?.manualMinutes ?? 0;
    _workDate = entry?.workDate ?? widget.initialDate ?? _today;
    _equipmentId = entry?.equipmentId ?? widget.initialEquipmentId;
    _orderId = entry?.orderId ?? widget.initialOrderId;
    _mode = entry?.kind == 'trips' ? WorkEntryMode.trips : (manualMinutes > 0 ? WorkEntryMode.total : WorkEntryMode.intervals);
    final savedIntervals = entry?.intervals ?? const <WorkInterval>[];
    _intervalRows = savedIntervals.isEmpty ? [_newRow()] : [for (final interval in savedIntervals) _newRow(start: interval.start, end: interval.end ?? '')];
    _hours = _watched(manualMinutes > 0 ? '${manualMinutes ~/ 60}' : '');
    _minutes = _watched(manualMinutes % 60 > 0 ? '${manualMinutes % 60}' : '');
    final tripCount = entry?.tripCount ?? 0;
    _tripCount = TextEditingController(text: tripCount > 0 ? '$tripCount' : '');
    _place = TextEditingController(text: entry?.place ?? '');
    _description = TextEditingController(text: entry?.description ?? '');
    _sourceText = TextEditingController(text: entry?.sourceText ?? '');
    _needsReview = entry?.needsReview ?? false;
    _loadMachines();
    _loadOrders();
    _loadOtherIntervals();
  }

  @override
  void dispose() {
    for (final row in _intervalRows) {
      row.dispose();
    }
    for (final controller in [_hours, _minutes, _tripCount, _place, _description, _sourceText]) {
      controller.dispose();
    }
    _scroll.dispose();
    super.dispose();
  }

  // The net time and the overlap warning follow every keystroke.
  TextEditingController _watched(String text) => TextEditingController(text: text)..addListener(_refresh);

  _IntervalRow _newRow({String start = '', String end = ''}) {
    final row = _IntervalRow(start: start, end: end);
    row.start.addListener(_refresh);
    row.end.addListener(_refresh);
    return row;
  }

  void _refresh() {
    if (mounted) {
      setState(() {});
    }
  }

  IntervalsResult _collect() {
    return collectIntervals([for (final row in _intervalRows) (start: row.start.text, end: row.end.text)], needsReview: _needsReview);
  }

  Future<void> _loadMachines() async {
    try {
      final machines = await ref.read(workDataProvider).machines();
      if (mounted) {
        setState(() {
          _machines = machines;
          _hasLoadedMachines = true;
        });
      }
    } on Object catch (error) {
      if (mounted) {
        showPaperMessage(context, errorText(context.texts, error), isError: true);
      }
    }
  }

  Future<void> _loadOrders() async {
    try {
      final orders = await ref.read(workDataProvider).orders();
      if (mounted) {
        setState(() => _orders = orders);
        _fillPlaceFromOrder();
      }
    } on Object {
      // Without the orders the row is simply not shown; the entry can still be saved.
    }
  }

  Future<void> _loadOtherIntervals() async {
    final equipmentId = _equipmentId;
    final workDate = _workDate;
    setState(() => _otherIntervals = const []);
    if (equipmentId == null || !isIsoDate(workDate)) {
      return;
    }
    try {
      final intervals = await ref.read(workDataProvider).otherIntervals(equipmentId: equipmentId, workDate: workDate, exceptEntryId: widget.entry?.id);
      if (mounted && equipmentId == _equipmentId && workDate == _workDate) {
        setState(() => _otherIntervals = intervals);
      }
    } on Object {
      // The warning is a hint; the database still checks the day total on save.
    }
  }

  // The order knows where the machine works.
  void _fillPlaceFromOrder() {
    for (final order in _orders) {
      if (order.id == _orderId && order.place.isNotEmpty && _place.text.trim().isEmpty) {
        _place.text = order.place;
      }
    }
  }

  Map<String, String> _validate(AppLocalizations texts) {
    final errors = <String, String>{};
    if (!isIsoDate(_workDate)) {
      errors['workDate'] = texts.validationDate;
    } else if (_workDate.compareTo(_today) > 0) {
      errors['workDate'] = texts.validationDateInFuture;
    }
    if (_equipmentId == null) {
      errors['equipmentId'] = texts.validationRequired;
    }
    switch (_mode) {
      case WorkEntryMode.intervals:
        final message = switch (_collect().problem) {
          IntervalsProblem.timeFormat => texts.workEntryFormTimeFormat,
          IntervalsProblem.invalidIntervals => texts.errorsInvalidIntervals,
          IntervalsProblem.intervalsOverlap => texts.errorsIntervalsOverlap,
          IntervalsProblem.intervalsRequired => texts.workEntryFormIntervalsRequired,
          null => null,
        };
        if (message != null) {
          errors['intervals'] = message;
        }
      case WorkEntryMode.total:
        final message = switch (totalProblem(_hours.text, _minutes.text, needsReview: _needsReview)) {
          AmountProblem.number => texts.validationNumber,
          AmountProblem.dayMinutesExceeded => texts.errorsDayMinutesExceeded,
          AmountProblem.required => texts.validationRequired,
          null => null,
        };
        if (message != null) {
          errors['total'] = message;
        }
      case WorkEntryMode.trips:
        final message = switch (tripsProblem(_tripCount.text, needsReview: _needsReview)) {
          AmountProblem.number || AmountProblem.dayMinutesExceeded => texts.validationNumber,
          AmountProblem.required => texts.validationRequired,
          null => null,
        };
        if (message != null) {
          errors['tripCount'] = message;
        }
    }
    return errors;
  }

  void _resetForNext() {
    for (final row in _intervalRows) {
      row.dispose();
    }
    setState(() {
      _intervalRows = [_newRow()];
      _hours.clear();
      _minutes.clear();
      _tripCount.clear();
      _place.clear();
      _description.clear();
      _sourceText.clear();
      _needsReview = false;
      _errors = const {};
      _formRound += 1;
    });
    if (_scroll.hasClients) {
      _scroll.jumpTo(0);
    }
  }

  Future<void> _save({required bool shouldAddAnother}) async {
    final texts = context.texts;
    FocusScope.of(context).unfocus();
    final errors = _validate(texts);
    setState(() => _errors = errors);
    final equipmentId = _equipmentId;
    if (errors.isNotEmpty || equipmentId == null || _isSaving) {
      return;
    }
    setState(() {
      _isSaving = true;
      _shouldAddAnother = shouldAddAnother;
    });
    final total = totalMinutes(_hours.text, _minutes.text) ?? 0;
    final trips = readCount(_tripCount.text) ?? 0;
    try {
      final saved = await ref.read(workDataProvider).saveEntry({
        'equipment_id': equipmentId,
        'order_id': _orderId,
        'work_date': _workDate,
        'kind': _mode == WorkEntryMode.trips ? 'trips' : 'time',
        'intervals': _mode == WorkEntryMode.intervals ? [for (final interval in _collect().intervals) interval.toJson()] : const <Object>[],
        'manual_minutes': _mode == WorkEntryMode.total && total > 0 ? total : null,
        'trip_count': _mode == WorkEntryMode.trips && trips > 0 ? trips : null,
        'place': _place.text,
        'description': _description.text,
        'source_text': _sourceText.text,
        'needs_review': _needsReview,
      }, id: widget.entry?.id);
      if (!mounted) {
        return;
      }
      showPaperMessage(context, texts.commonSaved);
      if (shouldAddAnother) {
        setState(() => _isSaving = false);
        _resetForNext();
        await _loadOtherIntervals();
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
    final entry = widget.entry;
    if (entry == null) {
      return;
    }
    final texts = context.texts;
    final isConfirmed = await showPaperSheet<bool>(
      context,
      title: texts.workEntryFormDeleteTitle,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(12, 0, 12, 12 + MediaQuery.viewPaddingOf(sheetContext).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
              child: Text(texts.workEntryFormDeleteText, style: sheetContext.text.label.copyWith(color: sheetContext.colors.muted)),
            ),
            Row(
              children: [
                Expanded(
                  child: SecondaryButton(label: texts.commonCancel, onPressed: () => Navigator.of(sheetContext).pop(false)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DangerButton(label: texts.commonDelete, onPressed: () => Navigator.of(sheetContext).pop(true)),
                ),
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
      await ref.read(workDataProvider).deleteEntry(entry.id);
      if (!mounted) {
        return;
      }
      showPaperMessage(context, texts.workIdDeletedToast);
      Navigator.of(context).pop(entry);
    } on Object catch (error) {
      if (mounted) {
        showPaperMessage(context, errorText(texts, error), isError: true);
      }
    }
  }

  Widget _shortNumber(TextEditingController controller, {required int maxLength, required String label}) {
    final colors = context.colors;
    OutlineInputBorder frame(Color color) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(PaperSize.fieldRadius),
        borderSide: BorderSide(color: color),
      );
    }

    return Semantics(
      label: label,
      child: SizedBox(
        width: 64,
        height: 40,
        child: TextField(
          controller: controller,
          textAlign: TextAlign.center,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(maxLength)],
          style: context.text.numeric(context.text.value).copyWith(color: colors.ink),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: colors.paper,
            contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 9),
            enabledBorder: frame(colors.line),
            focusedBorder: frame(colors.ink),
          ),
        ),
      ),
    );
  }

  Widget _intervalsField() {
    final texts = context.texts;
    final colors = context.colors;
    final previewMinutes = intervalsMinutes(_collect().intervals);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final row in _intervalRows)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                TimeField(controller: row.start, placeholder: '08:40', label: texts.workEntryFormStart),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text('-', style: context.text.value.copyWith(color: colors.muted)),
                ),
                TimeField(controller: row.end, isEnd: true, placeholder: '11:30', label: texts.workEntryFormEnd),
                if (_intervalRows.length > 1)
                  Tap(
                    onTap: () => setState(() {
                      _intervalRows.remove(row);
                      row.dispose();
                    }),
                    label: texts.workEntryFormRemoveInterval,
                    radius: 20,
                    minSize: 40,
                    child: Icon(LucideIcons.x, size: 20, color: colors.muted),
                  ),
              ],
            ),
          ),
        Row(
          children: [
            SmallButton(label: texts.workEntryFormAddInterval, icon: LucideIcons.plus, onPressed: () => setState(() => _intervalRows.add(_newRow()))),
            if (previewMinutes > 0)
              Expanded(
                child: Text(
                  texts.workEntryFormNetTime(formatDuration(texts, previewMinutes)),
                  textAlign: TextAlign.right,
                  style: context.text.numeric(context.text.label).copyWith(fontWeight: FontWeight.w500),
                ),
              ),
          ],
        ),
      ],
    );
  }

  List<Widget> _amountRows() {
    final texts = context.texts;
    final colors = context.colors;
    final suffix = context.text.label.copyWith(color: colors.muted);
    return switch (_mode) {
      WorkEntryMode.intervals => [FieldRow(label: texts.workEntryFormIntervals, isStacked: true, error: _errors['intervals'], child: _intervalsField())],
      WorkEntryMode.total => [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FieldRow(
              label: texts.workEntryFormTotalTime,
              error: _errors['total'],
              child: Row(
                children: [
                  _shortNumber(_hours, maxLength: 2, label: texts.workEntryFormHours),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(texts.workEntryFormHours, style: suffix),
                  ),
                  _shortNumber(_minutes, maxLength: 2, label: texts.workEntryFormMinutes),
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Text(texts.workEntryFormMinutes, style: suffix),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
              child: Text(texts.workEntryFormTotalHelp, style: context.text.note.copyWith(color: colors.muted)),
            ),
          ],
        ),
      ],
      WorkEntryMode.trips => [
        FieldRow(
          label: texts.workEntryFormTrips,
          error: _errors['tripCount'],
          child: Row(
            children: [
              _shortNumber(_tripCount, maxLength: 3, label: texts.workEntryFormTrips),
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Text(texts.workEntryFormTripsSuffix, style: suffix),
              ),
            ],
          ),
        ),
      ],
    };
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final colors = context.colors;
    final entry = widget.entry;
    final isCharged = entry?.chargeId != null;
    // Archived machines are not offered, except the one this entry already belongs to.
    final machineItems = [
      for (final machine in _machines)
        if (!machine.isArchived || machine.id == entry?.equipmentId)
          PickerItem(value: machine.id, label: machine.name, description: machine.aliases.join(', '), searchText: equipmentSearchText(machine)),
    ];
    // Completed orders are not offered, except the one this entry already belongs to.
    final orderItems = [
      for (final order in _orders)
        if (order.isActive || order.id == _orderId) PickerItem(value: order.id, label: order.title, description: order.place.isEmpty ? null : order.place),
    ];
    final hasOtherOverlap = _mode == WorkEntryMode.intervals && hasOverlap(_collect().intervals, _otherIntervals);
    final hasNoMachines = _hasLoadedMachines && machineItems.isEmpty;
    final title = entry == null ? texts.workNewTitle : texts.workIdTitle;

    if (hasNoMachines) {
      return Scaffold(
        body: PaperPage(
          children: [
            PaperTopBar(title: title, onBack: () => Navigator.of(context).pop()),
            FirstRunBlock(
              title: texts.workEntryFormNoMachinesTitle,
              text: '',
              actionLabel: texts.workEntryFormAddMachine,
              onAction: () async {
                await context.push('/more/equipment/new');
                await _loadMachines();
              },
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: PaperPage(
        controller: _scroll,
        bottomSpace: 24,
        children: [
          PaperTopBar(title: title, onBack: () => Navigator.of(context).pop()),
          if (isCharged) ...[
            PaperBlock(
              background: colors.paper,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2, right: 8),
                      child: Icon(LucideIcons.receiptText, size: 18, color: colors.ink),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(texts.workEntryFormChargedTitle, style: context.text.listTitleStrong),
                          Text(texts.workEntryFormChargedText, style: context.text.note.copyWith(color: colors.muted)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: PaperSize.blockGap),
          ],
          PaperBlock(
            children: [
              FieldRow(
                label: texts.workEntryFormDate,
                error: _errors['workDate'],
                child: DateField(
                  date: _workDate,
                  today: _today,
                  max: _today,
                  onChanged: (date) {
                    setState(() => _workDate = date);
                    _loadOtherIntervals();
                  },
                ),
              ),
              FieldRow(
                label: texts.workEntryFormMachine,
                error: _errors['equipmentId'],
                child: PickerField(
                  title: texts.workEntryFormMachine,
                  items: machineItems,
                  value: _equipmentId,
                  placeholder: texts.workEntryFormChooseMachine,
                  recentKey: 'machine',
                  onChanged: (chosen) {
                    setState(() => _equipmentId = chosen ?? _equipmentId);
                    _loadOtherIntervals();
                  },
                ),
              ),
              if (orderItems.isNotEmpty)
                FieldRow(
                  label: texts.workEntryFormOrder,
                  child: PickerField(
                    title: texts.workEntryFormOrder,
                    items: orderItems,
                    value: _orderId,
                    placeholder: texts.ordersNoOrder,
                    recentKey: 'order',
                    isClearable: true,
                    isDisabled: isCharged,
                    onChanged: (chosen) {
                      setState(() => _orderId = chosen);
                      _fillPlaceFromOrder();
                    },
                  ),
                ),
            ],
          ),
          const SizedBox(height: PaperSize.blockGap),
          PaperBlock(
            key: ValueKey('amount-$_formRound'),
            children: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: Segmented<WorkEntryMode>(
                  items: {
                    WorkEntryMode.intervals: texts.workEntryFormModeIntervals,
                    WorkEntryMode.total: texts.workEntryFormModeTotal,
                    WorkEntryMode.trips: texts.workEntryFormModeTrips,
                  },
                  value: _mode,
                  onChanged: (mode) => setState(() => _mode = mode),
                  isFull: true,
                ),
              ),
              ..._amountRows(),
            ],
          ),
          if (hasOtherOverlap) ...[
            const SizedBox(height: PaperSize.blockGap),
            PaperBlock(
              background: colors.reviewBg,
              frame: colors.reviewLine,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              children: [
                Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Icon(LucideIcons.triangleAlert, size: 18, color: colors.reviewInk),
                    ),
                    Expanded(
                      child: Text(texts.workEntryFormOverlapWarning, style: context.text.label.copyWith(color: colors.reviewInk)),
                    ),
                  ],
                ),
              ],
            ),
          ],
          const SizedBox(height: PaperSize.blockGap),
          PaperBlock(
            key: ValueKey('details-$_formRound'),
            children: [
              FieldRow(
                label: texts.workEntryFormPlace,
                child: PlainField(controller: _place, maxLength: 120),
              ),
              FieldRow(
                label: texts.workEntryFormDescription,
                child: PlainField(controller: _description, maxLength: 2000),
              ),
              CollapseRow(
                label: texts.workEntryFormSourceText,
                hasValue: _sourceText.text.isNotEmpty,
                child: PlainField(controller: _sourceText, maxLines: 8, maxLength: 4000, placeholder: texts.workEntryFormSourceTextHelp),
              ),
            ],
          ),
          const SizedBox(height: PaperSize.blockGap),
          ReviewSwitch(
            hint: _needsReview ? texts.workEntryFormNeedsReviewOn : texts.workEntryFormNeedsReviewOff,
            isOn: _needsReview,
            onChanged: (isOn) => setState(() => _needsReview = isOn),
          ),
          if (entry != null)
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
          if (entry == null)
            SecondaryButton(label: texts.workEntryFormSaveAndAdd, isLoading: _isSaving && _shouldAddAnother, onPressed: () => _save(shouldAddAnother: true)),
          PrimaryButton(label: texts.commonSave, isLoading: _isSaving && !_shouldAddAnother, onPressed: () => _save(shouldAddAnother: false)),
        ],
      ),
    );
  }
}
