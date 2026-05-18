class ApiConstants {
  ApiConstants._();

  // ─────────────────────────────────────────────────
  // عدّل هاد حسب البيئة:
  // - Android Emulator: http://10.0.2.2:3000/api
  // - iOS Simulator: http://localhost:3000/api
  // - جهاز حقيقي: http://192.168.1.X:3000/api (IP الكمبيوتر)
  // ─────────────────────────────────────────────────
  static const String baseUrl = 'http://192.168.10.78:3000/api';

  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 60);

  // Polling interval for dashboard
  static const Duration dashboardPollingInterval = Duration(seconds: 30);
}

class StorageKeys {
  StorageKeys._();

  static const String accessToken = 'access_token';
  static const String adminData = 'admin_data';
  static const String isLoggedIn = 'is_logged_in';
}

class AppConstants {
  AppConstants._();

  static const String appName = 'إدارة الحج والعمرة';
  static const String appVersion = '1.0.0';

  // Pagination
  static const int defaultPageSize = 10;
  static const int maxPageSize = 50;

  // AI Confidence thresholds
  static const double lowConfidenceThreshold = 0.6;
  static const double highConfidenceThreshold = 0.8;

  // Map default location (Mecca)
  static const double defaultLatitude = 21.4225;
  static const double defaultLongitude = 39.8262;
  static const double defaultZoom = 13.0;
}