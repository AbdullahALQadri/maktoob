/// The language the app shows, sent with every request as `Accept-Language`
/// so the server's own messages (validation errors, "Invalid credentials")
/// come back in it. The settings set it at start and on every change; the
/// background sync keeps the default (Arabic, the platform's language).
abstract final class RequestLanguage {
  static const header = 'Accept-Language';

  static String code = 'ar';
}
