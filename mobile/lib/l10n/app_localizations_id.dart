// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'PACE';

  @override
  String homeGreeting(String name) {
    return 'Halo, $name';
  }

  @override
  String get foundationReady => 'Fondasi PACE siap';

  @override
  String get foundationBody =>
      'Fitur pencatatan keuangan dibangun mulai fase berikutnya.';

  @override
  String get backendConfigured => 'Server terkonfigurasi';

  @override
  String get backendOffline => 'Mode offline: server belum dikonfigurasi';
}
