import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
import '../data/account.dart';
import '../l10n/l10n.dart';
import '../theme/paper.dart';
import '../widgets/paper.dart';
import 'auth/auth_scaffold.dart';

/// The first paint while the session and the account load: the logo on paper, nothing spinning.
class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: BrandLogo()));
  }
}

class AccountFailedScreen extends ConsumerWidget {
  const AccountFailedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 384),
            child: Padding(
              padding: const EdgeInsets.all(PaperSize.pagePadding),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const BrandLogo(),
                  const SizedBox(height: 32),
                  LoadFailed(onRetry: () => ref.read(accountProvider.notifier).reload()),
                  const SizedBox(height: 8),
                  LinkText(label: context.texts.commonSignOut, onTap: () => ref.read(accountProvider.notifier).signOut()),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shown when the server asks for a newer build than this one.
class UpdateScreen extends StatelessWidget {
  const UpdateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 384),
            child: Padding(
              padding: const EdgeInsets.all(PaperSize.pagePadding),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const BrandLogo(),
                  const SizedBox(height: 32),
                  PaperBlock(
                    padding: const EdgeInsets.all(20),
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(texts.appUpdateTitle, style: context.text.periodTotal),
                          const SizedBox(height: 8),
                          Text(texts.appUpdateText, style: context.text.label.copyWith(color: context.colors.muted, height: 1.6)),
                          const SizedBox(height: 20),
                          PrimaryButton(
                            label: texts.appUpdateButton,
                            onPressed: () => launchUrl(Uri.parse(AppConfig.siteUrl), mode: LaunchMode.externalApplication),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
