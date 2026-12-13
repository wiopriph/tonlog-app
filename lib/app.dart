import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'data/locale.dart';
import 'l10n/l10n.dart';
import 'router.dart';
import 'theme/paper.dart';

class TonlogApp extends ConsumerWidget {
  const TonlogApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    return MaterialApp.router(
      title: 'Tonlog',
      debugShowCheckedModeBanner: false,
      routerConfig: ref.watch(routerProvider),
      locale: locale,
      supportedLocales: [for (final code in supportedLocaleCodes) Locale(code)],
      localizationsDelegates: [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
      // One light theme: the app does not follow the theme of the phone.
      themeMode: ThemeMode.light,
      theme: buildPaperTheme(isThai: locale.languageCode == 'th'),
      builder: (context, child) {
        // The phone font size is respected up to a limit, so field rows do not break.
        // Android: transparent system bars with dark icons, the page shows through like on iPhone.
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: const SystemUiOverlayStyle(
            statusBarColor: Color(0x00000000),
            statusBarIconBrightness: Brightness.dark,
            statusBarBrightness: Brightness.light,
            systemNavigationBarColor: Color(0x00000000),
            systemNavigationBarIconBrightness: Brightness.dark,
            systemNavigationBarContrastEnforced: false,
          ),
          child: MediaQuery.withClampedTextScaling(maxScaleFactor: PaperSize.maxTextScale, child: child!),
        );
      },
    );
  }
}
