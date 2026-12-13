import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/changes.dart';
import '../../data/money.dart';
import '../../data/payroll.dart';
import '../../l10n/l10n.dart';
import '../../logic/payroll.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';

/// Employees with their daily rates; archived ones behind a link.
class EmployeesScreen extends ConsumerStatefulWidget {
  const EmployeesScreen({super.key});

  @override
  ConsumerState<EmployeesScreen> createState() => _EmployeesScreenState();
}

class _EmployeesScreenState extends ConsumerState<EmployeesScreen> {
  List<Employee>? _employees;
  bool _hasFailed = false;
  bool _isArchiveShown = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final employees = await ref.read(payrollDataProvider).employees();
      if (mounted) {
        setState(() {
          _employees = employees;
          _hasFailed = false;
        });
      }
    } on Object {
      if (mounted) {
        setState(() => _hasFailed = _employees == null);
      }
    }
  }

  Future<void> _add() async {
    final saved = await context.push<Employee>('/more/employees/new');
    if (saved != null && mounted) {
      context.push('/more/employees/${saved.id}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final colors = context.colors;
    final money = moneyOf(context, ref);
    ref.listen(dataChangesProvider, (_, _) => _load());
    final employees = _employees;
    final archivedCount = employees?.where((employee) => employee.isArchived).length ?? 0;
    final visibleEmployees = [
      for (final employee in employees ?? const <Employee>[])
        if (employee.isArchived == _isArchiveShown) employee,
    ];
    return PaperPage(
      onRefresh: _load,
      bottomSpace: 24,
      children: [
        PaperTopBar(
          title: texts.employeesIndexTitle,
          onBack: () => context.go('/more'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              LinkText(label: texts.employeesIndexToTimesheet, onTap: () => context.go('/more/payroll')),
              const SizedBox(width: 4),
              SmallButton(label: texts.commonAdd, icon: LucideIcons.plus, onPressed: _add),
            ],
          ),
        ),
        if (_hasFailed)
          LoadFailed(onRetry: _load)
        else if (employees == null)
          const SkeletonRows()
        else if (employees.isEmpty)
          PaperBlock(
            padding: const EdgeInsets.all(12),
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(texts.employeesIndexEmptyTitle, style: context.text.value.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(texts.employeesIndexEmptyText, style: context.text.label.copyWith(color: colors.muted)),
                ],
              ),
            ],
          )
        else ...[
          if (visibleEmployees.isNotEmpty)
            PaperBlock(
              children: [
                for (final employee in visibleEmployees)
                  Builder(
                    builder: (context) {
                      final rate = employee.dailyRateMinor;
                      final summary = [
                        employee.hasRate && rate != null ? texts.employeesIndexPerDay(money.format(rate)) : texts.employeesIndexNoRate,
                        employee.phone,
                      ].where((part) => part.isNotEmpty).join(' · ');
                      return Tap(
                        onTap: () => context.push('/more/employees/${employee.id}'),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 52),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(employee.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.listTitleStrong),
                                    Text(summary, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.note.copyWith(color: colors.muted)),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Icon(LucideIcons.chevronRight, size: 18, color: colors.faint),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
              ],
            )
          else
            EmptyLine(text: texts.employeesIndexNothingFound),
          if (archivedCount > 0 || _isArchiveShown)
            Align(
              alignment: Alignment.centerLeft,
              child: LinkText(
                label: _isArchiveShown ? texts.employeesIndexShowActive : texts.employeesIndexShowArchived('$archivedCount'),
                onTap: () => setState(() => _isArchiveShown = !_isArchiveShown),
              ),
            ),
        ],
      ],
    );
  }
}
