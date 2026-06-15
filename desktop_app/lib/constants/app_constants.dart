class AppConstants {
  // API
  static const String baseUrl = 'http://localhost:8000/api';
  static const String wsHost = 'localhost';
  static const int wsPort = 6001;
  static const String pusherAppKey = 'zimzim_key';
  static const String pusherCluster = 'mt1';

  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'auth_user';
  static const String restaurantKey = 'restaurant';
  static const String themeKey = 'theme_mode';

  // Pagination
  static const int defaultPageSize = 20;

  // Order refresh interval (seconds)
  static const int orderRefreshInterval = 15;

  // App Info
  static const String appName = 'ZimZim POS';
  static const String appVersion = '1.0.0';
}
