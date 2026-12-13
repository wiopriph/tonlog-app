import 'dart:async';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/paper.dart';

/// A press area that is never smaller than 44 by 44, whatever is drawn inside.
class Tap extends StatelessWidget {
  const Tap({super.key, required this.onTap, required this.child, this.label, this.radius = 0, this.minSize = PaperSize.minTap});

  final VoidCallback? onTap;
  final Widget child;
  final String? label;
  final double radius;
  final double minSize;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(radius),
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: minSize, minHeight: minSize),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// A white block with a thin frame; rows inside are divided by a line. Blocks are never nested.
class PaperBlock extends StatelessWidget {
  const PaperBlock({super.key, required this.children, this.background, this.frame, this.padding});

  final List<Widget> children;
  final Color? background;
  final Color? frame;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final lineColor = frame ?? colors.line;
    final rows = <Widget>[];
    for (final child in children) {
      if (rows.isNotEmpty) {
        rows.add(Container(height: 1, color: lineColor));
      }
      rows.add(child);
    }
    return Container(
      clipBehavior: Clip.antiAlias,
      padding: padding,
      decoration: BoxDecoration(
        color: background ?? colors.card,
        border: Border.all(color: lineColor),
        borderRadius: BorderRadius.circular(PaperSize.blockRadius),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: rows),
    );
  }
}

/// The first row of a screen. A section shows a large title; an inner screen shows the back arrow and a smaller one.
class PaperTopBar extends StatelessWidget {
  const PaperTopBar({super.key, required this.title, this.onBack, this.trailing});

  final String title;
  final VoidCallback? onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final isInner = onBack != null;
    return SizedBox(
      height: PaperSize.row,
      child: Row(
        children: [
          if (isInner)
            Transform.translate(
              offset: const Offset(-12, 0),
              child: Tap(onTap: onBack, label: context.texts.commonBack, radius: 22, child: const Icon(LucideIcons.chevronLeft, size: 24)),
            ),
          Expanded(
            child: Transform.translate(
              offset: Offset(isInner ? -16 : 4, 0),
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: isInner ? context.text.screenTitle : context.text.sectionTitle,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// The column of a screen: page margins, the width of a phone column on a tablet.
class PaperPage extends StatelessWidget {
  const PaperPage({super.key, required this.children, this.onRefresh, this.bottomSpace = 96, this.controller});

  final List<Widget> children;
  final Future<void> Function()? onRefresh;
  final double bottomSpace;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final list = ListView(
      controller: controller,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(PaperSize.pagePadding, 4, PaperSize.pagePadding, bottomSpace),
      children: children,
    );
    return SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: PaperSize.contentWidth),
          child: onRefresh == null ? list : RefreshIndicator(onRefresh: onRefresh!, color: context.colors.ink, backgroundColor: context.colors.card, elevation: 0, child: list),
        ),
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, required this.onPressed, this.isLoading = false, this.icon});

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isEnabled = onPressed != null && !isLoading;
    return _ButtonShape(
      label: label,
      onPressed: isEnabled ? onPressed : null,
      background: onPressed == null ? colors.faint : colors.ink,
      foreground: colors.card,
      isLoading: isLoading,
      icon: icon,
    );
  }
}

class SecondaryButton extends StatelessWidget {
  const SecondaryButton({super.key, required this.label, required this.onPressed, this.isLoading = false, this.icon, this.leading});

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;

  /// A colored mark in place of the icon, such as the logo of a sign-in provider.
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return _ButtonShape(
      label: label,
      onPressed: isLoading ? null : onPressed,
      background: colors.card,
      foreground: onPressed == null ? colors.faint : colors.ink,
      frame: colors.line,
      isLoading: isLoading,
      icon: icon,
      leading: leading,
    );
  }
}

/// The button of an action that cannot be undone, such as a delete in a confirmation window.
class DangerButton extends StatelessWidget {
  const DangerButton({super.key, required this.label, required this.onPressed, this.isLoading = false});

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return _ButtonShape(label: label, onPressed: onPressed, background: colors.danger, foreground: colors.card, isLoading: isLoading);
  }
}

