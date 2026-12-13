/// Compile-time environment configuration via `--dart-define`.
abstract final class AppConfig {
  /// Google OAuth 2.0 Web Client ID used as `serverClientId` on Android
  /// so `google_sign_in` returns an `idToken` accepted by Supabase Auth.
  static const String googleWebClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
  );
}
