import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/paper.dart';

/// The cabinet frame on a phone: the current section and the bottom bar of five items.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final colors = context.colors;
    final items = [
      (icon: LucideIcons.house, label: texts.layoutAppHome),
      (icon: LucideIcons.calendarDays, label: texts.layoutAppWork),
      (icon: LucideIcons.receipt, label: texts.layoutAppExpenses),
      (icon: LucideIcons.wallet, label: texts.layoutAppMoney),
      (icon: LucideIcons.ellipsis, label: texts.layoutAppMore),
    ];
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(color: colors.card, border: Border(top: BorderSide(color: colors.line))),
        padding: EdgeInsets.only(bottom: MediaQuery.viewPaddingOf(context).bottom),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: PaperSize.contentWidth),
            child: SizedBox(
              height: PaperSize.bottomBar,
              child: Row(
                children: [
                  for (final (index, item) in items.indexed)
                    Expanded(
                      child: Semantics(
                        button: true,
                        selected: index == navigationShell.currentIndex,
                        child: InkWell(
                          // A second press on the current section returns to its first screen.
                          onTap: () => navigationShell.goBranch(index, initialLocation: index == navigationShell.currentIndex),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(item.icon, size: 22, color: index == navigationShell.currentIndex ? colors.ink : colors.muted),
                              const SizedBox(height: 2),
                              Text(
                                item.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: index == navigationShell.currentIndex
                                    ? context.text.tabSelected.copyWith(color: colors.ink)
                                    : context.text.tab.copyWith(color: colors.muted),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
