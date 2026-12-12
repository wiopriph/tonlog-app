import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';
export 'text_lookups.dart';

extension LocalizedContext on BuildContext {
  AppLocalizations get texts => AppLocalizations.of(this);

  /// 'en', 'th' or 'ru'.
  String get localeCode => Localizations.localeOf(this).languageCode;
}
