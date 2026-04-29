import '../models/member.dart';
import 'database_helper.dart';

class MemberDao {
  MemberDao._();
  static final MemberDao instance = MemberDao._();

  final _db = DatabaseHelper.instance;

  // ── Insert ────────────────────────────────────────────────────
  Future<int> insert(MemberModel member) async {
    return _db.insert('members', member.toMap());
  }

  // ── Update ────────────────────────────────────────────────────
  Future<int> update(MemberModel member) async {
    final map = member.toMap();
    map['updated_at'] = DateTime.now().toIso8601String();
    return _db.update('members', map, 'id = ?', [member.id]);
  }

  // ── Delete (soft delete) ──────────────────────────────────────
  Future<int> delete(int id) async {
    return _db.update(
      'members',
      {'is_active': 0, 'updated_at': DateTime.now().toIso8601String()},
      'id = ?',
      [id],
    );
  }

  // ── Hard Delete ───────────────────────────────────────────────
  Future<int> hardDelete(int id) async {
    return _db.delete('members', 'id = ?', [id]);
  }

  // ── Get All ───────────────────────────────────────────────────
  Future<List<MemberModel>> getAll({bool activeOnly = false}) async {
    final where = activeOnly ? 'WHERE m.is_active = 1' : '';
    final rows  = await _db.rawQuery('''
      SELECT m.*
      FROM members m
      $where
      ORDER BY m.full_name ASC
    ''');
    return rows.map(MemberModel.fromMap).toList();
  }

  // ── Get By ID ─────────────────────────────────────────────────
  Future<MemberModel?> getById(int id) async {
    final rows = await _db.rawQuery(
      'SELECT * FROM members WHERE id = ? LIMIT 1',
      [id],
    );
    if (rows.isEmpty) return null;
    return MemberModel.fromMap(rows.first);
  }

  // ── Get By Membership Number ──────────────────────────────────
  Future<MemberModel?> getByMembershipNumber(String number) async {
    final rows = await _db.rawQuery(
      'SELECT * FROM members WHERE membership_number = ? AND is_active = 1 LIMIT 1',
      [number],
    );
    if (rows.isEmpty) return null;
    return MemberModel.fromMap(rows.first);
  }

  // ── Search ────────────────────────────────────────────────────
  Future<List<MemberModel>> search(String query) async {
    final q   = '%${query.trim()}%';
    final rows = await _db.rawQuery('''
      SELECT * FROM members
      WHERE is_active = 1
        AND (full_name LIKE ? OR phone LIKE ? OR email LIKE ?
             OR membership_number LIKE ?)
      ORDER BY full_name ASC
    ''', [q, q, q, q]);
    return rows.map(MemberModel.fromMap).toList();
  }

  // ── Advanced Search & Filter ──────────────────────────────────
  Future<List<MemberModel>> advancedSearch({
    String?  nameQuery,
    String?  phoneQuery,
    String?  emailQuery,
    String?  membershipStatus,   // active | expired | suspended
    String?  membershipType,
    DateTime? expiryBefore,
    DateTime? expiryAfter,
    String?  gender,
    bool     activeOnly = true,
  }) async {
    final conditions = <String>[];
    final args       = <dynamic>[];

    if (activeOnly) {
      conditions.add('m.is_active = 1');
    }
    if (nameQuery != null && nameQuery.isNotEmpty) {
      conditions.add('m.full_name LIKE ?');
      args.add('%$nameQuery%');
    }
    if (phoneQuery != null && phoneQuery.isNotEmpty) {
      conditions.add('m.phone LIKE ?');
      args.add('%$phoneQuery%');
    }
    if (emailQuery != null && emailQuery.isNotEmpty) {
      conditions.add('m.email LIKE ?');
      args.add('%$emailQuery%');
    }
    if (gender != null && gender.isNotEmpty) {
      conditions.add('m.gender = ?');
      args.add(gender);
    }

    String joinClause = '';
    if (membershipStatus != null || membershipType != null ||
        expiryBefore != null || expiryAfter != null) {
      joinClause = '''
        LEFT JOIN (
          SELECT ms.member_id, ms.end_date, mt.name as type_name,
                 CASE
                   WHEN ms.is_active = 0 THEN 'suspended'
                   WHEN DATE(ms.end_date) < DATE('now') THEN 'expired'
                   ELSE 'active'
                 END as status
          FROM memberships ms
          JOIN membership_types mt ON ms.membership_type_id = mt.id
          WHERE ms.id = (
            SELECT id FROM memberships ms2
            WHERE ms2.member_id = ms.member_id
            ORDER BY ms2.created_at DESC LIMIT 1
          )
        ) latest_ms ON latest_ms.member_id = m.id
      ''';

      if (membershipStatus != null && membershipStatus.isNotEmpty) {
        conditions.add('latest_ms.status = ?');
        args.add(membershipStatus);
      }
      if (membershipType != null && membershipType.isNotEmpty) {
        conditions.add('latest_ms.type_name = ?');
        args.add(membershipType);
      }
      if (expiryBefore != null) {
        conditions.add("DATE(latest_ms.end_date) <= DATE(?)");
        args.add(_dateStr(expiryBefore));
      }
      if (expiryAfter != null) {
        conditions.add("DATE(latest_ms.end_date) >= DATE(?)");
        args.add(_dateStr(expiryAfter));
      }
    }

    final where = conditions.isEmpty
        ? ''
        : 'WHERE ${conditions.join(' AND ')}';

    final rows = await _db.rawQuery('''
      SELECT DISTINCT m.*
      FROM members m
      $joinClause
      $where
      ORDER BY m.full_name ASC
    ''', args);

    return rows.map(MemberModel.fromMap).toList();
  }

