import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:timezone/timezone.dart' as tz;

import '../data/account.dart';
import '../l10n/l10n.dart';
import '../logic/company_form.dart';
import '../logic/currencies.dart';
import '../logic/errors.dart';
import '../theme/paper.dart';
import '../widgets/paper.dart';
import 'auth/auth_scaffold.dart';
import 'settings/delete_account_screen.dart';

/// The first sign-in: the user creates the company that will hold all machines, work and money.
class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key});

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  final _name = TextEditingController();
  String _currencyCode = 'THB';
  String _timeZone = '';
  bool _isSubmitting = false;
  String _errorMessage = '';
  Map<String, FieldProblem> _problems = {};

  late final List<PickerItem> _timeZoneItems = [
    for (final zone in tz.timeZoneDatabase.locations.keys.toList()..sort()) PickerItem(value: zone, label: zone),
  ];

  @override
  void initState() {
    super.initState();
    _readDeviceTimeZone();
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _readDeviceTimeZone() async {
    var zone = 'UTC';
    try {
      zone = (await FlutterTimezone.getLocalTimezone()).identifier;
    } on Object {
      // The zone stays UTC and the user picks the right one from the list.
    }
    if (mounted && _timeZone.isEmpty) {
      setState(() => _timeZone = zone);
    }
  }

  Future<void> _submit() async {
    final texts = context.texts;
    final problems = validateCompanyForm(name: _name.text, currencyCode: _currencyCode, timeZone: _timeZone);
    setState(() {
      _problems = problems;
      _errorMessage = '';
    });
    if (problems.isNotEmpty) {
      return;
    }
    setState(() => _isSubmitting = true);
    Object? failure;
    try {
      await ref.read(supabaseProvider).rpc('create_company', params: {
        'p_name': _name.text.trim(),
        'p_currency_code': _currencyCode,
        'p_currency_minor_unit': findCurrency(_currencyCode)?.minorUnit ?? 2,
        'p_time_zone': _timeZone,
      });
    } on PostgrestException catch (error) {
      // A repeated submit finds the company already created; both cases continue into the app.
      if (error.message != 'already_has_company') {
        failure = error;
      }
    } on Object catch (error) {
      failure = error;
    }
    if (!mounted) {
      return;
    }
    if (failure != null) {
      setState(() {
        _isSubmitting = false;
        _errorMessage = errorText(texts, failure);
      });
      return;
    }
    await ref.read(accountProvider.notifier).reload();
  }

  String? _problemText(AppLocalizations texts, String field) {
    return switch (_problems[field]) {
      FieldProblem.required => texts.validationRequired,
      FieldProblem.tooLong => texts.validationTooLong,
      null => null,
    };
  }

  Widget _framedPicker({required String label, required String field, required Widget child}) {
    final colors = context.colors;
    final error = _problemText(context.texts, field);
    return FramedLabel(
      label: label,
      error: error,
      child: Container(
        height: PaperSize.row,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: colors.card,
          border: Border.all(color: error == null ? colors.line : colors.danger),
          borderRadius: BorderRadius.circular(PaperSize.fieldRadius),
        ),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    return AuthScaffold(
      children: [
        AuthTitle(title: texts.setupTitle, text: texts.setupText),
        const SizedBox(height: 20),
        if (_errorMessage.isNotEmpty) ...[InlineNotice(text: _errorMessage, isError: true), const SizedBox(height: 16)],
        FramedField(
          label: texts.companyFieldsName,
          controller: _name,
          error: _problemText(texts, 'name'),
          autofillHints: const [AutofillHints.organizationName],
          textCapitalization: TextCapitalization.words,
        ),
        const SizedBox(height: 16),
        _framedPicker(
          label: texts.companyFieldsCurrency,
          field: 'currencyCode',
          child: PickerField(
            title: texts.companyFieldsCurrency,
            items: [for (final currency in currencies) PickerItem(value: currency.code, label: currency.code)],
            value: _currencyCode,
            onChanged: (chosen) => setState(() => _currencyCode = chosen ?? _currencyCode),
          ),
        ),
        const SizedBox(height: 16),
        _framedPicker(
          label: texts.companyFieldsTimeZone,
          field: 'timeZone',
          child: PickerField(
            title: texts.companyFieldsTimeZone,
            items: _timeZoneItems,
            value: _timeZone.isEmpty ? null : _timeZone,
            onChanged: (chosen) => setState(() => _timeZone = chosen ?? _timeZone),
          ),
        ),
        const SizedBox(height: 16),
        PrimaryButton(label: texts.setupCreate, onPressed: _submit, isLoading: _isSubmitting),
        const SizedBox(height: 8),
        LinkText(label: texts.commonSignOut, onTap: () => ref.read(accountProvider.notifier).signOut()),
        LinkText(label: texts.deleteAccountTitle, color: context.colors.danger, onTap: () => openDeleteAccount(context)),
      ],
    );
  }
}