class _ButtonShape extends StatelessWidget {
  const _ButtonShape({
    required this.label,
    required this.onPressed,
    required this.background,
    required this.foreground,
    required this.isLoading,
    this.frame,
    this.icon,
    this.leading,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color background;
  final Color foreground;
  final Color? frame;
  final bool isLoading;
  final IconData? icon;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(PaperSize.blockRadius);
    return Semantics(
      button: true,
      enabled: onPressed != null,
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(borderRadius: radius, side: frame == null ? BorderSide.none : BorderSide(color: frame!)),
        child: InkWell(
          onTap: onPressed,
          borderRadius: radius,
          child: Container(
            height: PaperSize.row,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isLoading)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2, color: foreground)),
                  )
                else if (leading != null)
                  Padding(padding: const EdgeInsets.only(right: 8), child: leading)
                else if (icon != null)
                  Padding(padding: const EdgeInsets.only(right: 8), child: Icon(icon, size: 20, color: foreground)),
                Flexible(
                  child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.button.copyWith(color: foreground)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A small button inside a row: 36 high, white with a frame.
class SmallButton extends StatelessWidget {
  const SmallButton({super.key, required this.label, required this.onPressed, this.icon});

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(PaperSize.fieldRadius);
    return Tap(
      onTap: onPressed,
      radius: PaperSize.fieldRadius,
      child: Center(
        widthFactor: 1,
        child: Container(
          height: PaperSize.smallButton,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(color: colors.card, border: Border.all(color: colors.line), borderRadius: radius),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) Padding(padding: const EdgeInsets.only(right: 4), child: Icon(icon, size: 16)),
              Text(label, style: context.text.label.copyWith(color: onPressed == null ? colors.faint : colors.ink)),
            ],
          ),
        ),
      ),
    );
  }
}

/// A link: underlined text with a full press area.
class LinkText extends StatelessWidget {
  const LinkText({super.key, required this.label, required this.onTap, this.style, this.color});

  final String label;
  final VoidCallback? onTap;
  final TextStyle? style;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textColor = color ?? colors.ink;
    return Tap(
      onTap: onTap,
      radius: PaperSize.fieldRadius,
      child: Center(
        widthFactor: 1,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: (style ?? context.text.label).copyWith(color: textColor, decoration: TextDecoration.underline, decorationColor: textColor),
          ),
        ),
      ),
    );
  }
}

/// The round "+" at the bottom right of a section screen.
class AddButton extends StatelessWidget {
  const AddButton({super.key, required this.label, required this.onPressed, this.icon = LucideIcons.plus, this.isSecondary = false});

  final String label;
  final VoidCallback onPressed;
  final IconData icon;
  final bool isSecondary;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: isSecondary ? colors.card : colors.ink,
        shape: CircleBorder(side: isSecondary ? BorderSide(color: colors.line) : BorderSide.none),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox.square(
            dimension: PaperSize.addButton,
            child: Icon(icon, size: isSecondary ? 24 : 28, color: isSecondary ? colors.ink : colors.card),
          ),
        ),
      ),
    );
  }
}

/// The save bar of a form: stays at the bottom, above the keyboard, in place of the bottom menu.
class ActionBar extends StatelessWidget {
  const ActionBar({super.key, required this.children, this.top});

  final List<Widget> children;
  final Widget? top;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final buttons = <Widget>[];
    for (final child in children) {
      if (buttons.isNotEmpty) {
        buttons.add(const SizedBox(width: 8));
      }
      buttons.add(Expanded(child: child));
    }
    return Container(
      decoration: BoxDecoration(color: colors.paper, border: Border(top: BorderSide(color: colors.line))),
      padding: EdgeInsets.fromLTRB(12, 8, 12, 8 + MediaQuery.viewPaddingOf(context).bottom),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: PaperSize.contentWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (top != null) Padding(padding: const EdgeInsets.fromLTRB(4, 0, 4, 8), child: top),
              Row(children: buttons),
            ],
          ),
        ),
      ),
    );
  }
}

