import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../data/locale.dart';
import '../l10n/l10n.dart';
import '../logic/dates.dart';
import '../logic/formats.dart';
import '../logic/period.dart';
import '../logic/work_time.dart';
import '../theme/paper.dart';
import '../widgets/paper.dart';

/// Every widget of the design system on one screen, in the three languages. Debug builds only:
/// the look is checked here before the real screens are ported. Sample values are not product texts.
class ShowcaseScreen extends ConsumerStatefulWidget {
  const ShowcaseScreen({super.key});

  @override
  ConsumerState<ShowcaseScreen> createState() => _ShowcaseScreenState();
}

class _ShowcaseScreenState extends ConsumerState<ShowcaseScreen> {
  static const _today = '2026-12-12';

  final _amount = TextEditingController(text: '3700.50');
  final _what = TextEditingController();
  final _start = TextEditingController(text: '8.40');
  final _end = TextEditingController(text: '12:00');
  final _search = TextEditingController();
  final _notes = TextEditingController();

  String _date = _today;
  String _optionalDate = '';
  String _mode = 'intervals';
  String? _machine = 'pc200';
  String? _contact;
  bool _isPaidNow = true;
  bool _needsReview = true;
  bool _isUnpaidOnly = false;
  String _selectedDay = '2026-12-10';
  Period _period = Period(mode: PeriodMode.week, today: _today, anchor: '2026-11-30');

  static const _machines = [
    PickerItem(value: 'pc200', label: 'PC200', description: 'Komatsu, big one'),
    PickerItem(value: 'kx', label: 'KX-57', description: 'Kubota'),
    PickerItem(value: 'truck1', label: 'Hino 6W', description: '82-4471'),
    PickerItem(value: 'truck2', label: 'Isuzu 10W'),
    PickerItem(value: 'roller', label: 'Sakai roller'),
    PickerItem(value: 'loader', label: 'JCB 3CX'),
    PickerItem(value: 'crane', label: 'Tadano 25t'),
    PickerItem(value: 'mini', label: 'U-17', description: 'mini'),
    PickerItem(value: 'grader', label: 'Mitsubishi grader'),
    PickerItem(value: 'pickup', label: 'Hilux'),
  ];

  @override
  void dispose() {
    for (final controller in [_amount, _what, _start, _end, _search, _notes]) {
      controller.dispose();
    }
    super.dispose();
  }

  String _money(int amountMinor) => formatMoney(context.localeCode, amountMinor, currencyCode: 'THB', minorUnit: 2);

  Widget _caption(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 6),
      child: Text(text, style: context.text.caption.copyWith(color: context.colors.muted)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final colors = context.colors;
    final text = context.text;
    final locale = context.localeCode;
    final monday = weekStart(_selectedDay);
    return Scaffold(
      body: PaperPage(
        bottomSpace: 24,
        children: [
          PaperTopBar(
            title: 'Design showcase',
            onBack: () => Navigator.of(context).pop(),
            trailing: Segmented<String>(
              items: const {'en': 'EN', 'th': 'TH', 'ru': 'RU'},
              value: locale,
              onChanged: (code) => ref.read(localeProvider.notifier).choose(code),
              isCompact: true,
            ),
          ),

          _caption('Text roles'),
          PaperBlock(
            padding: const EdgeInsets.all(12),
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_money(12450000), style: text.mainNumber),
                  Text(_money(370050), style: text.formAmount),
                  Text(texts.workIndexTitle, style: text.sectionTitle),
                  Text(_money(1845000), style: text.periodTotal),
                  Text(texts.menuChargeWeek, style: text.screenTitle),
                  Text(texts.homeStartTitle, style: text.value),
                  Text(texts.menuPayroll, style: text.listTitleStrong),
                  Text(texts.companyFieldsTimeZone, style: text.label.copyWith(color: colors.muted)),
                  Text(texts.homeResultHelp, style: text.note.copyWith(color: colors.muted)),
                  Text(formatWorkDate(locale, _today, weekday: WeekdayStyle.long, hasDay: true, month: MonthStyle.long, hasYear: true), style: text.caption),
                ],
              ),
            ],
          ),

          _caption('Period, filters, total'),
          PeriodNav(period: _period, onChanged: (period) => setState(() => _period = period)),
          FilterRow(
            children: [
              FilterChipButton(label: texts.expensesIndexUnpaidOnly, isSelected: _isUnpaidOnly, onTap: () => setState(() => _isUnpaidOnly = !_isUnpaidOnly)),
              FilterChipButton(label: texts.commonNeedsReview, isSelected: false, onTap: () {}),
              FilterChipButton(label: texts.expensesIndexAnyCategory, isSelected: false, hasArrow: true, onTap: () {}),
              FilterChipButton(label: texts.expensesIndexAnyMachine, isSelected: false, hasArrow: true, onTap: () {}),
              FilterChipButton(label: texts.expensesIndexAnyContact, isSelected: false, hasArrow: true, onTap: () {}),
            ],
          ),
          TotalRow(label: texts.expensesIndexTitle, detail: texts.unitsLiters(formatNumber(locale, 150)), value: _money(1845000)),

