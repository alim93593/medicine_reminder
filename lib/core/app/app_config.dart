class AppConfig {
  static late String appName;
  static late String apiBaseUrl;

  static void load() {
    appName = 'تذكير الأدوية';
    apiBaseUrl = const String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'https://api.example.com',
    );
  }
}
