import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'account.dart';

String? get _platformName {
  if (kIsWeb) {
    return null;
  }
  return switch (defaultTargetPlatform) {
    TargetPlatform.iOS => 'ios',
    TargetPlatform.android => 'android',
    _ => null,
  };
}

/// False when the server asks for a newer build than this one. Any doubt (no network, no table yet) lets the app in:
/// the check must never lock out a working app.
final versionSupportedProvider = FutureProvider<bool>((ref) async {
  final platform = _platformName;
  if (platform == null) {
    return true;
  }
  try {
    final row = await ref
        .read(supabaseProvider)
        .from('app_versions')
        .select('min_build')
        .eq('platform', platform)
        .maybeSingle()
        .timeout(const Duration(seconds: 4));
    final minBuild = row?['min_build'];
    if (minBuild is! num) {
      return true;
    }
    final info = await PackageInfo.fromPlatform();
    final build = int.tryParse(info.buildNumber);
    return build == null || build >= minBuild;
  } on Object {
    return true;
  }
});
