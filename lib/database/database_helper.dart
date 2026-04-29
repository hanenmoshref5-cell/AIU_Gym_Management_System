import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../utils/constants.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static Database? _db;

  Future<Database> get database async {
    _db ??= await _initDatabase();
    return _db!;
  }

  // ── Init ──────────────────────────────────────────────────────
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path   = join(dbPath, AppConstants.dbName);

    return openDatabase(
      path,
      version:  AppConstants.dbVersion,
      onCreate: _onCreate,
    );
  }

  // ── Create Tables ─────────────────────────────────────────────
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('PRAGMA foreign_keys = ON;');
    await _createTables(db);
    await _createIndexes(db);
    await _seedData(db);
  }

  Future<void> _createTables(Database db) async {
    // ── Users ──────────────────────────────────────────────────
    await db.execute('''
      CREATE TABLE users (
        id            INTEGER PRIMARY KEY AUTOINCREMENT,
        username      TEXT    UNIQUE NOT NULL,
        password      TEXT    NOT NULL,
        full_name     TEXT    NOT NULL,
        email         TEXT,
        phone         TEXT,
        user_type     TEXT    NOT NULL
                      CHECK(user_type IN ('admin','receptionist','coach')),
        profile_image TEXT,
        created_at    DATETIME DEFAULT CURRENT_TIMESTAMP,
        last_login    DATETIME,
        is_active     INTEGER  DEFAULT 1
      )
    ''');

    // ── Members ────────────────────────────────────────────────
    await db.execute('''
      CREATE TABLE members (
        id                      INTEGER PRIMARY KEY AUTOINCREMENT,
        membership_number       TEXT    UNIQUE NOT NULL,
        full_name               TEXT    NOT NULL,
        phone                   TEXT    NOT NULL,
        alternate_phone         TEXT,
        email                   TEXT,
        birth_date              DATE,
        gender                  TEXT    CHECK(gender IN ('male','female')),
        address                 TEXT,
        emergency_contact_name  TEXT,
        emergency_contact_phone TEXT,
        medical_notes           TEXT,
        photo_path              TEXT,
        join_date               DATE    NOT NULL,
        created_by              INTEGER,
        created_at              DATETIME DEFAULT CURRENT_TIMESTAMP,
        updated_at              DATETIME,
        is_active               INTEGER  DEFAULT 1,
        FOREIGN KEY (created_by) REFERENCES users(id)
      )
    ''');

    // ── Membership Types ───────────────────────────────────────
    await db.execute('''
      CREATE TABLE membership_types (
        id                   INTEGER PRIMARY KEY AUTOINCREMENT,
        name                 TEXT    NOT NULL,
        duration_days        INTEGER NOT NULL,
        price                REAL    NOT NULL,
        description          TEXT,
        max_sessions_per_week INTEGER,
        includes_coaching    INTEGER DEFAULT 0,
        is_active            INTEGER DEFAULT 1
      )
    ''');

    // ── Memberships ────────────────────────────────────────────
    await db.execute('''
      CREATE TABLE memberships (
        id                  INTEGER PRIMARY KEY AUTOINCREMENT,
        member_id           INTEGER NOT NULL,
        membership_type_id  INTEGER NOT NULL,
        start_date          DATE    NOT NULL,
        end_date            DATE    NOT NULL,
        price_paid          REAL    NOT NULL,
        discount_percentage REAL    DEFAULT 0,
        discount_reason     TEXT,
        payment_status      TEXT    DEFAULT 'paid'
                            CHECK(payment_status IN ('paid','partial','pending')),
        remaining_amount    REAL    DEFAULT 0,
        notes               TEXT,
        created_by          INTEGER,
        created_at          DATETIME DEFAULT CURRENT_TIMESTAMP,
        is_active           INTEGER  DEFAULT 1,
        FOREIGN KEY (member_id)          REFERENCES members(id),
        FOREIGN KEY (membership_type_id) REFERENCES membership_types(id),
        FOREIGN KEY (created_by)         REFERENCES users(id)
      )
    ''');

    // ── Payments ───────────────────────────────────────────────
    await db.execute('''
      CREATE TABLE payments (
        id             INTEGER PRIMARY KEY AUTOINCREMENT,
        membership_id  INTEGER NOT NULL,
        amount         REAL    NOT NULL,
        payment_date   DATETIME NOT NULL,
        payment_method TEXT    NOT NULL
                      CHECK(payment_method IN ('cash','card','bank_transfer')),
        notes          TEXT,
        created_by     INTEGER,
        created_at     DATETIME DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (membership_id) REFERENCES memberships(id),
        FOREIGN KEY (created_by)    REFERENCES users(id)
      )
    ''');

    // ── Attendance ─────────────────────────────────────────────
    await db.execute('''
      CREATE TABLE attendance (
        id             INTEGER PRIMARY KEY AUTOINCREMENT,
        member_id      INTEGER NOT NULL,
        check_in_time  DATETIME NOT NULL,
        check_out_time DATETIME,
        notes          TEXT,
        recorded_by    INTEGER,
        created_at     DATETIME DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (member_id)   REFERENCES members(id),
        FOREIGN KEY (recorded_by) REFERENCES users(id)
      )
    ''');

    // ── Coaches ────────────────────────────────────────────────
    await db.execute('''
      CREATE TABLE coaches (
        id             INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id        INTEGER UNIQUE NOT NULL,
        specialization TEXT,
        hire_date      DATE,
        salary         REAL,
        certification  TEXT,
        is_active      INTEGER DEFAULT 1,
        FOREIGN KEY (user_id) REFERENCES users(id)
      )
    ''');

    // ── Training Sessions ──────────────────────────────────────
    await db.execute('''
      CREATE TABLE training_sessions (
        id           INTEGER PRIMARY KEY AUTOINCREMENT,
        coach_id     INTEGER NOT NULL,
        member_id    INTEGER NOT NULL,
        session_date DATE    NOT NULL,
        start_time   TIME,
        end_time     TIME,
        notes        TEXT,
        is_completed INTEGER DEFAULT 0,
        created_at   DATETIME DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (coach_id)  REFERENCES coaches(id),
        FOREIGN KEY (member_id) REFERENCES members(id)
      )
    ''');
  }

  // ── Indexes ───────────────────────────────────────────────────
  Future<void> _createIndexes(Database db) async {
    await db.execute(
        'CREATE INDEX idx_members_phone ON members(phone)');
    await db.execute(
        'CREATE INDEX idx_members_membership_number ON members(membership_number)');
    await db.execute(
        'CREATE INDEX idx_memberships_dates ON memberships(start_date, end_date)');
    await db.execute(
        'CREATE INDEX idx_attendance_date ON attendance(check_in_time)');
    await db.execute(
        'CREATE INDEX idx_payments_date ON payments(payment_date)');
  }

  // ── Seed Data ─────────────────────────────────────────────────
  Future<void> _seedData(Database db) async {
    final now = DateTime.now();

    // ── Users ──────────────────────────────────────────────────
    final adminId = await db.insert('users', {
      'username':   AppConstants.defaultAdminUsername,
      'password':   AppConstants.defaultAdminPassword,
      'full_name':  AppConstants.defaultAdminName,
      'email':      'admin@gymmanager.com',
      'phone':      '0911111111',
      'user_type':  'admin',
      'created_at': now.toIso8601String(),
      'is_active':  1,
    });

    final receptionistId = await db.insert('users', {
      'username':  'reception',
      'password':  'reception123',
      'full_name': 'Sara Ahmed',
      'email':     'sara@gymmanager.com',
      'phone':     '0922222222',
      'user_type': 'receptionist',
      'created_at':now.toIso8601String(),
      'is_active': 1,
    });

    final coachUserId = await db.insert('users', {
      'username':  'coach_ali',
      'password':  'coach123',
      'full_name': 'Ali Hassan',
      'email':     'ali@gymmanager.com',
      'phone':     '0933333333',
      'user_type': 'coach',
      'created_at':now.toIso8601String(),
      'is_active': 1,
    });

    final coachUserId2 = await db.insert('users', {
      'username':  'coach_maya',
      'password':  'coach123',
      'full_name': 'Maya Kareem',
      'email':     'maya@gymmanager.com',
      'phone':     '0944444444',
      'user_type': 'coach',
      'created_at':now.toIso8601String(),
      'is_active': 1,
    });

    // ── Membership Types ───────────────────────────────────────
    final monthlyId = await db.insert('membership_types', {
      'name':                  'Monthly',
      'duration_days':         30,
      'price':                 50.0,
      'description':           'Access to all gym facilities for 30 days',
      'max_sessions_per_week': 6,
      'includes_coaching':     0,
      'is_active':             1,
    });

    final quarterlyId = await db.insert('membership_types', {
      'name':                  'Quarterly',
      'duration_days':         90,
      'price':                 130.0,
      'description':           'Best value for 3 months membership',
      'max_sessions_per_week': 6,
      'includes_coaching':     0,
      'is_active':             1,
    });

    final semiAnnualId = await db.insert('membership_types', {
      'name':                  'Semi-Annual',
      'duration_days':         180,
      'price':                 240.0,
      'description':           'Six months of unlimited access',
      'max_sessions_per_week': 7,
      'includes_coaching':     1,
      'is_active':             1,
    });

    final annualId = await db.insert('membership_types', {
      'name':                  'Annual',
      'duration_days':         365,
      'price':                 420.0,
      'description':           'Full year membership with premium benefits',
      'max_sessions_per_week': 7,
      'includes_coaching':     1,
      'is_active':             1,
    });

    // ── Coaches ────────────────────────────────────────────────
    final coachId1 = await db.insert('coaches', {
      'user_id':        coachUserId,
      'specialization': 'Weight Training & Bodybuilding',
      'hire_date':      '2023-01-15',
      'salary':         1200.0,
      'certification':  'ISSA Certified Personal Trainer',
      'is_active':      1,
    });

    final coachId2 = await db.insert('coaches', {
      'user_id':        coachUserId2,
      'specialization': 'Yoga & Pilates',
      'hire_date':      '2023-06-01',
      'salary':         1000.0,
      'certification':  'RYT-200 Yoga Alliance',
      'is_active':      1,
    });

    // ── Members ────────────────────────────────────────────────
    final member1Id = await db.insert('members', {
      'membership_number': 'GYM-001',
      'full_name':         'Ahmed Nasser',
      'phone':             '0955555555',
      'email':             'ahmed@email.com',
      'birth_date':        '1995-03-20',
      'gender':            'male',
      'address':           'Damascus, Syria',
      'join_date':         '2024-01-10',
      'created_by':        adminId,
      'created_at':        now.toIso8601String(),
      'is_active':         1,
    });

    final member2Id = await db.insert('members', {
      'membership_number': 'GYM-002',
      'full_name':         'Lana Farouk',
      'phone':             '0966666666',
      'email':             'lana@email.com',
      'birth_date':        '1998-07-14',
      'gender':            'female',
      'address':           'Aleppo, Syria',
      'join_date':         '2024-02-01',
      'created_by':        receptionistId,
      'created_at':        now.toIso8601String(),
      'is_active':         1,
    });

    final member3Id = await db.insert('members', {
      'membership_number': 'GYM-003',
      'full_name':         'Omar Khalid',
      'phone':             '0977777777',
      'birth_date':        '1990-11-05',
      'gender':            'male',
      'join_date':         '2023-11-15',
      'created_by':        adminId,
      'created_at':        now.toIso8601String(),
      'is_active':         1,
    });

    final member4Id = await db.insert('members', {
      'membership_number': 'GYM-004',
      'full_name':         'Nour Ibrahim',
      'phone':             '0988888888',
      'email':             'nour@email.com',
      'birth_date':        '2000-05-22',
      'gender':            'female',
      'join_date':         '2024-03-01',
      'emergency_contact_name':  'Ibrahim Ali',
      'emergency_contact_phone': '0999999990',
      'created_by':        receptionistId,
      'created_at':        now.toIso8601String(),
      'is_active':         1,
    });

    final member5Id = await db.insert('members', {
      'membership_number': 'GYM-005',
      'full_name':         'Samir Yousef',
      'phone':             '0911122233',
      'gender':            'male',
      'birth_date':        '1985-09-30',
      'join_date':         '2023-06-01',
      'medical_notes':     'Knee injury - avoid heavy squats',
      'created_by':        adminId,
      'created_at':        now.toIso8601String(),
      'is_active':         1,
    });

    // ── Memberships ────────────────────────────────────────────
    // Active annual
    final ms1Id = await db.insert('memberships', {
      'member_id':          member1Id,
      'membership_type_id': annualId,
      'start_date':         '2024-01-10',
      'end_date':           '2025-01-10',
      'price_paid':         420.0,
      'payment_status':     'paid',
      'remaining_amount':   0,
      'created_by':         adminId,
      'created_at':         now.toIso8601String(),
      'is_active':          1,
    });

    // Active quarterly
    final ms2Id = await db.insert('memberships', {
      'member_id':          member2Id,
      'membership_type_id': quarterlyId,
      'start_date':         '2024-02-01',
      'end_date':           '2024-05-01',
      'price_paid':         130.0,
      'payment_status':     'paid',
      'remaining_amount':   0,
      'created_by':         receptionistId,
      'created_at':         now.toIso8601String(),
      'is_active':          1,
    });

    // Expired monthly
    final ms3Id = await db.insert('memberships', {
      'member_id':          member3Id,
      'membership_type_id': monthlyId,
      'start_date':         '2023-11-15',
      'end_date':           '2023-12-15',
      'price_paid':         50.0,
      'payment_status':     'paid',
      'remaining_amount':   0,
      'created_by':         adminId,
      'created_at':         now.toIso8601String(),
      'is_active':          1,
    });

    // Active semi-annual
    final ms4Id = await db.insert('memberships', {
      'member_id':          member4Id,
      'membership_type_id': semiAnnualId,
      'start_date':         '2024-03-01',
      'end_date':           '2024-09-01',
      'price_paid':         220.0,
      'discount_percentage':8.33,
      'discount_reason':    'Student discount',
      'payment_status':     'partial',
      'remaining_amount':   20.0,
      'created_by':         receptionistId,
      'created_at':         now.toIso8601String(),
      'is_active':          1,
    });

    // Active annual
    final ms5Id = await db.insert('memberships', {
      'member_id':          member5Id,
      'membership_type_id': annualId,
      'start_date':         '2023-06-01',
      'end_date':           '2024-06-01',
      'price_paid':         420.0,
      'payment_status':     'paid',
      'remaining_amount':   0,
      'created_by':         adminId,
      'created_at':         now.toIso8601String(),
      'is_active':          1,
    });

    // ── Payments ───────────────────────────────────────────────
    await db.insert('payments', {
      'membership_id':  ms1Id,
      'amount':         420.0,
      'payment_date':   '2024-01-10T10:00:00',
      'payment_method': 'cash',
      'created_by':     adminId,
      'created_at':     now.toIso8601String(),
    });

    await db.insert('payments', {
      'membership_id':  ms2Id,
      'amount':         130.0,
      'payment_date':   '2024-02-01T09:30:00',
      'payment_method': 'card',
      'created_by':     receptionistId,
      'created_at':     now.toIso8601String(),
    });

    await db.insert('payments', {
      'membership_id':  ms3Id,
      'amount':         50.0,
      'payment_date':   '2023-11-15T11:00:00',
      'payment_method': 'cash',
      'created_by':     adminId,
      'created_at':     now.toIso8601String(),
    });

    await db.insert('payments', {
      'membership_id':  ms4Id,
      'amount':         220.0,
      'payment_date':   '2024-03-01T14:00:00',
      'payment_method': 'bank_transfer',
      'notes':          'Partial payment - student discount applied',
      'created_by':     receptionistId,
      'created_at':     now.toIso8601String(),
    });

    await db.insert('payments', {
      'membership_id':  ms5Id,
      'amount':         420.0,
      'payment_date':   '2023-06-01T10:00:00',
      'payment_method': 'cash',
      'created_by':     adminId,
      'created_at':     now.toIso8601String(),
    });

    // ── Attendance ─────────────────────────────────────────────
    final today    = DateTime.now();
    final yesterday= today.subtract(const Duration(days: 1));
    final twoDaysAgo = today.subtract(const Duration(days: 2));

    await db.insert('attendance', {
      'member_id':      member1Id,
      'check_in_time':  DateTime(today.year, today.month, today.day, 8, 0).toIso8601String(),
      'check_out_time': DateTime(today.year, today.month, today.day, 10, 0).toIso8601String(),
      'recorded_by':    receptionistId,
      'created_at':     now.toIso8601String(),
    });

    await db.insert('attendance', {
      'member_id':      member2Id,
      'check_in_time':  DateTime(today.year, today.month, today.day, 9, 30).toIso8601String(),
      'recorded_by':    receptionistId,
      'created_at':     now.toIso8601String(),
    });

    await db.insert('attendance', {
      'member_id':      member4Id,
      'check_in_time':  DateTime(today.year, today.month, today.day, 7, 0).toIso8601String(),
      'check_out_time': DateTime(today.year, today.month, today.day, 8, 30).toIso8601String(),
      'recorded_by':    receptionistId,
      'created_at':     now.toIso8601String(),
    });

    await db.insert('attendance', {
      'member_id':      member1Id,
      'check_in_time':  DateTime(yesterday.year, yesterday.month, yesterday.day, 8, 0).toIso8601String(),
      'check_out_time': DateTime(yesterday.year, yesterday.month, yesterday.day, 9, 45).toIso8601String(),
      'recorded_by':    receptionistId,
      'created_at':     now.toIso8601String(),
    });

    await db.insert('attendance', {
      'member_id':      member5Id,
      'check_in_time':  DateTime(twoDaysAgo.year, twoDaysAgo.month, twoDaysAgo.day, 17, 0).toIso8601String(),
      'check_out_time': DateTime(twoDaysAgo.year, twoDaysAgo.month, twoDaysAgo.day, 18, 30).toIso8601String(),
      'recorded_by':    receptionistId,
      'created_at':     now.toIso8601String(),
    });

    // ── Training Sessions ──────────────────────────────────────
    await db.insert('training_sessions', {
      'coach_id':    coachId1,
      'member_id':   member1Id,
      'session_date':'${today.year}-${today.month.toString().padLeft(2,'0')}-${today.day.toString().padLeft(2,'0')}',
      'start_time':  '08:00',
      'end_time':    '09:00',
      'notes':       'Focus on chest and triceps',
      'is_completed':1,
      'created_at':  now.toIso8601String(),
    });

    await db.insert('training_sessions', {
      'coach_id':    coachId2,
      'member_id':   member4Id,
      'session_date':'${today.year}-${today.month.toString().padLeft(2,'0')}-${today.day.toString().padLeft(2,'0')}',
      'start_time':  '07:00',
      'end_time':    '08:00',
      'notes':       'Beginner yoga flow',
      'is_completed':1,
      'created_at':  now.toIso8601String(),
    });

    await db.insert('training_sessions', {
      'coach_id':    coachId1,
      'member_id':   member5Id,
      'session_date':'${now.add(const Duration(days: 1)).year}-${now.add(const Duration(days: 1)).month.toString().padLeft(2,'0')}-${now.add(const Duration(days: 1)).day.toString().padLeft(2,'0')}',
      'start_time':  '17:00',
      'end_time':    '18:00',
      'notes':       'Leg day - modified for knee injury',
      'is_completed':0,
      'created_at':  now.toIso8601String(),
    });
  }

  // ── Helpers ───────────────────────────────────────────────────
  Future<int> insert(String table, Map<String, dynamic> values) async {
    final db = await database;
    return db.insert(table, values, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> update(String table, Map<String, dynamic> values,
      String where, List<Object?> whereArgs) async {
    final db = await database;
    return db.update(table, values, where: where, whereArgs: whereArgs);
  }

  Future<int> delete(String table, String where, List<Object?> whereArgs) async {
    final db = await database;
    return db.delete(table, where: where, whereArgs: whereArgs);
  }

  Future<List<Map<String, dynamic>>> query(String table,
      {String? where,
      List<Object?>? whereArgs,
      String? orderBy,
      int? limit,
      String? columns}) async {
    final db = await database;
    return db.query(table,
        where: where,
        whereArgs: whereArgs,
        orderBy: orderBy,
        limit: limit);
  }

  Future<List<Map<String, dynamic>>> rawQuery(String sql,
      [List<Object?>? args]) async {
    final db = await database;
    return db.rawQuery(sql, args);
  }

  Future<int> rawUpdate(String sql, [List<Object?>? args]) async {
    final db = await database;
    return db.rawUpdate(sql, args);
  }
}
