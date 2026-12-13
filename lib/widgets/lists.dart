import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/paper.dart';
import 'basics.dart';

/// The total of a period: a label, a gray detail and a number on the right. No block of its own.
class TotalRow extends StatelessWidget {
  const TotalRow({super.key, required this.label, required this.value, this.detail});

  final String label;
  final String value;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(label, style: context.text.label.copyWith(color: colors.muted)),
          const SizedBox(width: 8),
          Expanded(child: Text(detail ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.note.copyWith(color: colors.muted))),
          Text(value, style: context.text.periodTotal),
        ],
      ),
    );
  }
}

enum RecordState { plain, debt, quiet, review }

/// A record in a list: a title and a gray second line on the left, a sum and its state on the right.
class RecordRow extends StatelessWidget {
  const RecordRow({
    super.key,
    required this.title,
    this.subtitle,
    this.value,
    this.stateText,
    this.state = RecordState.plain,
    this.onTap,
    this.isSubtitleWrapped = false,
  });

  final String title;
  final String? subtitle;

  /// Work details are read in full, like in the web cabinet; other rows cut the line.
  final bool isSubtitleWrapped;
  final String? value;
  final String? stateText;
  final RecordState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isReview = state == RecordState.review;
    final stateColor = switch (state) {
      RecordState.debt => colors.danger,
      RecordState.review => colors.reviewInk,
      _ => colors.muted,
    };
    return Tap(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        color: isReview ? colors.reviewBg : null,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.listTitleStrong),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      maxLines: isSubtitleWrapped ? null : 1,
                      overflow: isSubtitleWrapped ? null : TextOverflow.ellipsis,
                      style: context.text.note.copyWith(color: colors.muted),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (value != null) Text(value!, style: context.text.numeric(context.text.listTitleStrong)),
                if (stateText != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isReview) Padding(padding: const EdgeInsets.only(right: 4), child: Icon(LucideIcons.pencil, size: 12, color: stateColor)),
                      Text(stateText!, style: context.text.numeric(context.text.note).copyWith(color: stateColor)),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A sum with its name as a row of a block. With a press it opens the records the sum is made of.
class SumRow extends StatelessWidget {
  const SumRow({super.key, required this.label, required this.value, this.hint, this.onTap, this.isDanger = false});

  final String label;
  final String value;
  final String? hint;
  final VoidCallback? onTap;
  final bool isDanger;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Tap(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: PaperSize.row),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(label, style: context.text.value),
                  if (hint != null) Text(hint!, style: context.text.note.copyWith(color: colors.muted)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(value, style: context.text.numeric(context.text.value).copyWith(fontWeight: FontWeight.w500, color: isDanger ? colors.danger : colors.ink)),
            const SizedBox(width: 8),
            Icon(LucideIcons.chevronRight, size: 18, color: onTap == null ? Colors.transparent : colors.faint),
          ],
        ),
      ),
    );
  }
}

/// A row that leads to another screen: an icon, a name and an arrow.
class LinkRow extends StatelessWidget {
  const LinkRow({super.key, required this.label, required this.onTap, this.icon, this.trailingText});

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final String? trailingText;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Tap(
      onTap: onTap,
      child: SizedBox(
        height: PaperSize.row,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              if (icon != null) Padding(padding: const EdgeInsets.only(right: 12), child: Icon(icon, size: 20, color: colors.muted)),
              Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.value)),
              if (trailingText != null) Padding(padding: const EdgeInsets.only(right: 8), child: Text(trailingText!, style: context.text.label.copyWith(color: colors.muted))),
              Icon(LucideIcons.chevronRight, size: 18, color: colors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

/// The small title over a list inside a card, with an optional "Add" on the right.
class SectionHead extends StatelessWidget {
  const SectionHead({super.key, required this.title, this.onAdd, this.addLabel, this.trailing});

  final String title;
  final VoidCallback? onAdd;
  final String? addLabel;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 40),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
        child: Row(
          children: [
            Expanded(child: Text(title, style: context.text.caption.copyWith(color: context.colors.muted))),
            ?trailing,
            if (onAdd != null) SmallButton(label: addLabel ?? context.texts.commonAdd, onPressed: onAdd, icon: LucideIcons.plus),
          ],
        ),
      ),
    );
  }
}

/// An empty list: one gray line in place of the rows.
class EmptyLine extends StatelessWidget {
  const EmptyLine({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
      child: Text(text, style: context.text.label.copyWith(color: context.colors.muted)),
    );
  }
}

/// The first run of a section: a title, one sentence and one main button.
class FirstRunBlock extends StatelessWidget {
  const FirstRunBlock({super.key, required this.title, required this.text, required this.actionLabel, required this.onAction});

  final String title;
  final String text;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return PaperBlock(
      padding: const EdgeInsets.all(16),
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: context.text.screenTitle),
            const SizedBox(height: 4),
            Text(text, style: context.text.label.copyWith(color: context.colors.muted)),
            const SizedBox(height: 16),
            PrimaryButton(label: actionLabel, onPressed: onAction),
          ],
        ),
      ],
    );
  }
}

enum CellState { empty, filled, review, unconfirmed, confirmedUnpaid, future }

/// One cell of a week row, 44 by 44: hours as '2:50', trips as a number, or a timesheet mark.
class WeekCell extends StatelessWidget {
  const WeekCell({super.key, this.text, this.icon, this.content, this.state = CellState.empty, this.hasBonus = false, this.onTap, this.label});

  final String? text;
  final IconData? icon;

