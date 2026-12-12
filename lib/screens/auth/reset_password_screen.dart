import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/account.dart';
import '../../l10n/l10n.dart';
import '../../logic/errors.dart';
import '../../logic/validation.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';
import 'auth_scaffold.dart';

/// Requests the reset letter. The link in it opens the site, where the new password is chosen.
class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  ConsumerState<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _email = TextEditingController();
  bool _isSubmitting = false;
  bool _isEmailSent = false;
  bool _hasEmailProblem = false;
  String _errorMessage = '';

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final texts = context.texts;
    final email = _email.text.trim();
    setState(() {
      _hasEmailProblem = !isValidEmail(email);
      _errorMessage = '';
    });
    if (_hasEmailProblem) {
      return;
    }
    setState(() => _isSubmitting = true);
    Object? failure;
    try {
      await ref.read(supabaseProvider).auth.resetPasswordForEmail(email);
    } on Object catch (error) {
      failure = error;
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _isSubmitting = false;
      _isEmailSent = failure == null;
      _errorMessage = failure == null ? '' : errorText(texts, failure);
    });
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    return AuthScaffold(
      children: [
        if (_isEmailSent) ...[
          AuthTitle(title: texts.authResetPasswordSentTitle),
          const SizedBox(height: 16),
          Text(texts.authResetPasswordSentText(_email.text.trim()), style: context.text.label.copyWith(height: 1.6)),
        ] else ...[
          AuthTitle(title: texts.authResetPasswordResetTitle, text: texts.authResetPasswordResetText),
          const SizedBox(height: 20),
          if (_errorMessage.isNotEmpty) ...[InlineNotice(text: _errorMessage, isError: true), const SizedBox(height: 16)],
          FramedField(
            label: texts.commonEmail,
            controller: _email,
            error: _hasEmailProblem ? texts.validationEmail : null,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 16),
          PrimaryButton(label: texts.authResetPasswordSendLink, onPressed: _submit, isLoading: _isSubmitting),
        ],
        const SizedBox(height: 8),
        LinkText(label: texts.authResetPasswordBackToLogin, onTap: () => context.go('/auth/login')),
      ],
    );
  }
}
