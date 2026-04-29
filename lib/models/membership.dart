class MembershipModel {
  final int?     id;
  final int      memberId;
  final int      membershipTypeId;
  final DateTime startDate;
  final DateTime endDate;
  final double   pricePaid;
  final double   discountPercentage;
  final String?  discountReason;
  final String   paymentStatus;   // paid | partial | pending
  final double   remainingAmount;
  final String?  notes;
  final int?     createdBy;
  final DateTime createdAt;
  final bool     isActive;

  // ── Joined fields (from queries) ──────────────────────────────
  final String?  memberName;
  final String?  membershipTypeName;
  final String?  memberPhone;
  final String?  membershipNumber;

  const MembershipModel({
    this.id,
    required this.memberId,
    required this.membershipTypeId,
    required this.startDate,
    required this.endDate,
    required this.pricePaid,
    this.discountPercentage = 0,
    this.discountReason,
    this.paymentStatus = 'paid',
    this.remainingAmount = 0,
    this.notes,
    this.createdBy,
    required this.createdAt,
    this.isActive = true,
    this.memberName,
    this.membershipTypeName,
    this.memberPhone,
    this.membershipNumber,
  });

  bool get isExpired  => DateTime.now().isAfter(endDate);
  bool get isCurrent  => isActive && !isExpired;

  String get status {
    if (!isActive)  return 'cancelled';
    if (isExpired)  return 'expired';
    return 'active';
  }

  factory MembershipModel.fromMap(Map<String, dynamic> map) => MembershipModel(
        id:                 map['id'] as int?,
        memberId:           map['member_id'] as int,
        membershipTypeId:   map['membership_type_id'] as int,
        startDate:          DateTime.parse(map['start_date'] as String),
        endDate:            DateTime.parse(map['end_date'] as String),
        pricePaid:          (map['price_paid'] as num).toDouble(),
        discountPercentage: (map['discount_percentage'] as num? ?? 0).toDouble(),
        discountReason:     map['discount_reason'] as String?,
        paymentStatus:      map['payment_status'] as String? ?? 'paid',
        remainingAmount:    (map['remaining_amount'] as num? ?? 0).toDouble(),
        notes:              map['notes'] as String?,
        createdBy:          map['created_by'] as int?,
        createdAt:          DateTime.parse(map['created_at'] as String),
        isActive:           (map['is_active'] as int? ?? 1) == 1,
        memberName:         map['member_name'] as String?,
        membershipTypeName: map['type_name'] as String?,
        memberPhone:        map['member_phone'] as String?,
        membershipNumber:   map['membership_number'] as String?,
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'member_id':            memberId,
        'membership_type_id':   membershipTypeId,
        'start_date':           '${startDate.year}-${startDate.month.toString().padLeft(2,'0')}-${startDate.day.toString().padLeft(2,'0')}',
        'end_date':             '${endDate.year}-${endDate.month.toString().padLeft(2,'0')}-${endDate.day.toString().padLeft(2,'0')}',
        'price_paid':           pricePaid,
        'discount_percentage':  discountPercentage,
        'discount_reason':      discountReason,
        'payment_status':       paymentStatus,
        'remaining_amount':     remainingAmount,
        'notes':                notes,
        'created_by':           createdBy,
        'created_at':           createdAt.toIso8601String(),
        'is_active':            isActive ? 1 : 0,
      };
}