  /// Replaces the text and the icon when a cell holds more than one line.
  final Widget? content;
  final CellState state;
  final bool hasBonus;
  final VoidCallback? onTap;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(PaperSize.fieldRadius);
    final background = switch (state) {
      CellState.filled => colors.fill,
      CellState.review => colors.reviewBg,
      _ => null,
    };
    final frame = switch (state) {
      CellState.empty => colors.line,
      CellState.filled => colors.fill,
      CellState.review => colors.reviewLine,
      CellState.confirmedUnpaid => colors.ink,
      CellState.unconfirmed || CellState.future => null,
    };
    final foreground = switch (state) {
      CellState.review => colors.reviewInk,
      CellState.unconfirmed || CellState.future => colors.muted,
      _ => colors.ink,
    };
    final inner = Stack(
      children: [
        Center(
          child: content != null
              ? IconTheme.merge(data: IconThemeData(color: foreground), child: DefaultTextStyle.merge(style: TextStyle(color: foreground), child: content!))
              : icon != null
              ? Icon(icon, size: 18, color: foreground)
              : Text(text ?? '', maxLines: 1, style: context.text.numeric(context.text.note).copyWith(color: foreground)),
        ),
        if (hasBonus) Positioned(top: 1, right: 4, child: Text('+', style: context.text.caption.copyWith(color: colors.ink, fontWeight: FontWeight.w600))),
      ],
    );
    return Tap(
      onTap: onTap,
      label: label,
      radius: PaperSize.fieldRadius,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(1.5),
          child: CustomPaint(
            foregroundPainter: state == CellState.unconfirmed ? _DashedFrame(color: colors.muted, radius: PaperSize.fieldRadius) : null,
            child: Container(
              width: PaperSize.dayCell - 3,
              height: PaperSize.dayCell - 3,
              decoration: BoxDecoration(color: background, borderRadius: radius, border: frame == null ? null : Border.all(color: frame)),
              child: inner,
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedFrame extends CustomPainter {
  const _DashedFrame({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final outline = Path()..addRRect(RRect.fromRectAndRadius((Offset.zero & size).deflate(0.5), Radius.circular(radius)));
    const dash = 3.0;
    for (final metric in outline.computeMetrics()) {
      for (var distance = 0.0; distance < metric.length; distance += dash * 2) {
        canvas.drawPath(metric.extractPath(distance, distance + dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedFrame oldDelegate) => oldDelegate.color != color || oldDelegate.radius != radius;
}

/// A name over its own row of seven cells, the week total on the right. No sideways scroll.
class WeekRow extends StatelessWidget {
  const WeekRow({super.key, required this.title, required this.cells, this.total, this.subtitle, this.onTitleTap});

  final String title;
  final String? subtitle;
  final String? total;
  final List<Widget> cells;
  final VoidCallback? onTitleTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTitleTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        text: title,
                        style: context.text.listTitleStrong,
                        children: [if (subtitle != null) TextSpan(text: '  $subtitle', style: context.text.note.copyWith(color: colors.muted))],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (total != null) Text(total!, style: context.text.numeric(context.text.listTitleStrong)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 2),
          Row(children: [for (final cell in cells) Expanded(child: cell)]),
        ],
      ),
    );
  }
}

/// The fields of a card for reading: only the filled ones; the empty ones are named in one row that leads to the form.
class CardFields extends StatelessWidget {
  const CardFields({super.key, required this.rows, required this.onFill, this.onOpen = const {}});

  final List<({String label, String? value, bool isQuiet})> rows;
  final VoidCallback onFill;

  /// Rows that lead to another card, by their label.
  final Map<String, VoidCallback> onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    final filledRows = rows.where((row) => row.value != null && row.value!.isNotEmpty).toList();
    final missingLabels = <String>[];
    for (final row in rows) {
      if ((row.value == null || row.value!.isEmpty) && !row.isQuiet) {
        missingLabels.add(missingLabels.isEmpty ? row.label : row.label.toLowerCase());
      }
    }
    if (filledRows.isEmpty && missingLabels.isEmpty) {
      return const SizedBox.shrink();
    }
    return PaperBlock(
      children: [
        for (final row in filledRows)
          _LinkedRow(
            onTap: onOpen[row.label],
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: PaperSize.row),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    SizedBox(width: PaperSize.labelWidth, child: Text(row.label, style: context.text.label.copyWith(color: colors.muted))),
                    const SizedBox(width: 8),
                    Expanded(child: Text(row.value!, style: context.text.value)),
                    if (onOpen.containsKey(row.label)) Icon(LucideIcons.chevronRight, size: 18, color: colors.faint),
                  ],
                ),
              ),
            ),
          ),
        if (missingLabels.isNotEmpty)
          Tap(
            onTap: onFill,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: PaperSize.row),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    Expanded(child: Text(texts.appCardFieldsMissing(missingLabels.join(', ')), style: context.text.label.copyWith(color: colors.muted))),
                    const SizedBox(width: 12),
                    Text(texts.appCardFieldsFill, style: context.text.label.copyWith(decoration: TextDecoration.underline, decorationColor: colors.line)),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// A plain row is not a button for a screen reader; only a row with a link is.
class _LinkedRow extends StatelessWidget {
  const _LinkedRow({required this.onTap, required this.child});

  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => onTap == null ? child : Tap(onTap: onTap, minSize: 0, child: child);
}

/// Four numbers of a period in two rows of two: the name above, the value under it.
class NumberGrid extends StatelessWidget {
  const NumberGrid({super.key, required this.cells});

  final List<({String label, String value})> cells;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Widget cell(({String label, String value}) content) {
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(content.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.note.copyWith(color: colors.muted)),
              Text(content.value, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.numeric(context.text.listTitleStrong)),
            ],
          ),
        ),
      );
    }

    return PaperBlock(
      children: [
        for (var first = 0; first + 1 < cells.length; first += 2)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [cell(cells[first]), Container(width: 1, color: colors.line), cell(cells[first + 1])],
            ),
          ),
      ],
    );
  }
}
