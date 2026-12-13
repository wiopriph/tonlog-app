import 'package:flutter/foundation.dart';

/// Only public values live here: the project address and the publishable key. The secret key never enters the app.
class AppConfig {
  static const _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseKey = String.fromEnvironment('SUPABASE_KEY');
  static const siteUrl = 'https://tonlog.com';

  // The server of the site that sends invitations; a local run points it at the local web cabinet.
  // The Android emulator reaches it through 'adb reverse tcp:3010 tcp:3010'.
  static const _siteApiUrl = String.fromEnvironment('SITE_URL', defaultValue: siteUrl);

  static bool get isComplete => _supabaseUrl.isNotEmpty && supabaseKey.isNotEmpty;

  static String get supabaseUrl {
    // The Android emulator reaches the local database of the host machine at 10.0.2.2.
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return _supabaseUrl.replaceFirst('//127.0.0.1', '//10.0.2.2').replaceFirst('//localhost', '//10.0.2.2');
    }
    return _supabaseUrl;
  }

  static Uri get inviteUrl => Uri.parse('$_siteApiUrl/api/members/invite');

  static Uri get deleteAccountUrl => Uri.parse('$_siteApiUrl/api/account/delete');

  // The web client is the one the Google provider of Supabase is set up with; the iOS client is needed on iPhone only.
  static const googleWebClientId = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');
  static const googleIosClientId = String.fromEnvironment('GOOGLE_IOS_CLIENT_ID');
  static const _isAppleSignInOn = bool.fromEnvironment('APPLE_SIGN_IN');

  static bool get hasGoogleSignIn {
    if (kIsWeb || googleWebClientId.isEmpty) {
      return false;
    }
    return defaultTargetPlatform == TargetPlatform.android || (defaultTargetPlatform == TargetPlatform.iOS && googleIosClientId.isNotEmpty);
  }

  // Apple asks for its own sign-in next to Google's; on Android it is not required and not offered.
  static bool get hasAppleSignIn => !kIsWeb && _isAppleSignInOn && defaultTargetPlatform == TargetPlatform.iOS;

  /// A public page of the site in the given language: '/guide' -> 'https://tonlog.com/ru/guide'.
  static Uri sitePage(String path, String locale) {
    return Uri.parse(locale == 'en' ? '$siteUrl$path' : '$siteUrl/$locale$path');
  }
}
