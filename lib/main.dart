import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:timezone/data/latest.dart' as tz_data;

import 'app.dart';
import 'config.dart';
import 'data/locale.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!AppConfig.isComplete) {
    throw StateError('SUPABASE_URL and SUPABASE_KEY are not set. Run with --dart-define-from-file=config/local.json');
  }
  tz_data.initializeTimeZones();
  await initializeDateFormatting();
  await Supabase.initialize(url: AppConfig.supabaseUrl, publishableKey: AppConfig.supabaseKey);
  final savedLocale = await LocaleController.readSaved();
  runApp(ProviderScope(overrides: [savedLocaleProvider.overrideWithValue(savedLocale)], child: const TonlogApp()));
}
