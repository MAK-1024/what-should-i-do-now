/// Compile-time environment configuration via `--dart-define`.
abstract final class AppConfig {
  /// Supabase project URL (overridable via `--dart-define=SUPABASE_URL=...`).
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://gpdpwyhuheawlxwlxoin.supabase.co',
  );

  /// Supabase publishable / anon key (overridable via `--dart-define=SUPABASE_ANON_KEY=...`).
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_gdDJ4wcGHVXeKcu3eBsJdQ_mhd-oLcg',
  );

  /// Google OAuth 2.0 Web Client ID used as `serverClientId` on Android
  /// so `google_sign_in` returns an `idToken` accepted by Supabase Auth.
  static const String googleWebClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
    defaultValue:
        '547752633306-b6uhksvpj5r1uiiojq5kff8h50is1cbu.apps.googleusercontent.com',
  );
}
