import '../models/attendance.dart';
import 'database_helper.dart';

class AttendanceDao {
  AttendanceDao._();
  static final AttendanceDao instance = AttendanceDao._();

  final _db = DatabaseHelper.instance;

  // ── Check In ──────────────────────────────────────────────────
  Future<int> checkIn({
    required int    memberId,
    required int    recordedBy,
    String?         notes,
  }) async {
    return _db.insert('attendance', {
      'member_id':     memberId,
      'check_in_time': DateTime.now().toIso8601String(),
      'recorded_by':   recordedBy,
      'notes':         notes,
      'created_at':    DateTime.now().toIso8601String(),
    });
  }

  // ── Check Out ─────────────────────────────────────────────────
  Future<void> checkOut(int attendanceId) async {
    await _db.rawUpdate(
      'UPDATE attendance SET check_out_time = ? WHERE id = ?',
      [DateTime.now().toIso8601String(), attendanceId],
    );
  }

  // ── Get Today's Attendance ────────────────────────────────────
  Future<List<AttendanceModel>> getToday() async {
    final rows = await _db.rawQuery('''
      SELECT a.*,
             m.full_name         AS member_name,
             m.membership_number AS membership_number,
             m.photo_path        AS photo_path,
             u.full_name         AS recorded_by_name
      FROM attendance a
      JOIN members m      ON a.member_id   = m.id
      LEFT JOIN users u   ON a.recorded_by = u.id
      WHERE DATE(a.check_in_time) = DATE('now')
      ORDER BY a.check_in_time DESC
    ''');
    return rows.map(AttendanceModel.fromMap).toList();
  }

  // ── Get All History ───────────────────────────────────────────
  Future<List<AttendanceModel>> getAll({int? limit}) async {
    final limitClause = limit != null ? 'LIMIT $limit' : '';
    final rows = await _db.rawQuery('''
      SELECT a.*,
             m.full_name         AS member_name,
             m.membership_number AS membership_number,
             m.photo_path        AS photo_path,
             u.full_name         AS recorded_by_name
      FROM attendance a
      JOIN members m      ON a.member_id   = m.id
      LEFT JOIN users u   ON a.recorded_by = u.id
      ORDER BY a.check_in_time DESC
      $limitClause
    ''');
    return rows.map(AttendanceModel.fromMap).toList();
  }

  // ── Get By Member ─────────────────────────────────────────────
  Future<List<AttendanceModel>> getByMember(int memberId,
      {int? limit}) async {
    final limitClause = limit != null ? 'LIMIT $limit' : '';
    final rows = await _db.rawQuery('''
      SELECT a.*,
             m.full_name         AS member_name,
             m.membership_number AS membership_number,
             m.photo_path        AS photo_path,
             u.full_name         AS recorded_by_name
      FROM attendance a
      JOIN members m      ON a.member_id   = m.id
      LEFT JOIN users u   ON a.recorded_by = u.id
      WHERE a.member_id = ?
      ORDER BY a.check_in_time DESC
      $limitClause
    ''', [memberId]);
    return rows.map(AttendanceModel.fromMap).toList();
  }

  // ── Get By Date Range ─────────────────────────────────────────
  Future<List<AttendanceModel>> getByDateRange(
      DateTime from, DateTime to) async {
    final rows = await _db.rawQuery('''
      SELECT a.*,
             m.full_name         AS member_name,
             m.membership_number AS membership_number,
             m.photo_path        AS photo_path,
             u.full_name         AS recorded_by_name
      FROM attendance a
      JOIN members m      ON a.member_id   = m.id
      LEFT JOIN users u   ON a.recorded_by = u.id
      WHERE DATE(a.check_in_time) BETWEEN ? AND ?
      ORDER BY a.check_in_time DESC
    ''', [_dateStr(from), _dateStr(to)]);
    return rows.map(AttendanceModel.fromMap).toList();
  }

  // ── Check if Member Already Checked In Today ──────────────────
  Future<AttendanceModel?> getTodayActiveCheckIn(int memberId) async {
    final rows = await _db.rawQuery('''
      SELECT a.*,
             m.full_name         AS member_name,
             m.membership_number AS membership_number,
             m.photo_path        AS photo_path
      FROM attendance a
      JOIN members m ON a.member_id = m.id
      WHERE a.member_id = ?
        AND DATE(a.check_in_time) = DATE('now')
        AND a.check_out_time IS NULL
      ORDER BY a.check_in_time DESC
      LIMIT 1
    ''', [memberId]);
    if (rows.isEmpty) return null;
    return AttendanceModel.fromMap(rows.first);
  }

  // ── Validate Member Has Active Membership ─────────────────────
  Future<bool> hasActiveMembership(int memberId) async {
    final rows = await _db.rawQuery('''
      SELECT COUNT(*) AS count
      FROM memberships
      WHERE member_id = ?
        AND is_active = 1
        AND DATE(end_date) >= DATE('now')
    ''', [memberId]);
    return (rows.first['count'] as int? ?? 0) > 0;
  }

