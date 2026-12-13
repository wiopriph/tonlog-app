import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/account.dart';
import '../../data/settings.dart';
import '../../l10n/l10n.dart';
import '../../logic/errors.dart';
import '../../logic/settings.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';

/// Opens the screen above everything else: it is reached from the settings and from the company setup.
void openDeleteAccount(BuildContext context) {
  Navigator.of(context, rootNavigator: true).push(MaterialPageRoute<void>(builder: (_) => const DeleteAccountScreen()));
}

/// Deleting the account. A manager only leaves; the only owner deletes the company too and types its name to confirm.
class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  ConsumerState<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  final _companyName = TextEditingController();
  late final Account? _account = ref.read(accountProvider).value;
  bool _isLoading = false;
  bool _hasFailed = false;
  bool _hasOtherMembers = false;
  bool _hasNameProblem = false;
  bool _isDeleting = false;

  bool get _isOwner => _account?.isOwner ?? false;

  @override
  void initState() {
    super.initState();
    if (_isOwner) {
      _isLoading = true;
      _loadMembers();
    }
  }

  @override
  void dispose() {
    _companyName.dispose();
    super.dispose();
  }

  Future<void> _loadMembers() async {
    final account = _account;
    final companyId = account?.company?.id;
    if (account == null || companyId == null) {
      return;
    }
    setState(() {
      _isLoading = true;
      _hasFailed = false;
    });
    try {
      final members = await ref.read(settingsDataProvider).members(companyId);
      if (mounted) {
        setState(() {
          _hasOtherMembers = hasOtherMembers(members, account.userId);
          _isLoading = false;
        });
      }
    } on Object {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _hasFailed = true;
        });
      }
    }
  }

  Future<bool> _confirm() async {
    final texts = context.texts;
    final isConfirmed = await showPaperSheet<bool>(
      context,
      title: texts.deleteAccountConfirmTitle,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(12, 0, 12, 12 + MediaQuery.viewPaddingOf(sheetContext).bottom),
        child: Row(
          children: [
            Expanded(child: SecondaryButton(label: texts.commonCancel, onPressed: () => Navigator.of(sheetContext).pop(false))),
            const SizedBox(width: 8),
            Expanded(child: DangerButton(label: texts.commonDelete, onPressed: () => Navigator.of(sheetContext).pop(true))),
          ],
        ),
      ),
    );
    return isConfirmed == true;
  }

  Future<void> _delete() async {
    if (_isDeleting) {
      return;
    }
    final texts = context.texts;
    final companyName = _account?.company?.name ?? '';
    FocusScope.of(context).unfocus();
    if (_isOwner) {
      final isSameName = isSameCompanyName(_companyName.text, companyName);
      setState(() => _hasNameProblem = !isSameName);
      if (!isSameName) {
        return;
      }
    }
    if (!await _confirm() || !mounted) {
      return;
    }
    setState(() => _isDeleting = true);
    try {
      await ref.read(settingsDataProvider).deleteAccount(companyName: _isOwner ? _companyName.text : '');
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      final code = error is SiteException ? error.code : null;
      setState(() {
        _isDeleting = false;
        _hasOtherMembers = _hasOtherMembers || code == 'company_has_members';
        _hasNameProblem = code == 'company_name_mismatch';
      });
      if (code != 'company_has_members' && code != 'company_name_mismatch') {
        showPaperMessage(context, errorText(texts, error), isError: true);
      }
      return;
    }
    if (!mounted) {
      return;
    }
    showPaperMessage(context, texts.deleteAccountDoneToast);
    Navigator.of(context, rootNavigator: true).popUntil((route) => route.isFirst);
    await ref.read(accountProvider.notifier).forgetSession();
  }

  Widget _text(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
      child: Text(text, style: context.text.label.copyWith(color: context.colors.muted)),
    );
  }

  List<Widget> _body(AppLocalizations texts) {
    final company = _account?.company;
    if (_hasFailed) {
      return [LoadFailed(onRetry: _loadMembers)];
    }
    if (_isLoading) {
      return [const SkeletonRows()];
    }
    if (company == null) {
      return [_text(texts.deleteAccountPlainText)];
    }
    if (!_isOwner) {
      return [_text(texts.deleteAccountManagerText)];
    }
    if (_hasOtherMembers) {
      return [
        _text(texts.deleteAccountMembersText),
        SecondaryButton(
          label: texts.menuMembers,
          onPressed: () {
            Navigator.of(context, rootNavigator: true).popUntil((route) => route.isFirst);
            context.go('/more/members');
          },
        ),
      ];
    }
    return [
      _text(texts.deleteAccountOwnerText(company.name)),
      PaperBlock(
        children: [
          FieldRow(
            label: texts.deleteAccountNameLabel,
            isStacked: true,
            error: _hasNameProblem ? texts.deleteAccountNameMismatch : null,
            child: PlainField(
              controller: _companyName,
              placeholder: company.name,
              textCapitalization: TextCapitalization.none,
              onChanged: (_) {
                if (_hasNameProblem) {
                  setState(() => _hasNameProblem = false);
                }
              },
            ),
          ),
        ],
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final canDelete = !_isLoading && !_hasFailed && !(_isOwner && _hasOtherMembers);
    return Scaffold(
      body: PaperPage(
        bottomSpace: 24,
        children: [
          PaperTopBar(title: texts.deleteAccountTitle, onBack: () => Navigator.of(context).pop()),
          ..._body(texts),
        ],
      ),
      bottomNavigationBar: canDelete
          ? KeyboardActionBar(children: [DangerButton(label: texts.deleteAccountTitle, onPressed: _delete, isLoading: _isDeleting)])
          : null,
    );
  }
}
