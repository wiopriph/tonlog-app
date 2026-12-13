import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../config.dart';
import '../../data/account.dart';
import '../../data/social_sign_in.dart';
import '../../l10n/l10n.dart';
import '../../logic/errors.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';

enum _Provider { google, apple }

/// "or" and the buttons of Google and Apple under a sign-in or sign-up form. Empty when neither is set up.
class SocialButtons extends ConsumerStatefulWidget {
  const SocialButtons({super.key, required this.onError});

  final ValueChanged<String> onError;

  @override
  ConsumerState<SocialButtons> createState() => _SocialButtonsState();
}

class _SocialButtonsState extends ConsumerState<SocialButtons> {
  _Provider? _pending;

  Future<void> _signIn(_Provider provider) async {
    if (_pending != null) {
      return;
    }
    final texts = context.texts;
    widget.onError('');
    setState(() => _pending = provider);
    try {
      final signIn = ref.read(socialSignInProvider);
      final isSignedIn = await (provider == _Provider.google ? signIn.withGoogle() : signIn.withApple());
      if (isSignedIn) {
        // The router moves on by itself once the account is loaded.
        await ref.read(accountProvider.notifier).reload();
        return;
      }
    } on Object catch (error) {
      if (mounted) {
        widget.onError(errorText(texts, error));
      }
    }
    if (mounted) {
      setState(() => _pending = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!AppConfig.hasGoogleSignIn && !AppConfig.hasAppleSignIn) {
      return const SizedBox.shrink();
    }
    final texts = context.texts;
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Row(
            children: [
              Expanded(child: Container(height: 1, color: colors.line)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(texts.commonOr, style: context.text.note.copyWith(color: colors.muted)),
              ),
              Expanded(child: Container(height: 1, color: colors.line)),
            ],
          ),
        ),
        if (AppConfig.hasGoogleSignIn)
          SecondaryButton(
            label: texts.googleButtonLabel,
            leading: Image.asset('assets/images/google.png', width: 18, height: 18),
            isLoading: _pending == _Provider.google,
            onPressed: () => _signIn(_Provider.google),
          ),
        if (AppConfig.hasGoogleSignIn && AppConfig.hasAppleSignIn) const SizedBox(height: 12),
        if (AppConfig.hasAppleSignIn)
          SecondaryButton(
            label: texts.appleButtonLabel,
            icon: Icons.apple,
            isLoading: _pending == _Provider.apple,
            onPressed: () => _signIn(_Provider.apple),
          ),
      ],
    );
  }
}
