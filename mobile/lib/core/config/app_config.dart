/// Build-time configuration, passed with
/// `flutter run --dart-define-from-file=env/dev.json`.
///
/// Only public values belong here (project URL, publishable key). Secret keys
/// live in Edge Functions, never in the app.
class AppConfig {
  const new({required this.supabaseUrl, required this.supabasePublishableKey});

  factory fromEnvironment() => const AppConfig(
    supabaseUrl: String.fromEnvironment('SUPABASE_URL'),
    supabasePublishableKey: String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY'),
  );

  final String supabaseUrl;
  final String supabasePublishableKey;

  /// Without a backend the app still runs fully offline on local data.
  bool get hasBackend =>
      supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;
}
