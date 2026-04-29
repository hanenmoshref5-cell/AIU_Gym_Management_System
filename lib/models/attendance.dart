class AttendanceModel {
  final int?     id;
  final int      memberId;
  final DateTime checkInTime;
  final DateTime? checkOutTime;
  final String?  notes;
  final int?     recordedBy;
  final DateTime createdAt;

  // ── Joined fields ─────────────────────────────────────────────
  final String?  memberName;
  final String?  membershipNumber;
  final String?  memberPhoto;
  final String?  recordedByName;

  const AttendanceModel({
    this.id,
    required this.memberId,
    required this.checkInTime,
    this.checkOutTime,
    this.notes,
    this.recordedBy,
    required this.createdAt,
    this.memberName,
    this.membershipNumber,
    this.memberPhoto,
    this.recordedByName,
  });

  bool get isCheckedOut => checkOutTime != null;

  Duration? get duration {
    if (checkOutTime == null) return null;
    return checkOutTime!.difference(checkInTime);
  }

  factory AttendanceModel.fromMap(Map<String, dynamic> map) => AttendanceModel(
        id:               map['id'] as int?,
        memberId:         map['member_id'] as int,
        checkInTime:      DateTime.parse(map['check_in_time'] as String),
        checkOutTime:     map['check_out_time'] != null
            ? DateTime.tryParse(map['check_out_time'] as String)
            : null,
        notes:            map['notes'] as String?,
        recordedBy:       map['recorded_by'] as int?,
        createdAt:        DateTime.parse(map['created_at'] as String),
        memberName:       map['member_name'] as String?,
        membershipNumber: map['membership_number'] as String?,
        memberPhoto:      map['photo_path'] as String?,
        recordedByName:   map['recorded_by_name'] as String?,
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'member_id':      memberId,
        'check_in_time':  checkInTime.toIso8601String(),
        'check_out_time': checkOutTime?.toIso8601String(),
        'notes':          notes,
        'recorded_by':    recordedBy,
        'created_at':     createdAt.toIso8601String(),
      };

  AttendanceModel copyWith({DateTime? checkOutTime, String? notes}) =>
      AttendanceModel(
        id:               id,
        memberId:         memberId,
        checkInTime:      checkInTime,
        checkOutTime:     checkOutTime ?? this.checkOutTime,
        notes:            notes        ?? this.notes,
        recordedBy:       recordedBy,
        createdAt:        createdAt,
        memberName:       memberName,
        membershipNumber: membershipNumber,
        memberPhoto:      memberPhoto,
        recordedByName:   recordedByName,
      );
}
