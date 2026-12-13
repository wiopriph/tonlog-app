import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/changes.dart';
import '../../data/work.dart';
import '../../l10n/l10n.dart';
import '../../logic/equipment.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';

class EquipmentListScreen extends ConsumerStatefulWidget {
  const EquipmentListScreen({super.key});

  @override
  ConsumerState<EquipmentListScreen> createState() => _EquipmentListScreenState();
}

class _EquipmentListScreenState extends ConsumerState<EquipmentListScreen> {
  final _search = TextEditingController();
  List<Equipment>? _machines;
  bool _hasFailed = false;
  bool _isArchiveShown = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final machines = await ref.read(workDataProvider).machines();
      if (mounted) {
        setState(() {
          _machines = machines;
          _hasFailed = false;
        });
      }
    } on Object {
      if (mounted) {
        setState(() => _hasFailed = _machines == null);
      }
    }
  }

  Future<void> _openCard(String id) async {
    await context.push('/more/equipment/$id');
    await _load();
  }

  Future<void> _add() async {
    final saved = await context.push<Equipment>('/more/equipment/new');
    await _load();
    if (saved != null && mounted) {
      await _openCard(saved.id);
    }
  }

  String _summary(AppLocalizations texts, Equipment machine) {
    return [
      equipmentTypesText(texts, machine.type) ?? '',
      if (machine.isExternal) texts.equipmentIndexExternal,
      machine.model,
      machine.aliases.join(', '),
    ].where((part) => part.isNotEmpty).join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final colors = context.colors;
    final machines = _machines;
    ref.listen(dataChangesProvider, (_, _) => _load());
    final archivedCount = machines?.where((machine) => machine.isArchived).length ?? 0;
    final visibleMachines = [
      for (final machine in machines ?? const <Equipment>[])
        if (machine.isArchived == _isArchiveShown && matchesEquipmentSearch(machine, _search.text)) machine,
    ];
    return PaperPage(
      onRefresh: _load,
      bottomSpace: 24,
      children: [
        PaperTopBar(
          title: texts.equipmentIndexTitle,
          onBack: () => context.go('/more'),
          trailing: SmallButton(label: texts.commonAdd, icon: LucideIcons.plus, onPressed: _add),
        ),
        if (_hasFailed)
          LoadFailed(onRetry: _load)
        else if (machines == null)
          const SkeletonRows()
        else if (machines.isEmpty)
          PaperBlock(
            padding: const EdgeInsets.all(12),
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(texts.equipmentIndexEmptyTitle, style: context.text.value.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(texts.equipmentIndexEmptyText, style: context.text.label.copyWith(color: colors.muted)),
                ],
              ),
            ],
          )
        else ...[
          SearchField(controller: _search, placeholder: texts.equipmentIndexSearchPlaceholder, onChanged: (_) => setState(() {})),
          const SizedBox(height: PaperSize.blockGap),
          if (visibleMachines.isNotEmpty)
            PaperBlock(
              children: [
                for (final machine in visibleMachines)
                  Builder(
                    builder: (context) {
                      final summary = _summary(texts, machine);
                      return Tap(
                        onTap: () => _openCard(machine.id),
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
                                    Text(machine.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.listTitleStrong),
                                    if (summary.isNotEmpty)
                                      Text(
                                        summary,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: context.text.note.copyWith(color: colors.muted),
                                      ),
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
            EmptyLine(text: texts.equipmentIndexNothingFound),
          if (archivedCount > 0 || _isArchiveShown)
            Align(
              alignment: Alignment.centerLeft,
              child: LinkText(
                label: _isArchiveShown ? texts.equipmentIndexShowActive : texts.equipmentIndexShowArchived('$archivedCount'),
                onTap: () => setState(() => _isArchiveShown = !_isArchiveShown),
              ),
            ),
        ],
      ],
    );
  }
}
