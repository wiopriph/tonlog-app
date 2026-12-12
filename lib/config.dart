import 'package:flutter/foundation.dart';

/// Only public values live here: the project address and the publishable key. The secret key never enters the app.
class AppConfig {
  static const _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseKey = String.fromEnvironment('SUPABASE_KEY');
  static const siteUrl = 'https://tonlog.com';

  static bool get isComplete => _supabaseUrl.isNotEmpty && supabaseKey.isNotEmpty;

  static String get supabaseUrl {
    // The Android emulator reaches the local database of the host machine at 10.0.2.2.
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return _supabaseUrl.replaceFirst('//127.0.0.1', '//10.0.2.2').replaceFirst('//localhost', '//10.0.2.2');
    }
    return _supabaseUrl;
  }

  /// A public page of the site in the given language: '/guide' -> 'https://tonlog.com/ru/guide'.
  static Uri sitePage(String path, String locale) {
    return Uri.parse(locale == 'en' ? '$siteUrl$path' : '$siteUrl/$locale$path');
  }
}
