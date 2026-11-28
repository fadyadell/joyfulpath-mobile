/// Build-time configuration. Override with
/// `--dart-define=API_BASE_URL=https://your-host/api`.
///
/// The default targets the Android emulator's alias for the host machine,
/// where the NestJS API listens on port 3001 (see the web repo's .env).
class AppConfig {
  const AppConfig._();

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3001/api',
  );

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