          _caption('Records'),
          PaperBlock(
            children: [
              RecordRow(title: 'Diesel', subtitle: '${formatWorkDate(locale, '2026-12-10', hasDay: true, month: MonthStyle.short)} · PC200', value: _money(370000), onTap: () {}),
              RecordRow(title: 'Hydraulic hose', subtitle: 'KX-57', value: _money(120000), stateText: _money(60000), state: RecordState.debt, onTap: () {}),
              RecordRow(title: 'Filters', subtitle: 'Hino 6W', value: '?', stateText: texts.commonNeedsReview, state: RecordState.review, onTap: () {}),
              SumRow(label: texts.homeCharged, value: _money(8400000), onTap: () {}),
              SumRow(label: texts.homePurchases, hint: texts.homeFuelBought(texts.unitsLiters(formatNumber(locale, 420))), value: '-${_money(2100000)}', onTap: () {}),
              SumRow(label: texts.homeDebtsPayable, value: _money(150000), isDanger: true),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Text(texts.expensesIndexReviewNote('1'), style: text.note.copyWith(color: colors.muted)),
          ),

          _caption('Days and weeks'),
          DayStrip(
            monday: monday,
            selected: _selectedDay,
            today: _today,
            onChanged: (day) => setState(() => _selectedDay = day),
            dots: {monday: DayDot.filled, addDays(monday, 1): DayDot.review, addDays(monday, 3): DayDot.filled},
          ),
          const SizedBox(height: PaperSize.blockGap),
          PaperBlock(
            children: [
              WeekRow(
                title: 'PC200',
                subtitle: 'Komatsu',
                total: formatClock(1250),
                cells: [
                  WeekCell(text: formatClock(170), state: CellState.filled, onTap: () {}),
                  WeekCell(text: formatClock(480), state: CellState.review, onTap: () {}),
                  WeekCell(state: CellState.empty, onTap: () {}),
                  WeekCell(text: '4', state: CellState.filled, onTap: () {}),
                  WeekCell(text: formatClock(600), state: CellState.filled, onTap: () {}),
                  const WeekCell(state: CellState.future),
                  const WeekCell(state: CellState.future),
                ],
              ),
              WeekRow(
                title: 'Somchai',
                total: _money(360000),
                cells: [
                  WeekCell(icon: LucideIcons.check, state: CellState.filled, onTap: () {}),
                  WeekCell(icon: LucideIcons.check, state: CellState.filled, hasBonus: true, onTap: () {}),
                  WeekCell(icon: LucideIcons.x, state: CellState.confirmedUnpaid, onTap: () {}),
                  WeekCell(icon: LucideIcons.check, state: CellState.unconfirmed, onTap: () {}),
                  WeekCell(icon: LucideIcons.check, state: CellState.unconfirmed, onTap: () {}),
                  const WeekCell(state: CellState.future),
                  const WeekCell(state: CellState.future),
                ],
              ),
            ],
          ),

          _caption('Form'),
          PaperBlock(
            children: [
              FieldRow(label: texts.expenseFormAmount('THB'), isStacked: true, child: PlainField(controller: _amount, isAmount: true, placeholder: '0')),
              FieldRow(label: texts.expenseFormDate, child: DateField(date: _date, today: _today, max: _today, onChanged: (date) => setState(() => _date = date))),
              FieldRow(
                label: texts.expenseFormDescription,
                error: _what.text.isEmpty ? texts.validationRequired : null,
                child: PlainField(controller: _what, placeholder: texts.expenseFormDescriptionHelp, onChanged: (_) => setState(() {})),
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
                  items: _machines,
                  value: _machine,
                  placeholder: texts.expenseFormNoMachine,
                  recentKey: 'showcase-machine',
                  isClearable: true,
                  onChanged: (chosen) => setState(() => _machine = chosen),
                ),
              ),
              FieldRow(
                label: texts.expenseFormContact,
                child: PickerField(
                  title: texts.expenseFormContact,
                  items: const [PickerItem(value: 'shop', label: 'PTT Station'), PickerItem(value: 'parts', label: 'Samui Parts')],
                  value: _contact,
                  placeholder: texts.expenseFormNoContact,
                  hint: _contact == null ? null : _money(150000),
                  isClearable: true,
                  onChanged: (chosen) => setState(() => _contact = chosen),
                  onCreate: (name) => showPaperMessage(context, texts.appPickerCreate(name)),
                ),
              ),
              FieldRow(
                label: texts.workEntryFormDate,
                child: DateField(date: _optionalDate, today: _today, isClearable: true, onChanged: (date) => setState(() => _optionalDate = date)),
              ),
              SwitchRow(
                label: texts.expenseFormPaidNow,
                hint: _isPaidNow ? texts.expenseFormPaidNowOn : texts.expenseFormPaidNowOff,
                isOn: _isPaidNow,
                onChanged: (isOn) => setState(() => _isPaidNow = isOn),
              ),
              CollapseRow(label: texts.expenseFormNotes, child: PlainField(controller: _notes, maxLines: 4)),
            ],
          ),
          const SizedBox(height: PaperSize.blockGap),
          PaperBlock(
            children: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: Segmented<String>(
                  items: {'intervals': texts.workEntryFormModeIntervals, 'total': texts.workEntryFormModeTotal, 'trips': texts.workEntryFormModeTrips},
                  value: _mode,
                  onChanged: (mode) => setState(() => _mode = mode),
                  isFull: true,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Row(
                  children: [
                    TimeField(controller: _start, placeholder: '08:00', label: texts.workEntryFormStart),
                    Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: Text('-', style: text.value.copyWith(color: colors.muted))),
                    TimeField(controller: _end, isEnd: true, placeholder: '17:00', label: texts.workEntryFormEnd),
                    const Spacer(),
                    SmallButton(label: texts.workEntryFormAddInterval, icon: LucideIcons.plus, onPressed: () {}),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: PaperSize.blockGap),
          ReviewSwitch(
            hint: _needsReview ? texts.expenseFormNeedsReviewOn : texts.expenseFormNeedsReviewOff,
            isOn: _needsReview,
            onChanged: (isOn) => setState(() => _needsReview = isOn),
          ),

          _caption('Card, search, states'),
          SearchField(controller: _search, placeholder: texts.commonSearch),
          const SizedBox(height: PaperSize.blockGap),
          CardFields(
            rows: [
              (label: texts.companyFieldsName, value: 'Superman Samui', isQuiet: false),
              (label: texts.companyFieldsCurrency, value: null, isQuiet: false),
              (label: texts.companyFieldsTimeZone, value: null, isQuiet: false),
            ],
            onFill: () {},
          ),
          SectionHead(title: texts.menuEquipment, onAdd: () {}),
          FirstRunBlock(title: texts.homeStartTitle, text: texts.homeStartText, actionLabel: texts.homeAddMachine, onAction: () {}),
          EmptyLine(text: texts.expensesIndexEmpty),
          const SkeletonRows(),
          const SizedBox(height: PaperSize.blockGap),
          LoadFailed(onRetry: () {}),
          const SizedBox(height: PaperSize.blockGap),
          InlineNotice(text: texts.errorsWorkEntryCharged, isError: true),

          _caption('Buttons, messages, windows'),
          PrimaryButton(label: texts.commonSave, onPressed: () => showPaperMessage(context, texts.commonSaved)),
          const SizedBox(height: PaperSize.blockGap),
          SecondaryButton(label: texts.expenseFormSaveAndAdd, onPressed: () => showPaperMessage(context, texts.errorsUnknown, isError: true)),
          const SizedBox(height: PaperSize.blockGap),
          Row(
            children: [
              SmallButton(label: texts.commonAdd, icon: LucideIcons.plus, onPressed: () {}),
              LinkText(label: texts.commonEdit, onTap: () {}),
              const Spacer(),
              AddButton(label: texts.expensesIndexPhotographReceipt, icon: LucideIcons.camera, isSecondary: true, onPressed: () {}),
              const SizedBox(width: 8),
              AddButton(
                label: texts.commonAdd,
                onPressed: () => showPaperSheet<void>(
                  context,
                  title: texts.commonAdd,
                  builder: (sheetContext) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      LinkRow(label: texts.layoutAppWork, icon: LucideIcons.calendarDays, onTap: () => Navigator.of(sheetContext).pop()),
                      LinkRow(label: texts.layoutAppExpenses, icon: LucideIcons.receipt, onTap: () => Navigator.of(sheetContext).pop()),
                      LinkRow(label: texts.layoutAppMoney, icon: LucideIcons.wallet, onTap: () => Navigator.of(sheetContext).pop()),
                      SizedBox(height: MediaQuery.viewPaddingOf(sheetContext).bottom + 8),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: PaperSize.blockGap),
          Text(texts.expenseFormDeleteTitle, textAlign: TextAlign.center, style: text.value.copyWith(color: colors.danger)),
        ],
      ),
      bottomNavigationBar: ActionBar(
        top: Text('${texts.commonNeedsReview}: ${unitsTripsText(texts, 3, '3')} · ${unitsDaysText(texts, 1.5, formatNumber(locale, 1.5))}', style: text.note.copyWith(color: colors.muted)),
        children: [
          SecondaryButton(label: texts.expenseFormSaveAndAdd, onPressed: () {}),
          PrimaryButton(label: texts.commonSave, onPressed: () {}),
        ],
      ),
    );
  }
}
