import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/account.dart';
import '../../l10n/l10n.dart';
import '../../logic/errors.dart';
import '../../theme/paper.dart';
import '../../widgets/paper.dart';

/// Sends the confirmation letter of a sign-up once more.
class ResendConfirmation extends ConsumerStatefulWidget {
  const ResendConfirmation({super.key, required this.email});

  final String email;

  @override
  ConsumerState<ResendConfirmation> createState() => _ResendConfirmationState();
}

class _ResendConfirmationState extends ConsumerState<ResendConfirmation> {
  bool _isPending = false;
  bool _wasSent = false;
  String _errorMessage = '';

  Future<void> _resend() async {
    final texts = context.texts;
    setState(() {
      _isPending = true;
      _errorMessage = '';
    });
    Object? failure;
    try {
      await ref.read(supabaseProvider).auth.resend(type: OtpType.signup, email: widget.email);
    } on Object catch (error) {
      failure = error;
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _isPending = false;
      _wasSent = failure == null;
      _errorMessage = failure == null ? '' : errorText(texts, failure);
    });
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SecondaryButton(
          label: _wasSent ? texts.resendConfirmationResent : texts.resendConfirmationResend,
          onPressed: _wasSent ? null : _resend,
          isLoading: _isPending,
        ),
        if (_errorMessage.isNotEmpty)
          Padding(padding: const EdgeInsets.only(top: 8), child: Text(_errorMessage, style: context.text.note.copyWith(color: context.colors.danger))),
      ],
    );
  }
}
