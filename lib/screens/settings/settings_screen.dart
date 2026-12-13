import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../data/account.dart';
import '../../data/changes.dart';
import '../../data/locale.dart';
import '../../data/money.dart';
import '../../data/settings.dart';
import '../../l10n/l10n.dart';
import '../../logic/currencies.dart';
import '../../logic/errors.dart';
import '../../logic/formats.dart';
import '../../logic/money.dart';
import '../../logic/settings.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';
import 'delete_account_screen.dart';

/// One form and one save for the company, the start of tracking and the profile. A manager changes only the profile.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final Account? _account = ref.read(accountProvider).value;
  late final _name = TextEditingController(text: _account?.company?.name ?? '');
  late final _openingCash = TextEditingController(text: signedAmountInputText(_account?.company?.openingCashMinor, _minorUnit));
  late final _openingNote = TextEditingController(text: _account?.company?.openingCashNote ?? '');
  late final _displayName = TextEditingController(text: _account?.profile?.displayName ?? '');
  late String _currencyCode = _account?.company?.currencyCode ?? '';
  late String _timeZone = _account?.company?.timeZone ?? '';
  late String _startDate = _account?.company?.trackingStartOn ?? '';
  late String _locale = ref.read(localeProvider).languageCode;
  Map<String, SettingsProblem> _problems = const {};
  bool _isSaving = false;
  bool _isCurrencyLocked = false;
  bool _isTouched = false;

  late final List<PickerItem> _timeZoneItems = [
    for (final zone in tz.timeZoneDatabase.locations.keys.toList()..sort()) PickerItem(value: zone, label: zone),
  ];

  int get _minorUnit => ref.read(accountProvider).value?.company?.currencyMinorUnit ?? 2;

  bool get _isOwner => ref.read(accountProvider).value?.isOwner ?? false;

  @override
  void initState() {
    super.initState();
    _loadCurrencyLock();
    _loadFresh();
  }

  // The account may have been changed on another device; saving stale values would overwrite that.
  Future<void> _loadFresh() async {
    await ref.read(accountProvider.notifier).refresh();
    final account = ref.read(accountProvider).value;
    final company = account?.company;
    if (!mounted || _isTouched || _isSaving || company == null) {
      return;
    }
    setState(() {
      _name.text = company.name;
      _openingCash.text = signedAmountInputText(company.openingCashMinor, company.currencyMinorUnit);
      _openingNote.text = company.openingCashNote;
      _displayName.text = account?.profile?.displayName ?? '';
      _currencyCode = company.currencyCode;
      _timeZone = company.timeZone;
      _startDate = company.trackingStartOn ?? '';
      final profileLocale = account?.profile?.uiLocale;
      _locale = supportedLocaleCodes.contains(profileLocale) ? profileLocale! : _locale;
    });
  }

  @override
  void dispose() {
    for (final controller in [_name, _openingCash, _openingNote, _displayName]) {
      controller.dispose();
    }
    super.dispose();
  }

  // The database refuses a currency change once amounts exist; the field is locked up front to say why.
  Future<void> _loadCurrencyLock() async {
    final companyId = _account?.company?.id;
    if (companyId == null) {
      return;
    }
    try {
      final hasAmounts = await ref.read(settingsDataProvider).hasAmounts(companyId);
      if (mounted) {
        setState(() => _isCurrencyLocked = hasAmounts);
      }
    } on Object {
      // The field stays open; the database still refuses the change and names the reason.
    }
  }

  Map<String, SettingsProblem> _check() {
    return settingsProblems(
      isOwner: _isOwner,
      name: _name.text,
      currencyCode: _currencyCode,
      timeZone: _timeZone,
      startDate: _startDate,
      openingCashText: _openingCash.text,
      displayName: _displayName.text,
      today: companyToday(ref),
      minorUnit: _minorUnit,
    );
  }

  // A corrected field loses its error at once, without waiting for the next save.
  void _changed(VoidCallback change) {
    setState(() {
      change();
      _isTouched = true;
      if (_problems.isNotEmpty) {
        _problems = _check();
      }
    });
  }

  String? _problemText(AppLocalizations texts, String field) {
    return switch (_problems[field]) {
      SettingsProblem.required => texts.validationRequired,
      SettingsProblem.tooLong => texts.validationTooLong,
      SettingsProblem.date => texts.validationDate,
      SettingsProblem.dateInFuture => texts.validationDateInFuture,
      SettingsProblem.startDateRequired => texts.errorsStartDateRequired,
      SettingsProblem.signedAmount => texts.validationSignedAmount,
      null => null,
    };
  }

  Future<void> _save() async {
    final texts = context.texts;
    final account = ref.read(accountProvider).value;
    final company = account?.company;
    final profile = account?.profile;
    if (company == null || profile == null || _isSaving) {
      return;
    }
    FocusScope.of(context).unfocus();
    final problems = _check();
    setState(() => _problems = problems);
    if (problems.isNotEmpty) {
      return;
    }
    setState(() => _isSaving = true);
    final data = ref.read(settingsDataProvider);
    try {
      if (_isOwner) {
        await data.saveCompany(company.id, {
          'name': _name.text.trim(),
          'currency_code': _currencyCode,
          'currency_minor_unit': findCurrency(_currencyCode)?.minorUnit ?? 2,
          'time_zone': _timeZone,
          'tracking_start_on': _startDate.isEmpty ? null : _startDate,
          'opening_cash_minor': openingCashMinor(_openingCash.text, _minorUnit),
          'opening_cash_note': _openingNote.text,
        });
      }
      await data.saveProfile(profile.id, displayName: _displayName.text.trim(), locale: _locale);
      await ref.read(localeProvider.notifier).choose(_locale);
      await ref.read(accountProvider.notifier).refresh();
      // The currency, the time zone and the start date change what other screens show.
      ref.read(dataChangesProvider.notifier).mark();
      if (mounted) {
        setState(() => _isSaving = false);
        // The toast is in the language that was just chosen.
        showPaperMessage(context, context.texts.commonSaved);
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() => _isSaving = false);
        showPaperMessage(context, errorText(texts, error), isError: true);
      }
    }
  }

  Widget _caption(String text, {double top = 16}) {
    return Padding(
      padding: EdgeInsets.fromLTRB(4, top, 4, 6),
      child: Text(text, style: context.text.caption.copyWith(color: context.colors.muted)),
    );
  }

  Widget _help(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
      child: Text(text, style: context.text.note.copyWith(color: context.colors.muted)),
    );
  }

  Widget _readOnly(String label, String value) {
    return FieldRow(
      label: label,
      child: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.value.copyWith(color: context.colors.muted)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final colors = context.colors;
    final isOwner = _isOwner;
    final today = companyToday(ref);
    final currencyCode = ref.watch(accountProvider).value?.company?.currencyCode ?? '';
    return Scaffold(
      body: PaperPage(
        bottomSpace: 24,
        children: [
          PaperTopBar(title: texts.settingsTitle, onBack: () => Navigator.of(context).pop()),
          _caption(texts.settingsCompany, top: 0),
          if (isOwner)
            PaperBlock(
              children: [
                FieldRow(
                  label: texts.settingsName,
                  error: _problemText(texts, 'name'),
                  child: PlainField(controller: _name, maxLength: 120, textCapitalization: TextCapitalization.words, onChanged: (_) => _changed(() {})),
                ),
                FieldRow(
                  label: texts.settingsCurrency,
                  error: _problemText(texts, 'currencyCode'),
                  child: PickerField(
                    title: texts.settingsCurrency,
                    items: [for (final currency in currencies) PickerItem(value: currency.code, label: currency.code)],
                    value: _currencyCode.isEmpty ? null : _currencyCode,
                    isDisabled: _isCurrencyLocked,
                    onChanged: (chosen) => _changed(() => _currencyCode = chosen ?? _currencyCode),
                  ),
                ),
                FieldRow(
                  label: texts.settingsTimeZoneLabel,
                  error: _problemText(texts, 'timeZone'),
                  child: PickerField(
                    title: texts.settingsTimeZone,
                    items: _timeZoneItems,
                    value: _timeZone.isEmpty ? null : _timeZone,
                    onChanged: (chosen) => _changed(() => _timeZone = chosen ?? _timeZone),
                  ),
                ),
              ],
            )
          else
            PaperBlock(
              children: [
                _readOnly(texts.settingsName, _name.text),
                _readOnly(texts.settingsCurrency, _currencyCode),
                _readOnly(texts.settingsTimeZone, _timeZone),
              ],
            ),
          if (!isOwner) _help(texts.settingsReadOnly) else if (_isCurrencyLocked) _help(texts.errorsCurrencyLocked),
          _caption(texts.settingsStart),
          if (isOwner)
            PaperBlock(
              children: [
                FieldRow(
                  label: texts.settingsStartDate,
                  error: _problemText(texts, 'startDate'),
                  child: DateField(
                    date: _startDate,
                    today: today,
                    max: today,
                    placeholder: texts.settingsNotSet,
                    isClearable: true,
                    onChanged: (date) => _changed(() => _startDate = date),
                  ),
                ),
                FieldRow(
                  label: texts.settingsOpeningCash(currencyCode),
                  isStacked: true,
                  error: _problemText(texts, 'openingCash'),
                  // The minus of an overdraft is not on every number keyboard, so the keyboard is the full one.
                  child: PlainField(controller: _openingCash, keyboardType: TextInputType.text, textCapitalization: TextCapitalization.none, onChanged: (_) => _changed(() {})),
                ),
                FieldRow(
                  label: texts.settingsStartNote,
                  child: PlainField(controller: _openingNote, maxLength: 500, onChanged: (_) => _isTouched = true),
                ),
              ],
            )
          else
            PaperBlock(
              children: [
                _readOnly(
                  texts.settingsStartDate,
                  _startDate.isEmpty ? texts.settingsNotSet : formatWorkDate(context.localeCode, _startDate, hasDay: true, month: MonthStyle.short, hasYear: true),
                ),
              ],
            ),
          _help(texts.settingsStartHelp),
          if (isOwner) _help(texts.settingsOpeningCashHelp),
          _caption(texts.settingsProfile),
          PaperBlock(
            children: [
              FieldRow(
                label: texts.commonName,
                error: _problemText(texts, 'displayName'),
                child: PlainField(
                  controller: _displayName,
                  maxLength: 80,
                  textCapitalization: TextCapitalization.words,
                  autofillHints: const [AutofillHints.name],
                  onChanged: (_) => _changed(() {}),
                ),
              ),
              FieldRow(
                label: texts.settingsLanguage,
                child: PickerField(
                  title: texts.settingsLanguage,
                  items: [for (final code in supportedLocaleCodes) PickerItem(value: code, label: localeNames[code] ?? code)],
                  value: _locale,
                  onChanged: (chosen) => _changed(() => _locale = chosen ?? _locale),
                ),
              ),
            ],
          ),
          if (isOwner) ...[
            const SizedBox(height: PaperSize.blockGap),
            PaperBlock(
              children: [
                Tap(
                  onTap: () => context.go('/more/members'),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 56),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Row(
                      children: [
                        Icon(LucideIcons.userPlus, size: 20, color: colors.muted),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(texts.settingsInviteAction, style: context.text.value),
                              Text(texts.settingsInviteText, style: context.text.note.copyWith(color: colors.muted)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(LucideIcons.chevronRight, size: 18, color: colors.faint),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: PaperSize.blockGap),
          Center(child: LinkText(label: texts.deleteAccountTitle, color: colors.danger, onTap: () => openDeleteAccount(context))),
        ],
      ),
      bottomNavigationBar: KeyboardActionBar(children: [PrimaryButton(label: texts.commonSave, onPressed: _save, isLoading: _isSaving)]),
    );
  }
}
