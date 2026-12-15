import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pace/core/config/app_config.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Connects to Supabase when configured. Returns false in offline-only builds.
Future<bool> initSupabase(AppConfig config) async {
  if (!config.hasBackend) return false;
  await Supabase.initialize(
    url: config.supabaseUrl,
    publishableKey: config.supabasePublishableKey,
    authOptions: const FlutterAuthClientOptions(
      localStorage: SecureSessionStorage(),
    ),
  );
  return true;
}

/// Keeps the auth session in the platform keystore instead of plain
/// SharedPreferences.
class SecureSessionStorage extends LocalStorage {
  const new();

  static const _key = 'pace.supabase.session';
  static const _storage = FlutterSecureStorage();

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasAccessToken() => _storage.containsKey(key: _key);

  @override
  Future<String?> accessToken() => _storage.read(key: _key);

  @override
  Future<void> persistSession(String persistSessionString) =>
      _storage.write(key: _key, value: persistSessionString);

  @override
  Future<void> removePersistedSession() => _storage.delete(key: _key);
}
