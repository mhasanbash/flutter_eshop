/// Backend and transport defaults.
class AppConfig {
  AppConfig._();

  static const String defaultBaseUrl = '';
  static const String defaultUsername = '';
  static const String defaultPassword = '';

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 10);
  static const Duration sendTimeout = Duration(seconds: 10);

  /// The login endpoint is slower than regular calls because it hashes the
  /// password on the server.
  static const Duration loginTimeout = Duration(seconds: 60);
}

/// Holds the server the app currently points at.
///
/// The login screen can override it at runtime; until then the configured
/// default is used.
class ConfigService {
  String _baseUrl = AppConfig.defaultBaseUrl;

  String get baseUrl => _baseUrl;

  void setBaseUrl(String value) {
    if (value.trim().isEmpty) return;
    _baseUrl = value.trim();
  }
}

/// Credentials pre-filled on the login form.
class LoginDetail {
  LoginDetail(this.username, this.password, this.ip);

  String? username;
  String? password;
  String? ip;
}
