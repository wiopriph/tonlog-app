import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'account.dart';

const supportedLocaleCodes = ['en', 'th', 'ru'];
const localeNames = {'en': 'English', 'th': 'ไทย', 'ru': 'Русский'};
const _storageKey = 'tonlog-locale';

/// The language chosen on this device before sign-in; set in main.
final savedLocaleProvider = Provider<String?>((ref) => null);

final localeProvider = NotifierProvider<LocaleController, Locale>(LocaleController.new);

/// Before sign-in: the saved choice, else the phone language, else English. After sign-in: the profile language.
class LocaleController extends Notifier<Locale> {
  @override
  Locale build() {
    ref.listen(accountProvider, (previous, next) {
      final profileLocale = next.value?.profile?.uiLocale;
      // Only a new profile language moves the app: a reloaded account must not undo a choice made on this device.
      if (profileLocale == previous?.value?.profile?.uiLocale) {
        return;
      }
      if (profileLocale != null && supportedLocaleCodes.contains(profileLocale) && profileLocale != state.languageCode) {
        state = Locale(profileLocale);
      }
    });
    final saved = ref.read(savedLocaleProvider);
    if (saved != null && supportedLocaleCodes.contains(saved)) {
      return Locale(saved);
    }
    final deviceCode = PlatformDispatcher.instance.locale.languageCode;
    return Locale(supportedLocaleCodes.contains(deviceCode) ? deviceCode : 'en');
  }

  Future<void> choose(String code) async {
    if (!supportedLocaleCodes.contains(code)) {
      return;
    }
    state = Locale(code);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_storageKey, code);
  }

  static Future<String?> readSaved() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_storageKey);
  }
}
