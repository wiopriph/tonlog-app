import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../logic/work_time.dart';
import '../theme/paper.dart';
import 'basics.dart';

/// One row of a form block: a short label on the left, the control after it.
/// A label too long for the left column, or a control of several lines, goes above the control.
class FieldRow extends StatelessWidget {
  const FieldRow({super.key, required this.label, required this.child, this.isStacked = false, this.error});

  final String label;
  final Widget child;
  final bool isStacked;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final hasError = error != null && error!.isNotEmpty;
    final errorLine = hasError ? Text(error!, style: context.text.note.copyWith(color: colors.danger)) : null;
    final Widget content;
    if (isStacked) {
      content = Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(label, style: context.text.note.copyWith(color: colors.muted)),
            const SizedBox(height: 4),
            child,
            if (errorLine != null) Padding(padding: const EdgeInsets.only(top: 4), child: errorLine),
          ],
        ),
      );
    } else {
      content = ConstrainedBox(
        constraints: const BoxConstraints(minHeight: PaperSize.row),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  SizedBox(
                    width: PaperSize.labelWidth,
                    child: Text(label, style: context.text.label.copyWith(color: colors.muted)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: child),
                ],
              ),
              if (errorLine != null) Padding(padding: const EdgeInsets.only(bottom: 4), child: errorLine),
            ],
          ),
        ),
      );
    }
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(border: hasError ? Border.all(color: colors.danger) : null),
      child: content,
    );
  }
}

/// A text control inside a field row: no frame of its own, the row is the frame.
class PlainField extends StatelessWidget {
  const PlainField({
    super.key,
    required this.controller,
    this.placeholder,
    this.keyboardType,
    this.maxLines = 1,
    this.isAmount = false,
    this.textCapitalization = TextCapitalization.sentences,
    this.onChanged,
    this.autofillHints,
    this.maxLength,
  });

  final TextEditingController controller;
  final String? placeholder;
  final TextInputType? keyboardType;
  final int? maxLines;
  final int? maxLength;
  final bool isAmount;
  final TextCapitalization textCapitalization;
  final ValueChanged<String>? onChanged;
  final Iterable<String>? autofillHints;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = isAmount ? context.text.formAmount : context.text.value;
    return TextField(
      controller: controller,
      onChanged: onChanged,
      keyboardType: keyboardType ?? (isAmount ? const TextInputType.numberWithOptions(decimal: true) : null),
      maxLines: maxLines,
      minLines: 1,
      textCapitalization: textCapitalization,
      autofillHints: autofillHints,
      inputFormatters: [if (maxLength != null) LengthLimitingTextInputFormatter(maxLength)],
      style: style.copyWith(color: colors.ink),
      decoration: InputDecoration(
        isCollapsed: true,
        border: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(vertical: 9),
        hintText: placeholder,
        hintStyle: style.copyWith(color: colors.faint),
      ),
    );
  }
}

/// A short framed field for a number inside a form row: hours, trips, liters.
class ShortField extends StatelessWidget {
  const ShortField({super.key, required this.controller, required this.label, this.maxLength, this.isDecimal = false, this.width = 64});

  final TextEditingController controller;
  final String label;
  final int? maxLength;
  final bool isDecimal;
  final double width;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    OutlineInputBorder frame(Color color) {
      return OutlineInputBorder(borderRadius: BorderRadius.circular(PaperSize.fieldRadius), borderSide: BorderSide(color: color));
    }

    return Semantics(
      label: label,
      child: SizedBox(
        width: width,
        height: 40,
        child: TextField(
          controller: controller,
          textAlign: TextAlign.center,
          keyboardType: isDecimal ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.number,
          inputFormatters: [
            if (!isDecimal) FilteringTextInputFormatter.digitsOnly,
            if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
          ],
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
}

/// A framed field of the sign-in screens: the label stands above it.
class FramedField extends StatelessWidget {
  const FramedField({
    super.key,
    required this.label,
    required this.controller,
    this.error,
    this.hint,
    this.isPassword = false,
    this.keyboardType,
    this.autofillHints,
    this.textInputAction,
    this.onSubmitted,
    this.textCapitalization = TextCapitalization.none,
  });

  final String label;
  final TextEditingController controller;
  final String? error;
  final String? hint;
  final bool isPassword;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final hasError = error != null && error!.isNotEmpty;
    OutlineInputBorder frame(Color color) {
      return OutlineInputBorder(borderRadius: BorderRadius.circular(PaperSize.fieldRadius), borderSide: BorderSide(color: color));
    }

    return FramedLabel(
      label: label,
      hint: hint,
      error: error,
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        autocorrect: !isPassword && keyboardType != TextInputType.emailAddress,
        enableSuggestions: !isPassword,
        keyboardType: keyboardType,
        autofillHints: autofillHints,
        textInputAction: textInputAction,
        onSubmitted: onSubmitted,
        textCapitalization: textCapitalization,
        style: context.text.value.copyWith(color: colors.ink),
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: colors.card,
          constraints: const BoxConstraints(minHeight: PaperSize.row),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
          enabledBorder: frame(hasError ? colors.danger : colors.line),
          focusedBorder: frame(hasError ? colors.danger : colors.ink),
        ),
      ),
    );
  }
}

