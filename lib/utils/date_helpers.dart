class DateHelpers {
  DateHelpers._();

  // ── Days Until Expiry ─────────────────────────────────────────
  static int daysUntilExpiry(DateTime endDate) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final end   = DateTime(endDate.year, endDate.month, endDate.day);
    return end.difference(today).inDays;
  }

  // ── Is Expired ────────────────────────────────────────────────
  static bool isExpired(DateTime endDate) => daysUntilExpiry(endDate) < 0;

  // ── Is Expiring Soon (within N days) ─────────────────────────
  static bool isExpiringSoon(DateTime endDate, {int days = 7}) {
    final d = daysUntilExpiry(endDate);
    return d >= 0 && d <= days;
  }

  // ── Membership Status ─────────────────────────────────────────
  static String membershipStatus(DateTime startDate, DateTime endDate, bool isActive) {
    if (!isActive) return 'suspended';
    if (isExpired(endDate)) return 'expired';
    return 'active';
  }

  // ── Calculate End Date ────────────────────────────────────────
  static DateTime calculateEndDate(DateTime startDate, int durationDays) {
    return startDate.add(Duration(days: durationDays));
  }

  // ── Is Today ─────────────────────────────────────────────────
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
          date.month == now.month &&
          date.day == now.day;
  }

  // ── Start of Day ─────────────────────────────────────────────
  static DateTime startOfDay(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static DateTime endOfDay(DateTime date) =>
      DateTime(date.year, date.month, date.day, 23, 59, 59);

  // ── Start of Month ────────────────────────────────────────────
  static DateTime startOfMonth(DateTime date) =>
      DateTime(date.year, date.month, 1);

  static DateTime endOfMonth(DateTime date) =>
      DateTime(date.year, date.month + 1, 0, 23, 59, 59);

  // ── Expiry Label ──────────────────────────────────────────────
  static String expiryLabel(DateTime endDate) {
    final days = daysUntilExpiry(endDate);
    if (days < 0)   return 'Expired ${(-days)} days ago';
    if (days == 0)  return 'Expires today';
    if (days == 1)  return 'Expires tomorrow';
    if (days <= 7)  return 'Expires in $days days';
    if (days <= 30) return 'Expires in ${(days / 7).ceil()} weeks';
    return 'Expires in ${(days / 30).ceil()} months';
  }

  // ── Age from Birth Date ───────────────────────────────────────
  static int calculateAge(DateTime birthDate) {
    final now = DateTime.now();
    int age = now.year - birthDate.year;
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    return age;
  }
}
