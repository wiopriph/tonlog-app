import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../logic/equipment.dart';
import '../../logic/formats.dart';
import '../../logic/work_format.dart';
import '../../widgets/paper.dart';

/// Work entries as rows of one block. Pass machines to show the machine name; isDateShown adds the work date.
class WorkEntryList extends StatelessWidget {
  const WorkEntryList({super.key, required this.entries, required this.onOpen, this.machines, this.isDateShown = false});

  final List<WorkEntry> entries;
  final ValueChanged<WorkEntry> onOpen;
  final List<Equipment>? machines;
  final bool isDateShown;

  String _machineName(WorkEntry entry) {
    for (final machine in machines ?? const <Equipment>[]) {
      if (machine.id == entry.equipmentId) {
        return machine.name;
      }
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final locale = context.localeCode;
    return PaperBlock(
      children: [
        for (final entry in entries)
          Builder(
            builder: (context) {
              final details = [formatIntervals(entry), entry.place, entry.description].where((part) => part.isNotEmpty).join(' · ');
              final dateText = isDateShown
                  ? formatWorkDate(locale, entry.workDate, weekday: WeekdayStyle.short, hasDay: true, month: MonthStyle.short, hasYear: true)
                  : null;
              final lines = [if (machines != null) _machineName(entry), ?dateText, if (details.isNotEmpty) details];
              final amount = formatWorkAmount(texts, entry);
              return RecordRow(
                title: lines.isEmpty ? '' : lines.first,
                subtitle: lines.length > 1 ? lines.skip(1).join(' · ') : null,
                isSubtitleWrapped: true,
                value: amount.isNotEmpty ? amount : (entry.needsReview ? '?' : null),
                stateText: entry.needsReview ? texts.commonNeedsReview : (entry.chargeId != null ? texts.ordersCharged : null),
                state: entry.needsReview ? RecordState.review : RecordState.plain,
                onTap: () => onOpen(entry),
              );
            },
          ),
      ],
    );
  }
}
