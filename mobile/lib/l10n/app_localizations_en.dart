// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'PACE';

  @override
  String homeGreeting(String name) {
    return 'Hi, $name';
  }

  @override
  String get foundationReady => 'PACE foundation ready';

  @override
  String get foundationBody =>
      'Money tracking features arrive in the next phase.';

  @override
  String get backendConfigured => 'Server configured';

  @override
  String get backendOffline => 'Offline mode: server not configured';
}
