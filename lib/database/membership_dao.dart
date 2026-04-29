import '../models/membership.dart';
import '../models/membership_type.dart';
import 'database_helper.dart';

class MembershipDao {
  MembershipDao._();
  static final MembershipDao instance = MembershipDao._();

  final _db = DatabaseHelper.instance;

  // ── Membership Types ──────────────────────────────────────────
  Future<List<MembershipTypeModel>> getAllTypes() async {
    final rows = await _db.rawQuery(
      'SELECT * FROM membership_types WHERE is_active = 1 ORDER BY duration_days ASC',
    );
    return rows.map(MembershipTypeModel.fromMap).toList();
  }

  Future<MembershipTypeModel?> getTypeById(int id) async {
    final rows = await _db.rawQuery(
      'SELECT * FROM membership_types WHERE id = ? LIMIT 1',
      [id],
    );
    if (rows.isEmpty) return null;
    return MembershipTypeModel.fromMap(rows.first);
  }

  Future<int> insertType(MembershipTypeModel type) async {
    return _db.insert('membership_types', type.toMap());
  }

  Future<int> updateType(MembershipTypeModel type) async {
    return _db.update(
        'membership_types', type.toMap(), 'id = ?', [type.id]);
  }

  // ── Memberships ───────────────────────────────────────────────
  Future<int> insert(MembershipModel membership) async {
    return _db.insert('memberships', membership.toMap());
  }

  Future<int> update(MembershipModel membership) async {
    return _db.update(
        'memberships', membership.toMap(), 'id = ?', [membership.id]);
  }

  // ── Get All with joins ────────────────────────────────────────
  Future<List<MembershipModel>> getAll() async {
    final rows = await _db.rawQuery('''
      SELECT ms.*,
             m.full_name      AS member_name,
             m.phone          AS member_phone,
             m.membership_number,
             mt.name          AS type_name
      FROM memberships ms
      JOIN members          m  ON ms.member_id          = m.id
      JOIN membership_types mt ON ms.membership_type_id = mt.id
      ORDER BY ms.created_at DESC
    ''');
    return rows.map(MembershipModel.fromMap).toList();
  }

  // ── Get Active ────────────────────────────────────────────────
  Future<List<MembershipModel>> getActive() async {
    final rows = await _db.rawQuery('''
      SELECT ms.*,
             m.full_name      AS member_name,
             m.phone          AS member_phone,
             m.membership_number,
             mt.name          AS type_name
      FROM memberships ms
      JOIN members          m  ON ms.member_id          = m.id
      JOIN membership_types mt ON ms.membership_type_id = mt.id
      WHERE ms.is_active = 1
        AND DATE(ms.end_date) >= DATE('now')
      ORDER BY ms.end_date ASC
    ''');
    return rows.map(MembershipModel.fromMap).toList();
  }

  // ── Get By Member ─────────────────────────────────────────────
  Future<List<MembershipModel>> getByMember(int memberId) async {
    final rows = await _db.rawQuery('''
      SELECT ms.*,
             m.full_name      AS member_name,
             m.phone          AS member_phone,
             m.membership_number,
             mt.name          AS type_name
      FROM memberships ms
      JOIN members          m  ON ms.member_id          = m.id
      JOIN membership_types mt ON ms.membership_type_id = mt.id
      WHERE ms.member_id = ?
      ORDER BY ms.created_at DESC
    ''', [memberId]);
    return rows.map(MembershipModel.fromMap).toList();
  }

  // ── Get Active By Member ──────────────────────────────────────
  Future<MembershipModel?> getActiveMembership(int memberId) async {
    final rows = await _db.rawQuery('''
      SELECT ms.*,
             m.full_name      AS member_name,
             m.phone          AS member_phone,
             m.membership_number,
             mt.name          AS type_name
      FROM memberships ms
      JOIN members          m  ON ms.member_id          = m.id
      JOIN membership_types mt ON ms.membership_type_id = mt.id
      WHERE ms.member_id = ?
        AND ms.is_active  = 1
        AND DATE(ms.end_date) >= DATE('now')
      ORDER BY ms.end_date DESC
      LIMIT 1
    ''', [memberId]);
    if (rows.isEmpty) return null;
    return MembershipModel.fromMap(rows.first);
  }

  // ── Get By ID ─────────────────────────────────────────────────
  Future<MembershipModel?> getById(int id) async {
    final rows = await _db.rawQuery('''
      SELECT ms.*,
             m.full_name      AS member_name,
             m.phone          AS member_phone,
             m.membership_number,
             mt.name          AS type_name
      FROM memberships ms
      JOIN members          m  ON ms.member_id          = m.id
      JOIN membership_types mt ON ms.membership_type_id = mt.id
      WHERE ms.id = ?
      LIMIT 1
    ''', [id]);
    if (rows.isEmpty) return null;
    return MembershipModel.fromMap(rows.first);
  }

