class ApiConfig {
  static const String appName = 'Koha Mobil Kütüphane';

  // Android emulator uses 10.0.2.2 to reach the host machine (localhost).
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000/api',
  );
  static const String backendBaseUrl = baseUrl;
}
