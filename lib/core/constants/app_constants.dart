class AppConstants {
  const AppConstants._();

  static const appName = 'Ligo Wallet';
  static const baseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'http://localhost:3000');
}