  // ── Cancel Membership ─────────────────────────────────────────
  Future<void> cancel(int id, String reason) async {
    await _db.rawUpdate('''
      UPDATE memberships
      SET is_active = 0, notes = ?
      WHERE id = ?
    ''', [reason, id]);
  }

  // ── Renew Membership ──────────────────────────────────────────
  Future<int> renew({
    required int      memberId,
    required int      membershipTypeId,
    required DateTime newStartDate,
    required DateTime newEndDate,
    required double   pricePaid,
    required String   paymentStatus,
    required double   remainingAmount,
    required int      createdBy,
    String?           notes,
  }) async {
    return _db.insert('memberships', {
      'member_id':           memberId,
      'membership_type_id':  membershipTypeId,
      'start_date':          _dateStr(newStartDate),
      'end_date':            _dateStr(newEndDate),
      'price_paid':          pricePaid,
      'payment_status':      paymentStatus,
      'remaining_amount':    remainingAmount,
      'notes':               notes,
      'created_by':          createdBy,
      'created_at':          DateTime.now().toIso8601String(),
      'is_active':           1,
    });
  }

  // ── Expiring Soon ─────────────────────────────────────────────
  Future<List<MembershipModel>> getExpiringSoon({int days = 7}) async {
    final rows = await _db.rawQuery('''
      SELECT ms.*,
             m.full_name      AS member_name,
             m.phone          AS member_phone,
             m.membership_number,
             mt.name          AS type_name
      FROM memberships ms
      JOIN members          m  ON ms.member_id          = m.id
      JOIN membership_types mt ON ms.membership_type_id = mt.id
      WHERE ms.is_active = 1
        AND DATE(ms.end_date) BETWEEN DATE('now') AND DATE('now', '+$days days')
      ORDER BY ms.end_date ASC
    ''');
    return rows.map(MembershipModel.fromMap).toList();
  }

  // ── Financial Reports ─────────────────────────────────────────
  Future<Map<String, dynamic>> getFinancialReport() async {
    final now        = DateTime.now();
    final monthStart = '${now.year}-${now.month.toString().padLeft(2, '0')}-01';

    // Total revenue all time
    final totalResult = await _db.rawQuery(
      "SELECT COALESCE(SUM(amount), 0) AS total FROM payments",
    );
    final totalRevenue =
        (totalResult.first['total'] as num?)?.toDouble() ?? 0.0;

    // Monthly revenue
    final monthResult = await _db.rawQuery(
      "SELECT COALESCE(SUM(amount), 0) AS total FROM payments WHERE DATE(payment_date) >= ?",
      [monthStart],
    );
    final monthlyRevenue =
        (monthResult.first['total'] as num?)?.toDouble() ?? 0.0;

    // Revenue by membership type
    final byTypeResult = await _db.rawQuery('''
      SELECT mt.name, COALESCE(SUM(ms.price_paid), 0) AS total,
             COUNT(ms.id) AS count
      FROM memberships ms
      JOIN membership_types mt ON ms.membership_type_id = mt.id
      GROUP BY mt.id, mt.name
      ORDER BY total DESC
    ''');

    // Revenue by month (last 6 months)
    final byMonthResult = await _db.rawQuery('''
      SELECT strftime('%Y-%m', payment_date) AS month,
             COALESCE(SUM(amount), 0)        AS total
      FROM payments
      WHERE payment_date >= datetime('now', '-6 months')
      GROUP BY month
      ORDER BY month ASC
    ''');

    // Revenue by payment method
    final byMethodResult = await _db.rawQuery('''
      SELECT payment_method,
             COALESCE(SUM(amount), 0) AS total,
             COUNT(*)                 AS count
      FROM payments
      GROUP BY payment_method
    ''');

    // Pending payments
    final pendingResult = await _db.rawQuery('''
      SELECT COALESCE(SUM(remaining_amount), 0) AS total
      FROM memberships
      WHERE payment_status IN ('partial', 'pending')
        AND is_active = 1
    ''');
    final pendingAmount =
        (pendingResult.first['total'] as num?)?.toDouble() ?? 0.0;

    // Active memberships count
    final activeResult = await _db.rawQuery('''
      SELECT COUNT(*) AS count FROM memberships
      WHERE is_active = 1 AND DATE(end_date) >= DATE('now')
    ''');
    final activeMemberships = activeResult.first['count'] as int? ?? 0;

    return {
      'totalRevenue':      totalRevenue,
      'monthlyRevenue':    monthlyRevenue,
      'byType':            byTypeResult,
      'byMonth':           byMonthResult,
      'byMethod':          byMethodResult,
      'pendingAmount':     pendingAmount,
      'activeMemberships': activeMemberships,
    };
  }

  String _dateStr(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
