import '../models/user.dart';
import 'database_helper.dart';

class UserDao {
  UserDao._();
  static final UserDao instance = UserDao._();

  final _db = DatabaseHelper.instance;

  // ── Login ─────────────────────────────────────────────────────
  Future<UserModel?> login(String username, String password) async {
    final rows = await _db.rawQuery(
      '''
      SELECT * FROM users
      WHERE username = ? AND password = ? AND is_active = 1
      LIMIT 1
      ''',
      [username.trim(), password],
    );
    if (rows.isEmpty) return null;
    return UserModel.fromMap(rows.first);
  }

  // ── Update Last Login ─────────────────────────────────────────
  Future<void> updateLastLogin(int userId) async {
    await _db.rawUpdate(
      'UPDATE users SET last_login = ? WHERE id = ?',
      [DateTime.now().toIso8601String(), userId],
    );
  }

  // ── Get All Users ─────────────────────────────────────────────
  Future<List<UserModel>> getAllUsers() async {
    final rows = await _db.rawQuery(
      'SELECT * FROM users ORDER BY full_name ASC',
    );
    return rows.map(UserModel.fromMap).toList();
  }

  // ── Get By ID ─────────────────────────────────────────────────
  Future<UserModel?> getById(int id) async {
    final rows = await _db.rawQuery(
      'SELECT * FROM users WHERE id = ? LIMIT 1',
      [id],
    );
    if (rows.isEmpty) return null;
    return UserModel.fromMap(rows.first);
  }

  // ── Get By Type ───────────────────────────────────────────────
  Future<List<UserModel>> getByType(String userType) async {
    final rows = await _db.rawQuery(
      'SELECT * FROM users WHERE user_type = ? AND is_active = 1 ORDER BY full_name ASC',
      [userType],
    );
    return rows.map(UserModel.fromMap).toList();
  }

  // ── Insert ────────────────────────────────────────────────────
  Future<int> insert(UserModel user) async {
    return _db.insert('users', user.toMap());
  }

  // ── Update ────────────────────────────────────────────────────
  Future<int> update(UserModel user) async {
    return _db.update('users', user.toMap(), 'id = ?', [user.id]);
  }

  // ── Change Password ───────────────────────────────────────────
  Future<bool> changePassword(int userId, String oldPassword, String newPassword) async {
    final rows = await _db.rawQuery(
      'SELECT id FROM users WHERE id = ? AND password = ?',
      [userId, oldPassword],
    );
    if (rows.isEmpty) return false;
    await _db.rawUpdate(
      'UPDATE users SET password = ? WHERE id = ?',
      [newPassword, userId],
    );
    return true;
  }

  // ── Toggle Active ─────────────────────────────────────────────
  Future<void> toggleActive(int userId, bool isActive) async {
    await _db.rawUpdate(
      'UPDATE users SET is_active = ? WHERE id = ?',
      [isActive ? 1 : 0, userId],
    );
  }

  // ── Check Username Exists ─────────────────────────────────────
  Future<bool> usernameExists(String username, {int? excludeId}) async {
    final query = excludeId != null
        ? 'SELECT id FROM users WHERE username = ? AND id != ? LIMIT 1'
        : 'SELECT id FROM users WHERE username = ? LIMIT 1';
    final args = excludeId != null ? [username, excludeId] : [username];
    final rows = await _db.rawQuery(query, args);
    return rows.isNotEmpty;
  }

  // ── Dashboard Stats ───────────────────────────────────────────
  Future<Map<String, dynamic>> getDashboardStats() async {
    // Total active members
    final membersResult = await _db.rawQuery(
      'SELECT COUNT(*) as count FROM members WHERE is_active = 1',
    );
    final totalMembers = membersResult.first['count'] as int? ?? 0;

    // Today's attendance
    final today = DateTime.now();
    final todayStr =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    final attendanceResult = await _db.rawQuery(
      '''
      SELECT COUNT(*) as count FROM attendance
      WHERE DATE(check_in_time) = ?
      ''',
      [todayStr],
    );
    final todayAttendance = attendanceResult.first['count'] as int? ?? 0;

    // Monthly revenue (current month)
    final monthStart =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-01';
    final revenueResult = await _db.rawQuery(
      '''
      SELECT COALESCE(SUM(amount), 0) as total FROM payments
      WHERE DATE(payment_date) >= ?
      ''',
      [monthStart],
    );
    final monthlyRevenue =
        (revenueResult.first['total'] as num?)?.toDouble() ?? 0.0;

    // Active memberships
    final activeMsResult = await _db.rawQuery(
      '''
      SELECT COUNT(*) as count FROM memberships
      WHERE is_active = 1 AND DATE(end_date) >= DATE('now')
      ''',
    );
    final activeMemberships = activeMsResult.first['count'] as int? ?? 0;

    // Expiring soon (next 7 days)
    final expiringSoonResult = await _db.rawQuery(
      '''
      SELECT m.full_name, ms.end_date, mt.name as type_name
      FROM memberships ms
      JOIN members m ON ms.member_id = m.id
      JOIN membership_types mt ON ms.membership_type_id = mt.id
      WHERE ms.is_active = 1
        AND DATE(ms.end_date) BETWEEN DATE('now') AND DATE('now', '+7 days')
      ORDER BY ms.end_date ASC
      ''',
    );

    // Weekly attendance (last 7 days)
    final weeklyResult = await _db.rawQuery(
      '''
      SELECT DATE(check_in_time) as date, COUNT(*) as count
      FROM attendance
      WHERE DATE(check_in_time) >= DATE('now', '-6 days')
      GROUP BY DATE(check_in_time)
      ORDER BY date ASC
      ''',
    );

    // New members this month
    final newMembersResult = await _db.rawQuery(
      '''
      SELECT COUNT(*) as count FROM members
      WHERE DATE(join_date) >= ?
      ''',
      [monthStart],
    );
    final newMembers = newMembersResult.first['count'] as int? ?? 0;

    return {
      'totalMembers':     totalMembers,
      'todayAttendance':  todayAttendance,
      'monthlyRevenue':   monthlyRevenue,
      'activeMemberships':activeMemberships,
      'expiringSoon':     expiringSoonResult,
      'weeklyAttendance': weeklyResult,
      'newMembers':       newMembers,
    };
  }
}
