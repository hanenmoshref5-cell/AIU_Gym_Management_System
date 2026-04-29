class CoachModel {
  final int?    id;
  final int     userId;
  final String? specialization;
  final DateTime? hireDate;
  final double? salary;
  final String? certification;
  final bool    isActive;

  // ── Joined from users table ───────────────────────────────────
  final String? fullName;
  final String? email;
  final String? phone;
  final String? profileImage;
  final String? username;

  const CoachModel({
    this.id,
    required this.userId,
    this.specialization,
    this.hireDate,
    this.salary,
    this.certification,
    this.isActive = true,
    this.fullName,
    this.email,
    this.phone,
    this.profileImage,
    this.username,
  });

  factory CoachModel.fromMap(Map<String, dynamic> map) => CoachModel(
        id:             map['id'] as int?,
        userId:         map['user_id'] as int,
        specialization: map['specialization'] as String?,
        hireDate:       map['hire_date'] != null
            ? DateTime.tryParse(map['hire_date'] as String)
            : null,
        salary:         map['salary'] != null
            ? (map['salary'] as num).toDouble()
            : null,
        certification:  map['certification'] as String?,
        isActive:       (map['is_active'] as int? ?? 1) == 1,
        fullName:       map['full_name'] as String?,
        email:          map['email'] as String?,
        phone:          map['phone'] as String?,
        profileImage:   map['profile_image'] as String?,
        username:       map['username'] as String?,
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'user_id':        userId,
        'specialization': specialization,
        'hire_date':      hireDate != null
            ? '${hireDate!.year}-${hireDate!.month.toString().padLeft(2,'0')}-${hireDate!.day.toString().padLeft(2,'0')}'
            : null,
        'salary':         salary,
        'certification':  certification,
        'is_active':      isActive ? 1 : 0,
      };
}
