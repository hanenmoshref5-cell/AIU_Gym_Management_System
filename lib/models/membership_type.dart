class MembershipTypeModel {
  final int?   id;
  final String name;
  final int    durationDays;
  final double price;
  final String? description;
  final int?   maxSessionsPerWeek;
  final bool   includesCoaching;
  final bool   isActive;

  const MembershipTypeModel({
    this.id,
    required this.name,
    required this.durationDays,
    required this.price,
    this.description,
    this.maxSessionsPerWeek,
    this.includesCoaching = false,
    this.isActive = true,
  });

  factory MembershipTypeModel.fromMap(Map<String, dynamic> map) =>
      MembershipTypeModel(
        id:                 map['id'] as int?,
        name:               map['name'] as String,
        durationDays:       map['duration_days'] as int,
        price:              (map['price'] as num).toDouble(),
        description:        map['description'] as String?,
        maxSessionsPerWeek: map['max_sessions_per_week'] as int?,
        includesCoaching:   (map['includes_coaching'] as int? ?? 0) == 1,
        isActive:           (map['is_active'] as int? ?? 1) == 1,
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'name':                  name,
        'duration_days':         durationDays,
        'price':                 price,
        'description':           description,
        'max_sessions_per_week': maxSessionsPerWeek,
        'includes_coaching':     includesCoaching ? 1 : 0,
        'is_active':             isActive ? 1 : 0,
      };

  MembershipTypeModel copyWith({
    int?    id,
    String? name,
    int?    durationDays,
    double? price,
    String? description,
    int?    maxSessionsPerWeek,
    bool?   includesCoaching,
    bool?   isActive,
  }) =>
      MembershipTypeModel(
        id:                 id                 ?? this.id,
        name:               name               ?? this.name,
        durationDays:       durationDays       ?? this.durationDays,
        price:              price              ?? this.price,
        description:        description        ?? this.description,
        maxSessionsPerWeek: maxSessionsPerWeek ?? this.maxSessionsPerWeek,
        includesCoaching:   includesCoaching   ?? this.includesCoaching,
        isActive:           isActive           ?? this.isActive,
      );
}
