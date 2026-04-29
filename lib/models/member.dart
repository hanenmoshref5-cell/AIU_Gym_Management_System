class MemberModel {
  final int?     id;
  final String   membershipNumber;
  final String   fullName;
  final String   phone;
  final String?  alternatePhone;
  final String?  email;
  final DateTime? birthDate;
  final String?  gender;           // male | female
  final String?  address;
  final String?  emergencyContactName;
  final String?  emergencyContactPhone;
  final String?  medicalNotes;
  final String?  photoPath;
  final DateTime joinDate;
  final int?     createdBy;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool     isActive;

  const MemberModel({
    this.id,
    required this.membershipNumber,
    required this.fullName,
    required this.phone,
    this.alternatePhone,
    this.email,
    this.birthDate,
    this.gender,
    this.address,
    this.emergencyContactName,
    this.emergencyContactPhone,
    this.medicalNotes,
    this.photoPath,
    required this.joinDate,
    this.createdBy,
    required this.createdAt,
    this.updatedAt,
    this.isActive = true,
  });

  factory MemberModel.fromMap(Map<String, dynamic> map) => MemberModel(
        id:                   map['id'] as int?,
        membershipNumber:     map['membership_number'] as String,
        fullName:             map['full_name'] as String,
        phone:                map['phone'] as String,
        alternatePhone:       map['alternate_phone'] as String?,
        email:                map['email'] as String?,
        birthDate:            map['birth_date'] != null
            ? DateTime.tryParse(map['birth_date'] as String)
            : null,
        gender:               map['gender'] as String?,
        address:              map['address'] as String?,
        emergencyContactName: map['emergency_contact_name'] as String?,
        emergencyContactPhone:map['emergency_contact_phone'] as String?,
        medicalNotes:         map['medical_notes'] as String?,
        photoPath:            map['photo_path'] as String?,
        joinDate:             DateTime.parse(map['join_date'] as String),
        createdBy:            map['created_by'] as int?,
        createdAt:            DateTime.parse(map['created_at'] as String),
        updatedAt:            map['updated_at'] != null
            ? DateTime.tryParse(map['updated_at'] as String)
            : null,
        isActive:             (map['is_active'] as int? ?? 1) == 1,
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'membership_number':      membershipNumber,
        'full_name':              fullName,
        'phone':                  phone,
        'alternate_phone':        alternatePhone,
        'email':                  email,
        'birth_date':             birthDate != null
            ? '${birthDate!.year}-${birthDate!.month.toString().padLeft(2,'0')}-${birthDate!.day.toString().padLeft(2,'0')}'
            : null,
        'gender':                 gender,
        'address':                address,
        'emergency_contact_name': emergencyContactName,
        'emergency_contact_phone':emergencyContactPhone,
        'medical_notes':          medicalNotes,
        'photo_path':             photoPath,
        'join_date':
            '${joinDate.year}-${joinDate.month.toString().padLeft(2,'0')}-${joinDate.day.toString().padLeft(2,'0')}',
        'created_by':             createdBy,
        'created_at':             createdAt.toIso8601String(),
        'updated_at':             updatedAt?.toIso8601String(),
        'is_active':              isActive ? 1 : 0,
      };

  MemberModel copyWith({
    int?      id,
    String?   membershipNumber,
    String?   fullName,
    String?   phone,
    String?   alternatePhone,
    String?   email,
    DateTime? birthDate,
    String?   gender,
    String?   address,
    String?   emergencyContactName,
    String?   emergencyContactPhone,
    String?   medicalNotes,
    String?   photoPath,
    DateTime? joinDate,
    int?      createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool?     isActive,
  }) =>
      MemberModel(
        id:                   id                   ?? this.id,
        membershipNumber:     membershipNumber     ?? this.membershipNumber,
        fullName:             fullName             ?? this.fullName,
        phone:                phone                ?? this.phone,
        alternatePhone:       alternatePhone       ?? this.alternatePhone,
        email:                email                ?? this.email,
        birthDate:            birthDate            ?? this.birthDate,
        gender:               gender               ?? this.gender,
        address:              address              ?? this.address,
        emergencyContactName: emergencyContactName ?? this.emergencyContactName,
        emergencyContactPhone:emergencyContactPhone?? this.emergencyContactPhone,
        medicalNotes:         medicalNotes         ?? this.medicalNotes,
        photoPath:            photoPath            ?? this.photoPath,
        joinDate:             joinDate             ?? this.joinDate,
        createdBy:            createdBy            ?? this.createdBy,
        createdAt:            createdAt            ?? this.createdAt,
        updatedAt:            updatedAt            ?? this.updatedAt,
        isActive:             isActive             ?? this.isActive,
      );
}
