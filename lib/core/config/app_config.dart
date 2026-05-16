class AppConfig {
  static const String appName = 'Zenith';
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://zenith-server-kohl.vercel.app/api',
  );
}
