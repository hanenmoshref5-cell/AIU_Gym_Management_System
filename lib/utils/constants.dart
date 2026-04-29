class AppConstants {
  AppConstants._();

  // ── App Info ──────────────────────────────────────────────────
  static const String appName       = 'Gym Manager';
  static const String appVersion    = '1.0.0';
  static const String dbName        = 'gym_management.db';
  static const int    dbVersion     = 1;

  // ── User Types ────────────────────────────────────────────────
  static const String userAdmin         = 'admin';
  static const String userReceptionist  = 'receptionist';
  static const String userCoach         = 'coach';

  // ── Membership Types ──────────────────────────────────────────
  static const String membershipMonthly    = 'Monthly';
  static const String membershipQuarterly  = 'Quarterly';
  static const String membershipSemiAnnual = 'Semi-Annual';
  static const String membershipAnnual     = 'Annual';

  static const List<String> membershipTypes = [
    membershipMonthly,
    membershipQuarterly,
    membershipSemiAnnual,
    membershipAnnual,
  ];

  static const Map<String, int> membershipDays = {
    membershipMonthly:    30,
    membershipQuarterly:  90,
    membershipSemiAnnual: 180,
    membershipAnnual:     365,
  };

  // ── Membership Status ─────────────────────────────────────────
  static const String statusActive    = 'active';
  static const String statusExpired   = 'expired';
  static const String statusSuspended = 'suspended';
  static const String statusCancelled = 'cancelled';

  // ── Payment Methods ───────────────────────────────────────────
  static const String paymentCash         = 'cash';
  static const String paymentCard         = 'card';
  static const String paymentBankTransfer = 'bank_transfer';

  static const List<String> paymentMethods = [
    paymentCash,
    paymentCard,
    paymentBankTransfer,
  ];

  // ── Payment Status ────────────────────────────────────────────
  static const String paymentPaid    = 'paid';
  static const String paymentPartial = 'partial';
  static const String paymentPending = 'pending';

  // ── Gender ────────────────────────────────────────────────────
  static const String genderMale   = 'male';
  static const String genderFemale = 'female';

  // ── Spacing ───────────────────────────────────────────────────
  static const double spaceXS  = 4.0;
  static const double spaceSM  = 8.0;
  static const double spaceMD  = 16.0;
  static const double spaceLG  = 24.0;
  static const double spaceXL  = 32.0;
  static const double spaceXXL = 48.0;

  // ── Border Radius ─────────────────────────────────────────────
  static const double radiusSM  = 8.0;
  static const double radiusMD  = 12.0;
  static const double radiusLG  = 16.0;
  static const double radiusXL  = 24.0;

  // ── Validation ────────────────────────────────────────────────
  static const int    phoneLength   = 10;
  static const int    minAge        = 15;
  static const int    minPassLength = 4;

  // ── Default Admin ─────────────────────────────────────────────
  static const String defaultAdminUsername = 'admin';
  static const String defaultAdminPassword = 'admin123';
  static const String defaultAdminName     = 'System Admin';

  // ── Snackbar Durations ────────────────────────────────────────
  static const Duration snackShort  = Duration(seconds: 2);
  static const Duration snackMedium = Duration(seconds: 3);
  static const Duration snackLong   = Duration(seconds: 5);
}
