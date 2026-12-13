import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/account.dart';
import '../../data/settings.dart';
import '../../l10n/l10n.dart';
import '../../logic/dates.dart';
import '../../logic/errors.dart';
import '../../logic/formats.dart';
import '../../logic/settings.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';

/// Members of the company, for the owner only: the list, an invitation by email, sending it again and revoking access.
class MembersScreen extends ConsumerStatefulWidget {
  const MembersScreen({super.key});

  @override
  ConsumerState<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends ConsumerState<MembersScreen> {
  final _email = TextEditingController();
  List<Member> _members = const [];
  bool _hasLoaded = false;
  bool _hasFailed = false;
  bool _hasEmailProblem = false;
  bool _isInviting = false;
  String? _resendingId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final companyId = ref.read(accountProvider).value?.company?.id;
    if (companyId == null) {
      return;
    }
    try {
      final members = await ref.read(settingsDataProvider).members(companyId);
      if (mounted) {
        setState(() {
          _members = members;
          _hasLoaded = true;
          _hasFailed = false;
        });
      }
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      if (_hasLoaded) {
        showPaperMessage(context, errorText(context.texts, error), isError: true);
      } else {
        setState(() => _hasFailed = true);
      }
    }
  }

  Future<bool> _sendInvite(String email) async {
    final texts = context.texts;
    try {
      final outcome = await ref.read(settingsDataProvider).invite(email);
      if (mounted) {
        showPaperMessage(context, outcome == InviteOutcome.added ? texts.membersAddedToast(email) : texts.membersInvitedToast(email));
      }
      await _load();
      return true;
    } on Object catch (error) {
      if (mounted) {
        showPaperMessage(context, errorText(texts, error), isError: true);
      }
      return false;
    }
  }

  Future<void> _invite() async {
    if (_isInviting) {
      return;
    }
    FocusScope.of(context).unfocus();
    final email = inviteEmail(_email.text);
    setState(() => _hasEmailProblem = email == null);
    if (email == null) {
      return;
    }
    setState(() => _isInviting = true);
    final wasSent = await _sendInvite(email);
    if (mounted) {
      setState(() => _isInviting = false);
      if (wasSent) {
        _email.clear();
      }
    }
  }

  Future<void> _resend(Member member) async {
    final email = member.invitedEmail;
    if (email == null || _resendingId != null) {
      return;
    }
    setState(() => _resendingId = member.id);
    await _sendInvite(email);
    if (mounted) {
      setState(() => _resendingId = null);
    }
  }

  Future<void> _revoke(Member member) async {
    final texts = context.texts;
    final isConfirmed = await showPaperSheet<bool>(
      context,
      title: texts.membersRevokeTitle,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(12, 0, 12, 12 + MediaQuery.viewPaddingOf(sheetContext).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
              child: Text(texts.membersRevokeText(member.name), style: sheetContext.text.label.copyWith(color: sheetContext.colors.muted)),
            ),
            Row(
              children: [
                Expanded(child: SecondaryButton(label: texts.commonCancel, onPressed: () => Navigator.of(sheetContext).pop(false))),
                const SizedBox(width: 8),
                Expanded(child: DangerButton(label: texts.membersRevoke, onPressed: () => Navigator.of(sheetContext).pop(true))),
              ],
            ),
          ],
        ),
      ),
    );
    if (isConfirmed != true || !mounted) {
      return;
    }
    try {
      await ref.read(settingsDataProvider).revoke(member.id);
      if (mounted) {
        showPaperMessage(context, texts.membersRevokedToast);
      }
      await _load();
    } on Object catch (error) {
      if (mounted) {
        showPaperMessage(context, errorText(texts, error), isError: true);
      }
    }
  }

  String _stateText(AppLocalizations texts, Member member) {
    return switch (member.state) {
      MemberState.invited => texts.membersStatusInvited,
      MemberState.revoked => texts.membersStatusRevoked,
      MemberState.owner => texts.membersRoleOwner,
      MemberState.manager => texts.membersRoleManager,
    };
  }

  String _details(AppLocalizations texts, Member member) {
    final created = DateTime.tryParse(member.createdAt)?.toLocal();
    final since = created == null ? null : texts.membersSince(formatWorkDate(context.localeCode, toIsoDate(created), hasDay: true, month: MonthStyle.short, hasYear: true));
    return [?member.emailDetail, ?since].join(' · ');
  }

  Widget _memberRow(Member member, String? ownUserId) {
    final texts = context.texts;
    final colors = context.colors;
    final noteStyle = context.text.note.copyWith(color: colors.muted);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        text: member.name,
                        children: [
                          if (member.userId == ownUserId) TextSpan(text: ' (${texts.membersYou})', style: context.text.value.copyWith(color: colors.muted)),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.listTitleStrong,
                    ),
                    Text(_details(texts, member), style: noteStyle),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(_stateText(texts, member), style: noteStyle),
            ],
          ),
          if (member.canBeRevoked)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  if (member.canBeInvitedAgain) ...[
                    SmallButton(label: texts.membersResend, onPressed: _resendingId == null ? () => _resend(member) : null),
                    const SizedBox(width: 8),
                  ],
                  LinkText(label: texts.membersRevoke, color: colors.danger, onTap: () => _revoke(member)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final colors = context.colors;
    final ownUserId = ref.watch(accountProvider).value?.userId;
    return PaperPage(
      onRefresh: _load,
      bottomSpace: 24,
      children: [
        PaperTopBar(title: texts.membersTitle, onBack: () => context.go('/more')),
        if (_hasFailed)
          LoadFailed(onRetry: _load)
        else if (!_hasLoaded)
          const SkeletonRows()
        else ...[
          PaperBlock(children: [for (final member in _members) _memberRow(member, ownUserId)]),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 16, 4, 6),
            child: Text(texts.membersInviteTitle, style: context.text.caption.copyWith(color: colors.muted)),
          ),
          PaperBlock(
            children: [
              FieldRow(
                label: texts.commonEmail,
                error: _hasEmailProblem ? texts.validationEmail : null,
                child: PlainField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textCapitalization: TextCapitalization.none,
                  onChanged: (_) {
                    if (_hasEmailProblem) {
                      setState(() => _hasEmailProblem = inviteEmail(_email.text) == null);
                    }
                  },
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 8),
            child: Text(texts.membersInviteText, style: context.text.note.copyWith(color: colors.muted)),
          ),
          PrimaryButton(label: texts.membersInvite, icon: LucideIcons.send, onPressed: _invite, isLoading: _isInviting),
        ],
      ],
    );
  }
}