  // ── Filter By Status ──────────────────────────────────────────
  Future<List<MemberModel>> filterByStatus(String status) async {
    // status: active | expired | all
    if (status == 'all') return getAll();

    final condition = status == 'active'
        ? "AND DATE(ms.end_date) >= DATE('now') AND ms.is_active = 1"
        : "AND DATE(ms.end_date) < DATE('now')";

    final rows = await _db.rawQuery('''
      SELECT DISTINCT m.*
      FROM members m
      JOIN memberships ms ON ms.member_id = m.id
      WHERE m.is_active = 1 $condition
      ORDER BY m.full_name ASC
    ''');
    return rows.map(MemberModel.fromMap).toList();
  }

  // ── Check Membership Number Exists ────────────────────────────
  Future<bool> membershipNumberExists(String number, {int? excludeId}) async {
    final query = excludeId != null
        ? 'SELECT id FROM members WHERE membership_number = ? AND id != ? LIMIT 1'
        : 'SELECT id FROM members WHERE membership_number = ? LIMIT 1';
    final args = excludeId != null ? [number, excludeId] : [number];
    final rows = await _db.rawQuery(query, args);
    return rows.isNotEmpty;
  }

  // ── Check Phone Exists ────────────────────────────────────────
  Future<bool> phoneExists(String phone, {int? excludeId}) async {
    final query = excludeId != null
        ? 'SELECT id FROM members WHERE phone = ? AND id != ? LIMIT 1'
        : 'SELECT id FROM members WHERE phone = ? LIMIT 1';
    final args = excludeId != null ? [phone, excludeId] : [phone];
    final rows = await _db.rawQuery(query, args);
    return rows.isNotEmpty;
  }

  // ── Generate Membership Number ────────────────────────────────
  Future<String> generateMembershipNumber() async {
    final rows = await _db.rawQuery(
      'SELECT COUNT(*) as count FROM members',
    );
    final count = (rows.first['count'] as int? ?? 0) + 1;
    return 'GYM-${count.toString().padLeft(3, '0')}';
  }

  // ── Get Member with Latest Membership Status ──────────────────
  Future<List<Map<String, dynamic>>> getMembersWithStatus() async {
    return _db.rawQuery('''
      SELECT m.*,
        CASE
          WHEN ms.is_active = 0 OR ms.id IS NULL THEN 'no_membership'
          WHEN DATE(ms.end_date) < DATE('now') THEN 'expired'
          ELSE 'active'
        END as membership_status,
        ms.end_date as membership_end_date,
        mt.name as membership_type_name
      FROM members m
      LEFT JOIN memberships ms ON ms.member_id = m.id
        AND ms.id = (
          SELECT id FROM memberships ms2
          WHERE ms2.member_id = m.id
          ORDER BY created_at DESC LIMIT 1
        )
      LEFT JOIN membership_types mt ON ms.membership_type_id = mt.id
      WHERE m.is_active = 1
      ORDER BY m.full_name ASC
    ''');
  }

  // ── Helpers ───────────────────────────────────────────────────
  String _dateStr(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
