/// Public URLs of the hosted legal pages (`web/privacy.html`, `web/terms.html`).
///
/// Update both if the production Vercel domain changes. App Store, Google Play
/// and Supabase OAuth require these to be live URLs.
abstract final class LegalUrls {
  static const String webApp = 'https://wsidapp.vercel.app';

  static const String privacyPolicy = 'https://wsidapp.vercel.app/privacy.html';

  static const String termsOfService = 'https://wsidapp.vercel.app/terms.html';

  static const String supportEmail =
      'mailto:support@wsidapp.com?subject=What%20Should%20I%20Do%3F%20Feedback';
}
