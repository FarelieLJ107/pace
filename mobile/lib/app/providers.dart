import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pace/core/config/app_config.dart';
import 'package:pace/core/db/app_database.dart';

/// Overridden in main() with the real values; tests override with fakes.
final appConfigProvider = Provider<AppConfig>(
  (ref) => AppConfig.fromEnvironment(),
);

/// True once Supabase.initialize succeeded (false = offline-only build).
final backendReadyProvider = Provider<bool>((ref) => false);

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
