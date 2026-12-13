import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/account.dart';
import '../../data/money.dart';
import '../../data/payments.dart';
import '../../l10n/l10n.dart';
import '../../logic/errors.dart';
import '../../logic/expenses.dart';
import '../../logic/money.dart';
import '../../logic/payments.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';

/// The form of a contact: a new one, or an existing one with the archive row at the end. Closes with the saved contact.
class ContactFormScreen extends ConsumerStatefulWidget {
  const ContactFormScreen({super.key, this.contact});

  final Contact? contact;

  @override
  ConsumerState<ContactFormScreen> createState() => _ContactFormScreenState();
}

class _ContactFormScreenState extends ConsumerState<ContactFormScreen> {
  late final _name = TextEditingController(text: widget.contact?.name ?? '');
  late final _contactName = TextEditingController(text: widget.contact?.contactName ?? '');
  late final _phone = TextEditingController(text: widget.contact?.phone ?? '');
  late final _notes = TextEditingController(text: widget.contact?.notes ?? '');
  // Zero is shown as an empty field: most contacts have no old debts.
  late final _openingReceivable = TextEditingController(text: _openingText(widget.contact?.openingReceivableMinor));
  late final _openingPayable = TextEditingController(text: _openingText(widget.contact?.openingPayableMinor));
  late final _openingNote = TextEditingController(text: widget.contact?.openingNote ?? '');
  Map<ContactField, ContactProblem> _problems = const {};
  bool _isSaving = false;
  bool _isArchiving = false;

  int get _minorUnit => ref.read(accountProvider).value?.company?.currencyMinorUnit ?? 2;

  String _openingText(int? amountMinor) => signedAmountInputText(amountMinor == 0 ? null : amountMinor, _minorUnit);

  @override
  void dispose() {
    for (final controller in [_name, _contactName, _phone, _notes, _openingReceivable, _openingPayable, _openingNote]) {
      controller.dispose();
    }
    super.dispose();
  }

  String? _problemText(AppLocalizations texts, ContactField field) {
    return switch (_problems[field]) {
      ContactProblem.required => texts.validationRequired,
      ContactProblem.tooLong => texts.validationTooLong,
      ContactProblem.signedAmount => texts.validationSignedAmount,
      null => null,
    };
  }

  Future<void> _save() async {
    final texts = context.texts;
    FocusScope.of(context).unfocus();
    final problems = contactProblems(
      name: _name.text,
      openingReceivableText: _openingReceivable.text,
      openingPayableText: _openingPayable.text,
      minorUnit: _minorUnit,
    );
    setState(() => _problems = problems);
    if (problems.isNotEmpty || _isSaving) {
      return;
    }
    setState(() => _isSaving = true);
    try {
      final saved = await ref.read(paymentsDataProvider).saveContact({
        'name': _name.text,
        'contact_name': _contactName.text,
        'phone': _phone.text,
        'notes': _notes.text,
        'opening_receivable_minor': openingAmount(_openingReceivable.text, _minorUnit) ?? 0,
        'opening_payable_minor': openingAmount(_openingPayable.text, _minorUnit) ?? 0,
        'opening_note': _openingNote.text,
      }, id: widget.contact?.id);
      if (!mounted) {
        return;
      }
      showPaperMessage(context, texts.commonSaved);
      Navigator.of(context).pop(saved);
    } on Object catch (error) {
      if (mounted) {
        setState(() => _isSaving = false);
        showPaperMessage(context, errorText(texts, error), isError: true);
      }
    }
  }

  Future<void> _setArchived(bool shouldArchive) async {
    final contact = widget.contact;
    if (contact == null || _isArchiving) {
      return;
    }
    final texts = context.texts;
    setState(() => _isArchiving = true);
    try {
      final saved = await ref.read(paymentsDataProvider).setContactArchived(contact.id, shouldArchive: shouldArchive);
      if (!mounted) {
        return;
      }
      showPaperMessage(context, texts.commonSaved);
      Navigator.of(context).pop(saved);
    } on Object catch (error) {
      if (mounted) {
        setState(() => _isArchiving = false);
        showPaperMessage(context, errorText(texts, error), isError: true);
      }
    }
  }

  Widget _openingField(TextEditingController controller, String currencyCode) {
    return Row(
      children: [
        // The minus of an advance is not on every number keyboard, so the keyboard is the full one.
        Expanded(child: PlainField(controller: controller, placeholder: '0', keyboardType: TextInputType.text, textCapitalization: TextCapitalization.none)),
        const SizedBox(width: 8),
        Text(currencyCode, style: context.text.label.copyWith(color: context.colors.muted)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final colors = context.colors;
    final money = moneyOf(context, ref);
    final contact = widget.contact;
    final isArchived = contact?.isArchived ?? false;
    return Scaffold(
      body: PaperPage(
        bottomSpace: 24,
        children: [
          PaperTopBar(title: contact == null ? texts.contactsNewTitle : texts.contactsIdEditTitle, onBack: () => Navigator.of(context).pop()),
          PaperBlock(
            children: [
              FieldRow(
                label: texts.contactFormName,
                error: _problemText(texts, ContactField.name),
                child: PlainField(controller: _name, maxLength: 120, placeholder: texts.contactFormNameHelp),
              ),
              FieldRow(
                label: texts.contactFormContactName,
                child: PlainField(controller: _contactName, maxLength: 120, textCapitalization: TextCapitalization.words),
              ),
              FieldRow(
                label: texts.contactFormPhone,
                child: PlainField(controller: _phone, maxLength: 40, keyboardType: TextInputType.phone),
              ),
              CollapseRow(
                label: texts.contactFormNotes,
                hasValue: _notes.text.isNotEmpty,
                child: PlainField(controller: _notes, maxLines: 6, maxLength: 2000),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 16, 4, 6),
            child: Text(texts.contactFormOpeningTitle, style: context.text.caption.copyWith(color: colors.muted)),
          ),
          PaperBlock(
            children: [
              FieldRow(
                label: texts.contactFormOpeningReceivable,
                error: _problemText(texts, ContactField.openingReceivable),
                child: _openingField(_openingReceivable, money.currencyCode),
              ),
              FieldRow(
                label: texts.contactFormOpeningPayable,
                error: _problemText(texts, ContactField.openingPayable),
                child: _openingField(_openingPayable, money.currencyCode),
              ),
              FieldRow(
                label: texts.contactFormOpeningNote,
                child: PlainField(controller: _openingNote, maxLength: 500),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
            child: Text(texts.contactFormOpeningHelp, style: context.text.note.copyWith(color: colors.muted)),
          ),
          if (contact != null) ...[
            const SizedBox(height: PaperSize.blockGap),
            Tap(
              onTap: _isArchiving ? null : () => _setArchived(!isArchived),
              child: SizedBox(
                height: PaperSize.row,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(isArchived ? LucideIcons.archiveRestore : LucideIcons.archive, size: 18, color: _isArchiving ? colors.faint : colors.ink),
                    const SizedBox(width: 8),
                    Text(isArchived ? texts.commonRestore : texts.commonArchive, style: context.text.value.copyWith(color: _isArchiving ? colors.faint : colors.ink)),
                  ],
                ),
              ),
            ),
            if (!isArchived)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(texts.contactsIdArchiveHelp, textAlign: TextAlign.center, style: context.text.note.copyWith(color: colors.muted)),
              ),
          ],
        ],
      ),
      bottomNavigationBar: KeyboardActionBar(children: [PrimaryButton(label: texts.commonSave, onPressed: _save, isLoading: _isSaving)]),
    );
  }
}