/// The save bar of a form screen: lifts with the keyboard so the buttons stay in reach.
class KeyboardActionBar extends StatelessWidget {
  const KeyboardActionBar({super.key, required this.children, this.top});

  final List<Widget> children;
  final Widget? top;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ActionBar(top: top, children: children),
    );
  }
}

/// A notice inside a screen: an error in red, anything else in ink on a quiet background.
class InlineNotice extends StatelessWidget {
  const InlineNotice({super.key, required this.text, this.isError = false});

  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isError ? colors.danger.withValues(alpha: 0.08) : colors.paper,
        border: Border.all(color: isError ? colors.danger.withValues(alpha: 0.35) : colors.line),
        borderRadius: BorderRadius.circular(PaperSize.fieldRadius),
      ),
      child: Text(text, style: context.text.label.copyWith(color: isError ? colors.danger : colors.ink)),
    );
  }
}

/// Gray bars in place of rows while data loads; no spinner over the whole screen.
class SkeletonRows extends StatelessWidget {
  const SkeletonRows({super.key, this.count = 3});

  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return PaperBlock(
      children: [
        for (var index = 0; index < count; index++)
          SizedBox(
            height: PaperSize.row,
            child: Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: index.isEven ? 0.6 : 0.42,
                child: Container(
                  height: 12,
                  margin: const EdgeInsets.only(left: 12),
                  decoration: BoxDecoration(color: colors.fill, borderRadius: BorderRadius.circular(4)),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// A load that failed: a clear message and a retry instead of an empty list.
class LoadFailed extends StatelessWidget {
  const LoadFailed({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return PaperBlock(
      padding: const EdgeInsets.all(12),
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.texts.appLoadFailed, style: context.text.label.copyWith(color: context.colors.danger)),
            const SizedBox(height: 12),
            SecondaryButton(label: context.texts.appRetry, onPressed: onRetry, icon: LucideIcons.rotateCcw),
          ],
        ),
      ],
    );
  }
}

/// A short message on top of the screen after a save or an error.
void showPaperMessage(BuildContext context, String text, {bool isError = false}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  final colors = context.colors;
  final style = context.text.label;
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (overlayContext) => Positioned(
      top: MediaQuery.viewPaddingOf(overlayContext).top + 8,
      left: 12,
      right: 12,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Material(
            color: colors.card,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(PaperSize.blockRadius),
              side: BorderSide(color: isError ? colors.danger : colors.ink),
            ),
            child: InkWell(
              onTap: () => entry.remove(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                child: Row(
                  children: [
                    Icon(isError ? LucideIcons.triangleAlert : LucideIcons.circleCheck, size: 18, color: isError ? colors.danger : colors.ink),
                    const SizedBox(width: 8),
                    Expanded(child: Text(text, style: style.copyWith(color: isError ? colors.danger : colors.ink))),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  overlay.insert(entry);
  Timer(Duration(seconds: isError ? 5 : 3), () {
    if (entry.mounted) {
      entry.remove();
    }
  });
}

/// A short window from the bottom for one task: a day of the timesheet, "what to add", a confirmation.
Future<Result?> showPaperSheet<Result>(BuildContext context, {required String title, required WidgetBuilder builder, bool isTall = false}) {
  return showModalBottomSheet<Result>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: PaperSize.contentWidth),
    builder: (sheetContext) {
      final content = Column(
        mainAxisSize: isTall ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: PaperSize.row,
            child: Row(
              children: [
                const SizedBox(width: 16),
                Expanded(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: sheetContext.text.screenTitle)),
                Tap(
                  onTap: () => Navigator.of(sheetContext).pop(),
                  label: sheetContext.texts.appPickerClose,
                  radius: 22,
                  child: const Icon(LucideIcons.x, size: 20),
                ),
                const SizedBox(width: 4),
              ],
            ),
          ),
          if (isTall) Expanded(child: builder(sheetContext)) else Flexible(child: builder(sheetContext)),
        ],
      );
      return Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheetContext).bottom),
        child: isTall ? FractionallySizedBox(heightFactor: 0.92, child: content) : content,
      );
    },
  );
}
