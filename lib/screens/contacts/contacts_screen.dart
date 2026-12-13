import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/changes.dart';
import '../../data/expenses.dart';
import '../../data/payments.dart';
import '../../l10n/l10n.dart';
import '../../logic/expenses.dart';
import '../../logic/payments.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';

enum _ContactFilter { all, clients, suppliers }

/// Clients, shops and workshops in one list, with the search and the choice of clients or suppliers.
class ContactsScreen extends ConsumerStatefulWidget {
  const ContactsScreen({super.key});

  @override
  ConsumerState<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends ConsumerState<ContactsScreen> {
  final _search = TextEditingController();
  List<Contact>? _contacts;
  Set<String> _supplierIds = const {};
  Set<String> _clientIds = const {};
  _ContactFilter _filter = _ContactFilter.all;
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
      final (contacts, roles) = await (ref.read(expensesDataProvider).contacts(), ref.read(paymentsDataProvider).contactRoles()).wait;
      if (mounted) {
        setState(() {
          _contacts = contacts;
          _supplierIds = roles.suppliers;
          _clientIds = roles.clients;
          _hasFailed = false;
        });
      }
    } on Object {
      if (mounted) {
        setState(() => _hasFailed = _contacts == null);
      }
    }
  }

  Future<void> _add() async {
    final saved = await context.push<Contact>('/more/contacts/new');
    if (saved != null && mounted) {
      context.push('/more/contacts/${saved.id}');
    }
  }

  bool _isVisible(Contact contact) {
    if (contact.isArchived != _isArchiveShown) {
      return false;
    }
    if (_filter == _ContactFilter.suppliers && !_supplierIds.contains(contact.id)) {
      return false;
    }
    if (_filter == _ContactFilter.clients && !_clientIds.contains(contact.id)) {
      return false;
    }
    return matchesContactSearch(contact, _search.text);
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final colors = context.colors;
    final contacts = _contacts;
    ref.listen(dataChangesProvider, (_, _) => _load());
    final archivedCount = contacts?.where((contact) => contact.isArchived).length ?? 0;
    final visibleContacts = [
      for (final contact in contacts ?? const <Contact>[])
        if (_isVisible(contact)) contact,
    ];
    return PaperPage(
      onRefresh: _load,
      bottomSpace: 24,
      children: [
        PaperTopBar(
          title: texts.contactsIndexTitle,
          onBack: () => context.go('/more'),
          trailing: SmallButton(label: texts.commonAdd, icon: LucideIcons.plus, onPressed: _add),
        ),
        if (_hasFailed)
          LoadFailed(onRetry: _load)
        else if (contacts == null)
          const SkeletonRows()
        else if (contacts.isEmpty)
          PaperBlock(
            padding: const EdgeInsets.all(12),
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(texts.contactsIndexEmptyTitle, style: context.text.value.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(texts.contactsIndexEmptyText, style: context.text.label.copyWith(color: colors.muted)),
                ],
              ),
            ],
          )
        else ...[
          SearchField(controller: _search, placeholder: texts.contactsIndexSearchPlaceholder, onChanged: (_) => setState(() {})),
          const SizedBox(height: PaperSize.blockGap),
          Segmented<_ContactFilter>(
            items: {
              _ContactFilter.all: texts.commonAll,
              _ContactFilter.clients: texts.contactsIndexClients,
              _ContactFilter.suppliers: texts.contactsIndexSuppliers,
            },
            value: _filter,
            isFull: true,
            onChanged: (filter) => setState(() => _filter = filter),
          ),
          const SizedBox(height: PaperSize.blockGap),
          if (visibleContacts.isNotEmpty)
            PaperBlock(
              children: [
                for (final contact in visibleContacts)
                  Builder(
                    builder: (context) {
                      final summary = [contact.contactName, contact.phone].where((part) => part.isNotEmpty).join(' · ');
                      return Tap(
                        onTap: () => context.push('/more/contacts/${contact.id}'),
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
                                    Text(contact.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.listTitleStrong),
                                    if (summary.isNotEmpty)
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
            EmptyLine(text: texts.contactsIndexNothingFound),
          if (archivedCount > 0 || _isArchiveShown)
            Align(
              alignment: Alignment.centerLeft,
              child: LinkText(
                label: _isArchiveShown ? texts.contactsIndexShowActive : texts.contactsIndexShowArchived('$archivedCount'),
                onTap: () => setState(() => _isArchiveShown = !_isArchiveShown),
              ),
            ),
        ],
      ],
    );
  }
}
