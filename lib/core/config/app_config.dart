
// lib/core/config/app_config.dart

class AppConfig {
  AppConfig._();

  // Production Configuration
  // flutter run --dart-define=PRODUCTION=true
  // --dart-define=PRODUCTION_URL=https://example.com/api/v1/

  static const bool isProduction =
  bool.fromEnvironment('PRODUCTION');

  static const String _productionUrl =
  String.fromEnvironment('PRODUCTION_URL');

  // Local Backend Configuration
  static const String _localHost =
  String.fromEnvironment(
    'API_HOST',
    defaultValue: '10.100.2.163',
  );

  // Backend Port = 8000
  static const String _localUrl =
      'http://$_localHost:8000/api/v1/';

  static String get baseUrl {
    if (!isProduction) {
      return _localUrl;
    }

    if (_productionUrl.isEmpty) {
      throw StateError(
        'PRODUCTION_URL is missing. '
            'Use --dart-define.',
      );
    }

    return _productionUrl;
  }
}