/// The label, hint and error around a framed control of the sign-in screens.
class FramedLabel extends StatelessWidget {
  const FramedLabel({super.key, required this.label, required this.child, this.hint, this.error});

  final String label;
  final Widget child;
  final String? hint;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final hasError = error != null && error!.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: context.text.label.copyWith(fontWeight: FontWeight.w500))),
            if (hint != null) Text(hint!, style: context.text.note.copyWith(color: colors.muted)),
          ],
        ),
        const SizedBox(height: 4),
        child,
        if (hasError) Padding(padding: const EdgeInsets.only(top: 4), child: Text(error!, style: context.text.note.copyWith(color: colors.danger))),
      ],
    );
  }
}

/// Two or three options in one row; the chosen one is ink.
class Segmented<Value> extends StatelessWidget {
  const Segmented({super.key, required this.items, required this.value, required this.onChanged, this.isFull = false, this.isCompact = false});

  final Map<Value, String> items;
  final Value value;
  final ValueChanged<Value> onChanged;
  final bool isFull;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final options = <Widget>[];
    items.forEach((option, label) {
      final isChosen = option == value;
      final cell = Semantics(
        button: true,
        selected: isChosen,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onChanged(option),
          child: Container(
            height: 32,
            padding: EdgeInsets.symmetric(horizontal: isFull ? 4 : (isCompact ? 10 : 12)),
            alignment: Alignment.center,
            decoration: BoxDecoration(color: isChosen ? colors.ink : null, borderRadius: BorderRadius.circular(6)),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: (isCompact ? context.text.note : context.text.label).copyWith(color: isChosen ? colors.card : colors.muted),
            ),
          ),
        ),
      );
      options.add(isFull ? Expanded(child: cell) : cell);
    });
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: colors.card,
        border: Border.all(color: colors.line),
        borderRadius: BorderRadius.circular(PaperSize.fieldRadius),
      ),
      child: Row(mainAxisSize: isFull ? MainAxisSize.max : MainAxisSize.min, children: options),
    );
  }
}

/// A yes or no choice as a row of a form block: the text with a hint on the left, the switch on the right.
class SwitchRow extends StatelessWidget {
  const SwitchRow({super.key, required this.label, required this.isOn, required this.onChanged, this.hint});

  final String label;
  final String? hint;
  final bool isOn;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return _SwitchLine(label: label, hint: hint, isOn: isOn, onChanged: onChanged);
  }
}

/// The "To clarify" mark of a record: the only yellow control of a form.
class ReviewSwitch extends StatelessWidget {
  const ReviewSwitch({super.key, required this.hint, required this.isOn, required this.onChanged});

  final String hint;
  final bool isOn;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: isOn ? colors.reviewBg : colors.card,
        border: Border.all(color: isOn ? colors.reviewLine : colors.line),
        borderRadius: BorderRadius.circular(PaperSize.blockRadius),
      ),
      child: _SwitchLine(
        label: context.texts.commonNeedsReview,
        hint: hint,
        isOn: isOn,
        onChanged: onChanged,
        icon: LucideIcons.pencil,
        accent: isOn ? colors.reviewInk : colors.muted,
        trackOn: colors.review,
        thumbOn: colors.ink,
        minHeight: 56,
      ),
    );
  }
}

class _SwitchLine extends StatelessWidget {
  const _SwitchLine({
    required this.label,
    required this.isOn,
    required this.onChanged,
    this.hint,
    this.icon,
    this.accent,
    this.trackOn,
    this.thumbOn,
    this.minHeight = PaperSize.row,
  });

