class TrainingSessionModel {
  final int?     id;
  final int      coachId;
  final int      memberId;
  final DateTime sessionDate;
  final String?  startTime;
  final String?  endTime;
  final String?  notes;
  final bool     isCompleted;
  final DateTime createdAt;

  // ── Joined fields ─────────────────────────────────────────────
  final String?  coachName;
  final String?  memberName;
  final String?  membershipNumber;

  const TrainingSessionModel({
    this.id,
    required this.coachId,
    required this.memberId,
    required this.sessionDate,
    this.startTime,
    this.endTime,
    this.notes,
    this.isCompleted = false,
    required this.createdAt,
    this.coachName,
    this.memberName,
    this.membershipNumber,
  });

  factory TrainingSessionModel.fromMap(Map<String, dynamic> map) =>
      TrainingSessionModel(
        id:               map['id'] as int?,
        coachId:          map['coach_id'] as int,
        memberId:         map['member_id'] as int,
        sessionDate:      DateTime.parse(map['session_date'] as String),
        startTime:        map['start_time'] as String?,
        endTime:          map['end_time'] as String?,
        notes:            map['notes'] as String?,
        isCompleted:      (map['is_completed'] as int? ?? 0) == 1,
        createdAt:        DateTime.parse(map['created_at'] as String),
        coachName:        map['coach_name'] as String?,
        memberName:       map['member_name'] as String?,
        membershipNumber: map['membership_number'] as String?,
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'coach_id':    coachId,
        'member_id':   memberId,
        'session_date':'${sessionDate.year}-${sessionDate.month.toString().padLeft(2,'0')}-${sessionDate.day.toString().padLeft(2,'0')}',
        'start_time':  startTime,
        'end_time':    endTime,
        'notes':       notes,
        'is_completed':isCompleted ? 1 : 0,
        'created_at':  createdAt.toIso8601String(),
      };

  TrainingSessionModel copyWith({bool? isCompleted, String? notes}) =>
      TrainingSessionModel(
        id:               id,
        coachId:          coachId,
        memberId:         memberId,
        sessionDate:      sessionDate,
        startTime:        startTime,
        endTime:          endTime,
        notes:            notes        ?? this.notes,
        isCompleted:      isCompleted  ?? this.isCompleted,
        createdAt:        createdAt,
        coachName:        coachName,
        memberName:       memberName,
        membershipNumber: membershipNumber,
      );
}
