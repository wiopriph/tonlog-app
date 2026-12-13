import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
import '../data/account.dart';
import '../l10n/l10n.dart';
import '../theme/paper.dart';
import '../widgets/paper.dart';

typedef _MenuLink = ({String section, String label, IconData icon});

// The same four groups as useAppMenu of the web cabinet.
List<List<_MenuLink>> _menuGroups(AppLocalizations texts, {required bool isOwner}) {
  return [
    [
      (section: 'orders', label: texts.menuOrders, icon: LucideIcons.clipboardList),
      (section: 'charges-week', label: texts.menuChargeWeek, icon: LucideIcons.receiptText),
      (section: 'charges', label: texts.menuCharges, icon: LucideIcons.list),
    ],
    [
      (section: 'payroll', label: texts.menuPayroll, icon: LucideIcons.calendarCheck),
      (section: 'debts', label: texts.menuDebts, icon: LucideIcons.scale),
    ],
    [
      (section: 'equipment', label: texts.menuEquipment, icon: LucideIcons.tractor),
      (section: 'employees', label: texts.menuEmployees, icon: LucideIcons.hardHat),
      (section: 'contacts', label: texts.menuContacts, icon: LucideIcons.contact),
    ],
    [
      if (isOwner) (section: 'members', label: texts.menuMembers, icon: LucideIcons.users),
      (section: 'settings', label: texts.menuSettings, icon: LucideIcons.settings),
      (section: 'guide', label: texts.menuGuide, icon: LucideIcons.bookOpen),
    ],
  ];
}

// Pages of the public site open in the browser of the system, in the language of the app.
void _openSitePage(BuildContext context, String path) {
  launchUrl(AppConfig.sitePage(path, context.localeCode), mode: LaunchMode.inAppBrowserView);
}

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = context.texts;
    final colors = context.colors;
    final account = ref.watch(accountProvider).value;
    final groups = _menuGroups(texts, isOwner: account?.isOwner ?? false);
    return PaperPage(
      bottomSpace: 24,
      children: [
        PaperTopBar(title: texts.moreTitle),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(account?.company?.name ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.screenTitle),
              Text(account?.email ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.note.copyWith(color: colors.muted)),
            ],
          ),
        ),
        for (final group in groups) ...[
          PaperBlock(
            children: [
              for (final link in group)
                LinkRow(
                  label: link.label,
                  icon: link.icon,
                  onTap: () {
                    switch (link.section) {
                      case 'guide':
                        _openSitePage(context, '/guide');
                      // Debts belong to the Money section, as in the web cabinet.
                      case 'debts':
                        context.go('/money/debts');
                      // An entry screen covers the bottom bar, so it is put on top of the menu.
                      case 'settings':
                        context.push('/more/settings');
                      default:
                        context.go('/more/${link.section}');
                    }
                  },
                ),
            ],
          ),
          const SizedBox(height: PaperSize.blockGap),
        ],
        PaperBlock(
          children: [
            LinkRow(label: texts.menuTerms, icon: LucideIcons.fileText, onTap: () => _openSitePage(context, '/terms')),
            LinkRow(label: texts.menuPrivacy, icon: LucideIcons.shieldCheck, onTap: () => _openSitePage(context, '/privacy')),
          ],
        ),
        const SizedBox(height: PaperSize.blockGap),
        if (kDebugMode) ...[
          PaperBlock(children: [LinkRow(label: 'Design showcase', icon: LucideIcons.lightbulb, onTap: () => context.push('/showcase'))]),
          const SizedBox(height: PaperSize.blockGap),
        ],
        SecondaryButton(label: texts.commonSignOut, icon: LucideIcons.logOut, onPressed: () => ref.read(accountProvider.notifier).signOut()),
      ],
    );
  }
}
