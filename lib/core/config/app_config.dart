class AppConfig {
  static const String appName = 'Planora AI';
  static const String defaultApiBaseUrl = String.fromEnvironment(
    'PLANORA_API_BASE_URL',
    defaultValue: 'http://10.101.235.2:4000/api',
  );
  static const String ownerPasscodeHint = 'Abhi@9525';
}
