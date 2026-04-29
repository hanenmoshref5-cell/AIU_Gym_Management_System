class AppConfig {
  AppConfig._();

  static const String appName    = 'Gym Manager';
  static const String gymName    = 'PowerFit Gym';
  static const String gymTagline = 'Train Hard. Live Strong.';

  // ── Notification Thresholds ───────────────────────────────────
  static const int expiryWarningDays = 7;   // warn when membership < 7 days
  static const int criticalDays      = 3;   // critical when < 3 days

  // ── Pagination ────────────────────────────────────────────────
  static const int pageSize = 20;

  // ── Image ─────────────────────────────────────────────────────
  static const double maxImageSizeMB = 2.0;
  static const int    imageQuality   = 80;

  // ── Debug ─────────────────────────────────────────────────────
  static const bool debugMode = false;
}
