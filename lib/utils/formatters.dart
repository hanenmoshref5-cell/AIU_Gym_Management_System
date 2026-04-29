import 'package:intl/intl.dart';

class AppFormatters {
  AppFormatters._();

  static final DateFormat _dateFormat     = DateFormat('dd MMM yyyy');
  static final DateFormat _dateTimeFormat = DateFormat('dd MMM yyyy – hh:mm a');
  static final DateFormat _timeFormat     = DateFormat('hh:mm a');
  static final DateFormat _dbDate        = DateFormat('yyyy-MM-dd');
  static final NumberFormat _currency    = NumberFormat('#,##0.00');

  // ── Date ──────────────────────────────────────────────────────
  static String formatDate(DateTime? date) {
    if (date == null) return '—';
    return _dateFormat.format(date);
  }

  static String formatDateTime(DateTime? dt) {
    if (dt == null) return '—';
    return _dateTimeFormat.format(dt);
  }

  static String formatTime(DateTime? dt) {
    if (dt == null) return '—';
    return _timeFormat.format(dt);
  }

  static String toDbDate(DateTime date) => _dbDate.format(date);

  static DateTime? parseDate(String? value) {
    if (value == null || value.isEmpty) return null;
    try { return _dbDate.parse(value); } catch (_) { return null; }
  }

  static DateTime? parseDateTime(String? value) {
    if (value == null || value.isEmpty) return null;
    try { return DateTime.parse(value); } catch (_) { return null; }
  }

  // ── Currency ──────────────────────────────────────────────────
  static String formatCurrency(double? amount, [String symbol = '\$']) {
    if (amount == null) return '${symbol}0.00';
    return '$symbol${_currency.format(amount)}';
  }

  // ── Phone ─────────────────────────────────────────────────────
  static String formatPhone(String? phone) {
    if (phone == null || phone.isEmpty) return '—';
    return phone;
  }

  // ── Duration ──────────────────────────────────────────────────
  static String formatDuration(Duration duration) {
    final h = duration.inHours;
    final m = duration.inMinutes.remainder(60);
    if (h > 0) return '${h}h ${m}m';
    return '${m} min';
  }

  // ── Membership Type Label ────────────────────────────────────
  static String membershipTypeLabel(String type) {
    switch (type.toLowerCase()) {
      case 'monthly':     return 'Monthly (30 days)';
      case 'quarterly':   return 'Quarterly (90 days)';
      case 'semi-annual': return 'Semi-Annual (180 days)';
      case 'annual':      return 'Annual (365 days)';
      default:            return type;
    }
  }

  // ── Payment Method Label ──────────────────────────────────────
  static String paymentMethodLabel(String method) {
    switch (method.toLowerCase()) {
      case 'cash':          return 'Cash';
      case 'card':          return 'Card';
      case 'bank_transfer': return 'Bank Transfer';
      default:              return method;
    }
  }

  // ── Capitalize ───────────────────────────────────────────────
  static String capitalize(String value) {
    if (value.isEmpty) return value;
    return value[0].toUpperCase() + value.substring(1).toLowerCase();
  }

  // ── Initials ─────────────────────────────────────────────────
  static String initials(String fullName) {
    final parts = fullName.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return fullName.isNotEmpty ? fullName[0].toUpperCase() : '?';
  }
}