  final String label;
  final String? hint;
  final bool isOn;
  final ValueChanged<bool> onChanged;
  final IconData? icon;
  final Color? accent;
  final Color? trackOn;
  final Color? thumbOn;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Tap(
      onTap: () => onChanged(!isOn),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              if (icon != null) Padding(padding: const EdgeInsets.only(right: 8), child: Icon(icon, size: 18, color: accent)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(label, style: context.text.value),
                    if (hint != null) Text(hint!, style: context.text.note.copyWith(color: accent ?? colors.muted)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ExcludeSemantics(
                child: IgnorePointer(
                  child: Switch(
                    value: isOn,
                    onChanged: (_) {},
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    trackColor: trackOn == null ? null : WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.selected) ? trackOn : colors.line),
                    thumbColor: thumbOn == null ? null : WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.selected) ? thumbOn : colors.card),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A tick box of a list: ink when on. The row around it takes the press.
class CheckMark extends StatelessWidget {
  const CheckMark({super.key, required this.isOn});

  final bool isOn;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: isOn ? colors.ink : colors.card,
        border: Border.all(color: isOn ? colors.ink : colors.faint, width: 1.5),
        borderRadius: BorderRadius.circular(6),
      ),
      child: isOn ? Icon(LucideIcons.check, size: 16, color: colors.card) : null,
    );
  }
}

/// A rarely used field: one row that opens the control under it. A field that already has text starts open.
class CollapseRow extends StatefulWidget {
  const CollapseRow({super.key, required this.label, required this.child, this.hasValue = false});

  final String label;
  final Widget child;
  final bool hasValue;

  @override
  State<CollapseRow> createState() => _CollapseRowState();
}

class _CollapseRowState extends State<CollapseRow> {
  late bool _isOpen = widget.hasValue;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Tap(
          onTap: () => setState(() => _isOpen = !_isOpen),
          child: SizedBox(
            height: PaperSize.row,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(widget.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.label.copyWith(color: colors.muted)),
                  ),
                  Icon(_isOpen ? LucideIcons.chevronUp : LucideIcons.chevronDown, size: 18, color: colors.muted),
                ],
              ),
            ),
          ),
        ),
        if (_isOpen) Padding(padding: const EdgeInsets.fromLTRB(12, 0, 12, 8), child: widget.child),
      ],
    );
  }
}

/// A short framed field for a time. Typed digits become 'HH:MM' when the field loses focus;
/// anything unreadable stays for the form to flag.
class TimeField extends StatefulWidget {
  const TimeField({super.key, required this.controller, this.isEnd = false, this.placeholder, this.label});

  final TextEditingController controller;
  final bool isEnd;
  final String? placeholder;
  final String? label;

  @override
  State<TimeField> createState() => _TimeFieldState();
}

class _TimeFieldState extends State<TimeField> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_normalize);
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _normalize() {
    if (_focus.hasFocus) {
      return;
    }
    final parsed = parseTimeInput(widget.controller.text, isEnd: widget.isEnd);
    if (parsed != null) {
      widget.controller.text = parsed;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    OutlineInputBorder frame(Color color) {
      return OutlineInputBorder(borderRadius: BorderRadius.circular(PaperSize.fieldRadius), borderSide: BorderSide(color: color));
    }

    return Semantics(
      label: widget.label,
      child: SizedBox(
        width: 84,
        height: 40,
        child: TextField(
          controller: widget.controller,
          focusNode: _focus,
          textAlign: TextAlign.center,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [LengthLimitingTextInputFormatter(7)],
          style: context.text.numeric(context.text.value).copyWith(color: colors.ink),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: colors.paper,
            hintText: widget.placeholder,
            hintStyle: context.text.value.copyWith(color: colors.faint),
            contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 9),
            enabledBorder: frame(colors.line),
            focusedBorder: frame(colors.ink),
          ),
        ),
      ),
    );
  }
}

/// The search over a directory list: one white row above the list.
class SearchField extends StatelessWidget {
  const SearchField({super.key, required this.controller, required this.placeholder, this.onChanged, this.isOnPaper = false});

  final TextEditingController controller;
  final String placeholder;
  final ValueChanged<String>? onChanged;
  final bool isOnPaper;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    OutlineInputBorder frame(Color color) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(isOnPaper ? PaperSize.fieldRadius : PaperSize.blockRadius),
        borderSide: BorderSide(color: color),
      );
    }

    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      autocorrect: false,
      style: context.text.value.copyWith(color: colors.ink),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: isOnPaper ? colors.paper : colors.card,
        hintText: placeholder,
        hintStyle: context.text.value.copyWith(color: colors.faint),
        prefixIcon: isOnPaper ? null : Icon(LucideIcons.search, size: 18, color: colors.muted),
        prefixIconConstraints: const BoxConstraints(minWidth: 38, minHeight: 0),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        enabledBorder: frame(colors.line),
        focusedBorder: frame(colors.ink),
      ),
    );
  }
}
