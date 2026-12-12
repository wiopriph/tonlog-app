import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/locale.dart';
import '../../l10n/l10n.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';

/// The frame of the sign-in screens: the logo, one white card and the language switch.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: PaperSize.pagePadding, vertical: 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 384),
              child: Column(
                children: [
                  const BrandLogo(),
                  const SizedBox(height: 32),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: colors.card,
                      border: Border.all(color: colors.line),
                      borderRadius: BorderRadius.circular(PaperSize.blockRadius),
                    ),
                    child: AutofillGroup(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children)),
                  ),
                  const SizedBox(height: 16),
                  const LocaleSwitch(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The yellow "T" mark and the word "tonlog." as on the site.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 30});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final wordStyle = TextStyle(fontSize: size, height: 1, fontWeight: FontWeight.w800, letterSpacing: -size * 0.05, color: colors.ink);
    return Semantics(
      label: 'Tonlog',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomPaint(size: Size.square(size * 0.92), painter: _MarkPainter(background: colors.brandYellow, letter: colors.ink)),
          SizedBox(width: size * 0.28),
          Text.rich(TextSpan(text: 'tonlog', style: wordStyle, children: [TextSpan(text: '.', style: TextStyle(color: colors.brandDot))])),
        ],
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter({required this.background, required this.letter});

  final Color background;
  final Color letter;

  @override
  void paint(Canvas canvas, Size size) {
    // The mark is drawn on a 48 by 48 grid, as public/favicon.svg of the site.
    canvas.scale(size.width / 48);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, 48, 48), const Radius.circular(12)), Paint()..color = background);
    final shape = Path()
      ..moveTo(11, 12)
      ..lineTo(37, 12)
      ..lineTo(37, 19)
      ..lineTo(27, 19)
      ..lineTo(27, 37)
      ..lineTo(20, 37)
      ..lineTo(20, 19)
      ..lineTo(11, 19)
      ..close();
    canvas.drawPath(shape, Paint()..color = letter);
  }

  @override
  bool shouldRepaint(_MarkPainter oldDelegate) => oldDelegate.background != background || oldDelegate.letter != letter;
}

/// The language of the interface; the choice is kept on the device until sign-in.
class LocaleSwitch extends ConsumerWidget {
  const LocaleSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final current = ref.watch(localeProvider).languageCode;
    return Tap(
      radius: PaperSize.fieldRadius,
      onTap: () async {
        final result = await showPicker(
          context,
          title: context.texts.settingsLanguage,
          value: current,
          items: [for (final code in supportedLocaleCodes) PickerItem(value: code, label: localeNames[code]!)],
        );
        final chosen = result?.value;
        if (chosen != null) {
          await ref.read(localeProvider.notifier).choose(chosen);
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(LucideIcons.languages, size: 18, color: colors.muted),
            const SizedBox(width: 8),
            Text(localeNames[current]!, style: context.text.label),
            const SizedBox(width: 4),
            Icon(LucideIcons.chevronDown, size: 16, color: colors.muted),
          ],
        ),
      ),
    );
  }
}

/// The heading of a sign-in card.
class AuthTitle extends StatelessWidget {
  const AuthTitle({super.key, required this.title, this.text});

  final String title;
  final String? text;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: context.text.periodTotal),
        if (text != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(text!, style: context.text.label.copyWith(color: context.colors.muted, height: 1.6))),
      ],
    );
  }
}
