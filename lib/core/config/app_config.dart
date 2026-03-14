class AppConfig {
  static const appName = 'Financial Freedom';
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8000/api',
  );

  static const supportedAccountTypes = [
    'checking',
    'savings',
    'credit',
    'cash',
  ];
  static const enableOfflineFallback = false;
}
