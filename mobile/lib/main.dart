import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pace/app/app.dart';
import 'package:pace/app/providers.dart';
import 'package:pace/core/config/app_config.dart';
import 'package:pace/core/logging/logger.dart';
import 'package:pace/core/supabase/supabase_init.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _registerFontLicenses();

  final config = AppConfig.fromEnvironment();
  var backendReady = false;
  try {
    backendReady = await initSupabase(config);
  } on Object catch (e, st) {
    // The app is offline-first: a backend failure must not block startup.
    log.error('Supabase init failed', e, st);
  }

  runApp(
    ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(config),
        backendReadyProvider.overrideWithValue(backendReady),
      ],
      child: const PaceApp(),
    ),
  );
}

void _registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final (font, file) in const [
      ('Inter', 'OFL-inter.txt'),
      ('Orbitron', 'OFL-orbitron.txt'),
      ('Rajdhani', 'OFL-rajdhani.txt'),
    ]) {
      final text = await rootBundle.loadString('assets/fonts/$file');
      yield LicenseEntryWithLineBreaks([font], text);
    }
  });
}
