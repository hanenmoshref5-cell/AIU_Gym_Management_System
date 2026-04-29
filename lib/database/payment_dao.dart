import '../models/payment.dart';
import 'database_helper.dart';

class PaymentDao {
  PaymentDao._();
  static final PaymentDao instance = PaymentDao._();

  final _db = DatabaseHelper.instance;

  // ── Insert ────────────────────────────────────────────────────
  Future<int> insert(PaymentModel payment) async {
    return _db.insert('payments', payment.toMap());
  }

  // ── Get All ───────────────────────────────────────────────────
  Future<List<PaymentModel>> getAll() async {
    final rows = await _db.rawQuery('''
      SELECT p.*,
             m.full_name         AS member_name,
             m.membership_number AS membership_number,
             mt.name             AS type_name,
             u.full_name         AS created_by_name
      FROM payments p
      JOIN memberships      ms ON p.membership_id       = ms.id
      JOIN members          m  ON ms.member_id          = m.id
      JOIN membership_types mt ON ms.membership_type_id = mt.id
      LEFT JOIN users       u  ON p.created_by          = u.id
      ORDER BY p.payment_date DESC
    ''');
    return rows.map(PaymentModel.fromMap).toList();
  }

  // ── Get By Membership ─────────────────────────────────────────
  Future<List<PaymentModel>> getByMembership(int membershipId) async {
    final rows = await _db.rawQuery('''
      SELECT p.*,
             m.full_name         AS member_name,
             m.membership_number AS membership_number,
             mt.name             AS type_name,
             u.full_name         AS created_by_name
      FROM payments p
      JOIN memberships      ms ON p.membership_id       = ms.id
      JOIN members          m  ON ms.member_id          = m.id
      JOIN membership_types mt ON ms.membership_type_id = mt.id
      LEFT JOIN users       u  ON p.created_by          = u.id
      WHERE p.membership_id = ?
      ORDER BY p.payment_date DESC
    ''', [membershipId]);
    return rows.map(PaymentModel.fromMap).toList();
  }

  // ── Get By Member ─────────────────────────────────────────────
  Future<List<PaymentModel>> getByMember(int memberId) async {
    final rows = await _db.rawQuery('''
      SELECT p.*,
             m.full_name         AS member_name,
             m.membership_number AS membership_number,
             mt.name             AS type_name,
             u.full_name         AS created_by_name
      FROM payments p
      JOIN memberships      ms ON p.membership_id       = ms.id
      JOIN members          m  ON ms.member_id          = m.id
      JOIN membership_types mt ON ms.membership_type_id = mt.id
      LEFT JOIN users       u  ON p.created_by          = u.id
      WHERE m.id = ?
      ORDER BY p.payment_date DESC
    ''', [memberId]);
    return rows.map(PaymentModel.fromMap).toList();
  }

  // ── Get By ID ─────────────────────────────────────────────────
  Future<PaymentModel?> getById(int id) async {
    final rows = await _db.rawQuery('''
      SELECT p.*,
             m.full_name         AS member_name,
             m.membership_number AS membership_number,
             mt.name             AS type_name,
             u.full_name         AS created_by_name
      FROM payments p
      JOIN memberships      ms ON p.membership_id       = ms.id
      JOIN members          m  ON ms.member_id          = m.id
      JOIN membership_types mt ON ms.membership_type_id = mt.id
      LEFT JOIN users       u  ON p.created_by          = u.id
      WHERE p.id = ?
      LIMIT 1
    ''', [id]);
    if (rows.isEmpty) return null;
    return PaymentModel.fromMap(rows.first);
  }

  // ── Get Today's ───────────────────────────────────────────────
  Future<List<PaymentModel>> getToday() async {
    final rows = await _db.rawQuery('''
      SELECT p.*,
             m.full_name         AS member_name,
             m.membership_number AS membership_number,
             mt.name             AS type_name,
             u.full_name         AS created_by_name
      FROM payments p
      JOIN memberships      ms ON p.membership_id       = ms.id
      JOIN members          m  ON ms.member_id          = m.id
      JOIN membership_types mt ON ms.membership_type_id = mt.id
      LEFT JOIN users       u  ON p.created_by          = u.id
      WHERE DATE(p.payment_date) = DATE('now')
      ORDER BY p.payment_date DESC
    ''');
    return rows.map(PaymentModel.fromMap).toList();
  }

  // ── Filter By Date Range ──────────────────────────────────────
  Future<List<PaymentModel>> getByDateRange(
      DateTime from, DateTime to) async {
    final rows = await _db.rawQuery('''
      SELECT p.*,
             m.full_name         AS member_name,
             m.membership_number AS membership_number,
             mt.name             AS type_name,
             u.full_name         AS created_by_name
      FROM payments p
      JOIN memberships      ms ON p.membership_id       = ms.id
      JOIN members          m  ON ms.member_id          = m.id
      JOIN membership_types mt ON ms.membership_type_id = mt.id
      LEFT JOIN users       u  ON p.created_by          = u.id
      WHERE DATE(p.payment_date) BETWEEN ? AND ?
      ORDER BY p.payment_date DESC
    ''', [_dateStr(from), _dateStr(to)]);
    return rows.map(PaymentModel.fromMap).toList();
  }

  String _dateStr(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
