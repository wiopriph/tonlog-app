import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/paper.dart';
import '../../widgets/paper.dart';

/// An order in a list: the name, gray lines under it, and the debt with its word on the right.
class OrderRow extends StatelessWidget {
  const OrderRow({super.key, required this.title, required this.lines, required this.onTap, this.amount, this.amountLabel});

  final String title;
  final List<String> lines;
  final VoidCallback onTap;
  final String? amount;
  final String? amountLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final noteStyle = context.text.note.copyWith(color: colors.muted);
    return Tap(
      onTap: onTap,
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
                  Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.listTitleStrong),
                  for (final line in lines)
                    if (line.isNotEmpty) Text(line, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.numeric(noteStyle)),
                ],
              ),
            ),
            if (amount != null) ...[
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(amount!, style: context.text.numeric(context.text.listTitleStrong)),
                  if (amountLabel != null) Text(amountLabel!, style: noteStyle),
                ],
              ),
            ],
            const SizedBox(width: 8),
            Icon(LucideIcons.chevronRight, size: 18, color: colors.faint),
          ],
        ),
      ),
    );
  }
}