  // ── Get Member By Membership Number ──────────────────────────
  Future<Map<String, dynamic>?> getMemberByNumber(String number) async {
    final rows = await _db.rawQuery('''
      SELECT m.*,
        CASE
          WHEN ms.is_active = 1 AND DATE(ms.end_date) >= DATE('now')
            THEN 'active'
          ELSE 'expired'
        END AS membership_status,
        ms.end_date AS membership_end_date,
        mt.name     AS membership_type_name
      FROM members m
      LEFT JOIN memberships ms ON ms.member_id = m.id
        AND ms.id = (
          SELECT id FROM memberships ms2
          WHERE ms2.member_id = m.id
          ORDER BY created_at DESC LIMIT 1
        )
      LEFT JOIN membership_types mt ON ms.membership_type_id = mt.id
      WHERE m.membership_number = ? AND m.is_active = 1
      LIMIT 1
    ''', [number]);
    if (rows.isEmpty) return null;
    return rows.first;
  }

  // ── Attendance Stats ──────────────────────────────────────────
  Future<Map<String, dynamic>> getStats() async {
    final today = _dateStr(DateTime.now());

    final todayResult = await _db.rawQuery('''
      SELECT COUNT(*) AS count FROM attendance
      WHERE DATE(check_in_time) = ?
    ''', [today]);

    final weekResult = await _db.rawQuery('''
      SELECT COUNT(*) AS count FROM attendance
      WHERE DATE(check_in_time) >= DATE('now', '-7 days')
    ''');

    final monthResult = await _db.rawQuery('''
      SELECT COUNT(*) AS count FROM attendance
      WHERE DATE(check_in_time) >= DATE('now', 'start of month')
    ''');

    final avgDuration = await _db.rawQuery('''
      SELECT AVG(
        (julianday(check_out_time) - julianday(check_in_time)) * 24 * 60
      ) AS avg_minutes
      FROM attendance
      WHERE check_out_time IS NOT NULL
        AND DATE(check_in_time) >= DATE('now', '-30 days')
    ''');

    return {
      'today':       todayResult.first['count']  as int? ?? 0,
      'week':        weekResult.first['count']   as int? ?? 0,
      'month':       monthResult.first['count']  as int? ?? 0,
      'avgMinutes':  (avgDuration.first['avg_minutes'] as num?)?.toDouble() ?? 0,
    };
  }

  // ── Coaches ───────────────────────────────────────────────────
  Future<List<Map<String, dynamic>>> getAllCoaches() async {
    return _db.rawQuery('''
      SELECT c.*, u.full_name, u.email, u.phone,
             u.profile_image, u.username, u.is_active AS user_active
      FROM coaches c
      JOIN users u ON c.user_id = u.id
      WHERE c.is_active = 1
      ORDER BY u.full_name ASC
    ''');
  }

  Future<int> insertCoach(Map<String, dynamic> coachData) async {
    return _db.insert('coaches', coachData);
  }

  Future<int> updateCoach(int id, Map<String, dynamic> data) async {
    return _db.update('coaches', data, 'id = ?', [id]);
  }

  Future<void> toggleCoachActive(int id, bool active) async {
    await _db.rawUpdate(
      'UPDATE coaches SET is_active = ? WHERE id = ?',
      [active ? 1 : 0, id],
    );
  }

  // ── Training Sessions ─────────────────────────────────────────
  Future<List<Map<String, dynamic>>> getAllSessions() async {
    return _db.rawQuery('''
      SELECT ts.*,
             uc.full_name AS coach_name,
             m.full_name  AS member_name,
             m.membership_number
      FROM training_sessions ts
      JOIN coaches c  ON ts.coach_id  = c.id
      JOIN users   uc ON c.user_id    = uc.id
      JOIN members m  ON ts.member_id = m.id
      ORDER BY ts.session_date DESC, ts.start_time ASC
    ''');
  }

  Future<List<Map<String, dynamic>>> getTodaySessions() async {
    return _db.rawQuery('''
      SELECT ts.*,
             uc.full_name AS coach_name,
             m.full_name  AS member_name,
             m.membership_number
      FROM training_sessions ts
      JOIN coaches c  ON ts.coach_id  = c.id
      JOIN users   uc ON c.user_id    = uc.id
      JOIN members m  ON ts.member_id = m.id
      WHERE ts.session_date = DATE('now')
      ORDER BY ts.start_time ASC
    ''');
  }

  Future<int> insertSession(Map<String, dynamic> data) async {
    return _db.insert('training_sessions', data);
  }

  Future<void> markSessionComplete(int id) async {
    await _db.rawUpdate(
      'UPDATE training_sessions SET is_completed = 1 WHERE id = ?',
      [id],
    );
  }

  Future<void> deleteSession(int id) async {
    await _db.delete('training_sessions', 'id = ?', [id]);
  }

  // ── Notifications — Expiring Soon ─────────────────────────────
  Future<List<Map<String, dynamic>>> getExpiringNotifications(
      {int days = 7}) async {
    return _db.rawQuery('''
      SELECT m.full_name, m.phone, m.membership_number,
             ms.end_date, mt.name AS type_name,
             CAST(
               julianday(ms.end_date) - julianday(DATE('now'))
             AS INTEGER) AS days_left
      FROM memberships ms
      JOIN members          m  ON ms.member_id          = m.id
      JOIN membership_types mt ON ms.membership_type_id = mt.id
      WHERE ms.is_active = 1
        AND DATE(ms.end_date) BETWEEN DATE('now') AND DATE('now', '+$days days')
      ORDER BY ms.end_date ASC
    ''');
  }

  String _dateStr(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
