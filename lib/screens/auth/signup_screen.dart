import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../config.dart';
import '../../data/account.dart';
import '../../l10n/l10n.dart';
import '../../logic/errors.dart';
import '../../logic/validation.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';
import 'auth_scaffold.dart';
import 'social_buttons.dart';
import 'resend_confirmation.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _isSubmitting = false;
  bool _isEmailSent = false;
  String _errorMessage = '';
  Map<String, String> _problems = {};

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Map<String, String> _validate(AppLocalizations texts) {
    final problems = <String, String>{};
    final name = _name.text.trim();
    if (name.isEmpty) {
      problems['name'] = texts.validationRequired;
    } else if (name.length > 80) {
      problems['name'] = texts.validationTooLong;
    }
    if (!isValidEmail(_email.text.trim())) {
      problems['email'] = texts.validationEmail;
    }
    if (_password.text.length < passwordMinLength) {
      problems['password'] = texts.validationPasswordMin;
    }
    return problems;
  }

  Future<void> _submit() async {
    final texts = context.texts;
    final problems = _validate(texts);
    setState(() {
      _problems = problems;
      _errorMessage = '';
    });
    if (problems.isNotEmpty) {
      return;
    }
    setState(() => _isSubmitting = true);
    Object? failure;
    var hasSession = false;
    try {
      final response = await ref.read(supabaseProvider).auth.signUp(
            email: _email.text.trim(),
            password: _password.text,
            data: {'display_name': _name.text.trim()},
          );
      hasSession = response.session != null;
    } on Object catch (error) {
      failure = error;
    }
    if (!mounted) {
      return;
    }
    // A session right away means email confirmation is switched off for this project.
    if (failure == null && hasSession) {
      await ref.read(accountProvider.notifier).reload();
      return;
    }
    setState(() {
      _isSubmitting = false;
      _isEmailSent = failure == null;
      _errorMessage = failure == null ? '' : errorText(texts, failure);
    });
  }

  Future<void> _openSitePage(String path) async {
    await launchUrl(AppConfig.sitePage(path, context.localeCode), mode: LaunchMode.inAppBrowserView);
  }

  Widget _agreement(BuildContext context) {
    final texts = context.texts;
    final colors = context.colors;
    final style = context.text.caption.copyWith(color: colors.muted, height: 1.5);
    const termsMark = '\u0001';
    const privacyMark = '\u0002';
    final pattern = RegExp('[$termsMark$privacyMark]');
    final spans = <InlineSpan>[];
    texts.authSignupAgreement(privacyMark, termsMark).splitMapJoin(
      pattern,
      onMatch: (match) {
        final isTerms = match.group(0) == termsMark;
        spans.add(WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: GestureDetector(
            onTap: () => _openSitePage(isTerms ? '/terms' : '/privacy'),
            child: Text(
              isTerms ? texts.authSignupTerms : texts.authSignupPrivacy,
              style: style.copyWith(color: colors.ink, decoration: TextDecoration.underline),
            ),
          ),
        ));
        return '';
      },
      onNonMatch: (text) {
        spans.add(TextSpan(text: text));
        return '';
      },
    );
    return Text.rich(TextSpan(style: style, children: spans), textAlign: TextAlign.center);
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final colors = context.colors;
    final email = _email.text.trim();
    if (_isEmailSent) {
      return AuthScaffold(
        children: [
          AuthTitle(title: texts.authSignupCheckEmailTitle),
          const SizedBox(height: 16),
          Text(texts.authSignupCheckEmailText(email), style: context.text.label.copyWith(height: 1.6)),
          const SizedBox(height: 16),
          ResendConfirmation(email: email),
          const SizedBox(height: 8),
          LinkText(label: texts.authSignupBackToLogin, onTap: () => context.go('/auth/login')),
        ],
      );
    }
    return AuthScaffold(
      children: [
        AuthTitle(title: texts.authSignupTitle),
        const SizedBox(height: 20),
        if (_errorMessage.isNotEmpty) ...[InlineNotice(text: _errorMessage, isError: true), const SizedBox(height: 16)],
        FramedField(
          label: texts.commonName,
          controller: _name,
          error: _problems['name'],
          autofillHints: const [AutofillHints.name],
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 16),
        FramedField(
          label: texts.commonEmail,
          controller: _email,
          error: _problems['email'],
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 16),
        FramedField(
          label: texts.commonPassword,
          controller: _password,
          error: _problems['password'],
          hint: texts.authSignupPasswordHint,
          isPassword: true,
          autofillHints: const [AutofillHints.newPassword],
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: 16),
        PrimaryButton(label: texts.authSignupSignUp, onPressed: _submit, isLoading: _isSubmitting),
        SocialButtons(onError: (message) => setState(() => _errorMessage = message)),
        const SizedBox(height: 12),
        _agreement(context),
        const SizedBox(height: 4),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(texts.authSignupHaveAccount, style: context.text.label.copyWith(color: colors.muted)),
            LinkText(label: texts.authSignupSignIn, onTap: () => context.go('/auth/login')),
          ],
        ),
      ],
    );
  }
}
