import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/account.dart';
import '../../l10n/l10n.dart';
import '../../logic/errors.dart';
import '../../logic/validation.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';
import 'auth_scaffold.dart';
import 'social_buttons.dart';
import 'resend_confirmation.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _isSubmitting = false;
  bool _isUnconfirmed = false;
  bool _hasEmailProblem = false;
  bool _hasPasswordProblem = false;
  String _errorMessage = '';

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final texts = context.texts;
    final email = _email.text.trim();
    setState(() {
      _hasEmailProblem = !isValidEmail(email);
      _hasPasswordProblem = _password.text.isEmpty;
      _isUnconfirmed = false;
      _errorMessage = '';
    });
    if (_hasEmailProblem || _hasPasswordProblem) {
      return;
    }
    setState(() => _isSubmitting = true);
    Object? failure;
    try {
      await ref.read(supabaseProvider).auth.signInWithPassword(email: email, password: _password.text);
    } on Object catch (error) {
      failure = error;
    }
    if (!mounted) {
      return;
    }
    if (failure == null) {
      // The router moves on by itself once the account is loaded.
      await ref.read(accountProvider.notifier).reload();
      return;
    }
    setState(() {
      _isSubmitting = false;
      if (failure is AuthException && failure.code == 'email_not_confirmed') {
        _isUnconfirmed = true;
      } else {
        _errorMessage = errorText(texts, failure);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final colors = context.colors;
    return AuthScaffold(
      children: [
        AuthTitle(title: texts.authLoginTitle),
        const SizedBox(height: 20),
        if (_errorMessage.isNotEmpty) ...[InlineNotice(text: _errorMessage, isError: true), const SizedBox(height: 16)],
        if (_isUnconfirmed) ...[
          InlineNotice(text: texts.authLoginNotConfirmed),
          const SizedBox(height: 12),
          ResendConfirmation(email: _email.text.trim()),
          const SizedBox(height: 16),
        ],
        FramedField(
          label: texts.commonEmail,
          controller: _email,
          error: _hasEmailProblem ? texts.validationEmail : null,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 16),
        FramedField(
          label: texts.commonPassword,
          controller: _password,
          error: _hasPasswordProblem ? texts.validationRequired : null,
          isPassword: true,
          autofillHints: const [AutofillHints.password],
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: 16),
        PrimaryButton(label: texts.authLoginSignIn, onPressed: _submit, isLoading: _isSubmitting),
        SocialButtons(onError: (message) => setState(() => _errorMessage = message)),
        const SizedBox(height: 12),
        LinkText(label: texts.authLoginForgotPassword, onTap: () => context.push('/auth/reset-password')),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(texts.authLoginNoAccount, style: context.text.label.copyWith(color: colors.muted)),
            LinkText(label: texts.authLoginSignUp, onTap: () => context.push('/auth/signup')),
          ],
        ),
      ],
    );
  }
}
