class UserModel {
  final int?     id;
  final String   username;
  final String   password;
  final String   fullName;
  final String?  email;
  final String?  phone;
  final String   userType;       // admin | receptionist | coach
  final String?  profileImage;
  final DateTime createdAt;
  final DateTime? lastLogin;
  final bool     isActive;

  const UserModel({
    this.id,
    required this.username,
    required this.password,
    required this.fullName,
    this.email,
    this.phone,
    required this.userType,
    this.profileImage,
    required this.createdAt,
    this.lastLogin,
    this.isActive = true,
  });

  // ── Helpers ───────────────────────────────────────────────────
  bool get isAdmin        => userType == 'admin';
  bool get isReceptionist => userType == 'receptionist';
  bool get isCoach        => userType == 'coach';

  // ── From DB Map ───────────────────────────────────────────────
  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
        id:           map['id'] as int?,
        username:     map['username'] as String,
        password:     map['password'] as String,
        fullName:     map['full_name'] as String,
        email:        map['email'] as String?,
        phone:        map['phone'] as String?,
        userType:     map['user_type'] as String,
        profileImage: map['profile_image'] as String?,
        createdAt:    DateTime.parse(map['created_at'] as String),
        lastLogin:    map['last_login'] != null
            ? DateTime.parse(map['last_login'] as String)
            : null,
        isActive:     (map['is_active'] as int? ?? 1) == 1,
      );

  // ── To DB Map ─────────────────────────────────────────────────
  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'username':      username,
        'password':      password,
        'full_name':     fullName,
        'email':         email,
        'phone':         phone,
        'user_type':     userType,
        'profile_image': profileImage,
        'created_at':    createdAt.toIso8601String(),
        'last_login':    lastLogin?.toIso8601String(),
        'is_active':     isActive ? 1 : 0,
      };

  UserModel copyWith({
    int?      id,
    String?   username,
    String?   password,
    String?   fullName,
    String?   email,
    String?   phone,
    String?   userType,
    String?   profileImage,
    DateTime? createdAt,
    DateTime? lastLogin,
    bool?     isActive,
  }) =>
      UserModel(
        id:           id           ?? this.id,
        username:     username     ?? this.username,
        password:     password     ?? this.password,
        fullName:     fullName     ?? this.fullName,
        email:        email        ?? this.email,
        phone:        phone        ?? this.phone,
        userType:     userType     ?? this.userType,
        profileImage: profileImage ?? this.profileImage,
        createdAt:    createdAt    ?? this.createdAt,
        lastLogin:    lastLogin    ?? this.lastLogin,
        isActive:     isActive     ?? this.isActive,
      );
}
