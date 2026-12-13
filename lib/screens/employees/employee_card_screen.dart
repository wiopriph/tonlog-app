import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/account.dart';
import '../../data/changes.dart';
import '../../data/money.dart';
import '../../data/payroll.dart';
import '../../l10n/l10n.dart';
import '../../logic/dates.dart';
import '../../logic/formats.dart';
import '../../logic/payments.dart';
import '../../logic/payroll.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';
import '../money/payment_list.dart';
import '../payroll/timesheet_status.dart';

const _recentLimit = 20;

/// The card of an employee for reading: the debt with the Pay button, the fields, days of this month and payments.
class EmployeeCardScreen extends ConsumerStatefulWidget {
  const EmployeeCardScreen({super.key, required this.employeeId});

  final String employeeId;

  @override
  ConsumerState<EmployeeCardScreen> createState() => _EmployeeCardScreenState();
}

class _EmployeeCardScreenState extends ConsumerState<EmployeeCardScreen> {
  Employee? _employee;
  EmployeeBalance? _balance;
  List<TimesheetDay> _days = const [];
  List<Payment> _payments = const [];
  bool _hasLoaded = false;
  bool _hasFailed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = ref.read(payrollDataProvider);
    final startDate = ref.read(accountProvider).value?.company?.trackingStartOn;
    try {
      final (employee, balance, days, payments) = await (
        data.employee(widget.employeeId),
        data.balance(widget.employeeId),
        data.monthDays(widget.employeeId, monthStart(companyToday(ref))),
        data.employeePayments(widget.employeeId, startDate: startDate),
      ).wait;
      if (mounted) {
        setState(() {
          _employee = employee;
          _balance = balance;
          _days = days;
          _payments = payments;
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

  void _back() => context.canPop() ? context.pop() : context.go('/more/employees');

  Future<void> _edit() async {
    final saved = await context.push<Employee>('/more/employees/${widget.employeeId}/edit', extra: _employee);
    if (saved != null && mounted) {
      setState(() => _employee = saved);
    }
  }

  Widget _balanceBlock(EmployeeBalance balance, Money money) {
    final texts = context.texts;
    final colors = context.colors;
    final amount = balance.balanceMinor > 0 ? '&amount=${balance.balanceMinor}' : '';
    return PaperBlock(
      padding: const EdgeInsets.all(12),
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(balance.balanceMinor < 0 ? texts.employeesIdAdvance : texts.employeesIdWeOwe, style: context.text.note.copyWith(color: colors.muted)),
                      Text(
                        money.format(balance.balanceMinor.abs()),
                        style: context.text.formAmount.copyWith(color: balance.balanceMinor > 0 ? colors.danger : colors.ink),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 120,
                  child: PrimaryButton(
                    label: texts.employeesIdPay,
                    onPressed: () => context.push('/money/new?direction=out&employee=${widget.employeeId}$amount'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              texts.employeesIdBalanceParts(money.format(balance.accruedMinor), money.format(balance.openingBalanceMinor), money.format(balance.paidMinor)),
              style: context.text.numeric(context.text.note).copyWith(color: colors.muted),
            ),
          ],
        ),
      ],
    );
  }

  Widget _dayRow(TimesheetDay day, Employee employee, Money money) {
    final texts = context.texts;
    final colors = context.colors;
    final details = [
      timesheetStatusesText(texts, day.status) ?? day.status,
      if (day.bonusMinor > 0) texts.employeesIdBonus(money.format(day.bonusMinor)),
      if (day.note.isNotEmpty) day.note,
    ].join(' · ');
    return Tap(
      onTap: () => context.go('/more/payroll?employee=${day.employeeId}&day=${day.workDate}'),
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        child: Row(
          children: [
            Icon(timesheetStatusIcon(day.status), size: 18, color: colors.muted),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    formatWorkDate(context.localeCode, day.workDate, weekday: WeekdayStyle.short, hasDay: true, month: MonthStyle.short),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.listTitleStrong,
                  ),
                  Text(details, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.note.copyWith(color: colors.muted)),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(money.format(dayPay(day, employee.dailyRateMinor)), style: context.text.numeric(context.text.listTitleStrong)),
                if (!day.isConfirmed) Text(texts.employeesIdNotConfirmed, style: context.text.note.copyWith(color: colors.muted)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final colors = context.colors;
    final money = moneyOf(context, ref);
    ref.listen(dataChangesProvider, (_, _) => _load());
    final employee = _employee;
    if (employee == null) {
      return PaperPage(
        children: [
          PaperTopBar(title: texts.employeesIdTitle, onBack: _back),
          if (_hasFailed) LoadFailed(onRetry: _load) else if (_hasLoaded) EmptyLine(text: texts.errorsEmployeeNotFound) else const SkeletonRows(),
        ],
      );
    }
    final balance = _balance;
    final archivedAt = employee.archivedAt;
    final rate = employee.dailyRateMinor;
    final opening = employee.openingBalanceMinor == 0
        ? ''
        : [money.format(employee.openingBalanceMinor), if (employee.openingBalanceNote.isNotEmpty) employee.openingBalanceNote].join(' · ');
    final monthName = formatWorkDate(context.localeCode, monthStart(companyToday(ref)), month: MonthStyle.long, hasYear: true);
    final noteStyle = context.text.note.copyWith(color: colors.muted);
    return PaperPage(
      onRefresh: _load,
      bottomSpace: 24,
      children: [
        PaperTopBar(title: employee.name, onBack: _back, trailing: LinkText(label: texts.commonEdit, onTap: _edit)),
        if (archivedAt != null) ...[
          PaperBlock(
            background: colors.paper,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    texts.employeesIdArchivedTitle(DateFormat.yMMMd(intlLocale(context.localeCode)).format(DateTime.parse(archivedAt).toLocal())),
                    style: context.text.listTitleStrong,
                  ),
                  Text(texts.employeesIdArchivedText, style: noteStyle),
                ],
              ),
            ],
          ),
          const SizedBox(height: PaperSize.blockGap),
        ],
        if (balance != null) ...[_balanceBlock(balance, money), const SizedBox(height: PaperSize.blockGap)],
        CardFields(
          rows: [
            (label: texts.employeesIdDailyRate, value: employee.hasRate && rate != null ? texts.employeesIdPerDay(money.format(rate)) : '', isQuiet: false),
            (label: texts.employeesIdPhone, value: employee.phone, isQuiet: false),
            (label: texts.employeesIdNotes, value: employee.notes, isQuiet: true),
            (label: texts.employeesIdOpeningBalance, value: opening, isQuiet: true),
          ],
          onFill: _edit,
        ),
        SectionHead(
          title: texts.employeesIdDaysTitle(monthName),
          trailing: LinkText(label: texts.employeesIdTimesheet, onTap: () => context.go('/more/payroll')),
        ),
        if (_days.isNotEmpty) ...[
          PaperBlock(children: [for (final day in _days) _dayRow(day, employee, money)]),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
            child: Text(texts.employeesIdMonthPay(money.format(sumConfirmedPay(_days))), style: noteStyle),
          ),
        ] else
          EmptyLine(text: texts.employeesIdNoDays),
        SectionHead(title: texts.employeesIdPaymentsTitle),
        if (_payments.isNotEmpty) ...[
          PaymentList(payments: _payments.take(_recentLimit).toList(), isPartyHidden: true, onOpen: (payment) => context.push(paymentLocation(payment))),
          if (_payments.length > _recentLimit)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
              child: Text(texts.employeesIdRecentOnly('$_recentLimit'), style: noteStyle),
            ),
        ] else
          EmptyLine(text: texts.employeesIdNoPayments),
      ],
    );
  }
}
