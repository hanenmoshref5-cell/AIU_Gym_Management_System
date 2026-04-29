class PaymentModel {
  final int?     id;
  final int      membershipId;
  final double   amount;
  final DateTime paymentDate;
  final String   paymentMethod;  // cash | card | bank_transfer
  final String?  notes;
  final int?     createdBy;
  final DateTime createdAt;

  // ── Joined fields ─────────────────────────────────────────────
  final String?  memberName;
  final String?  membershipTypeName;
  final String?  membershipNumber;
  final String?  createdByName;

  const PaymentModel({
    this.id,
    required this.membershipId,
    required this.amount,
    required this.paymentDate,
    required this.paymentMethod,
    this.notes,
    this.createdBy,
    required this.createdAt,
    this.memberName,
    this.membershipTypeName,
    this.membershipNumber,
    this.createdByName,
  });

  factory PaymentModel.fromMap(Map<String, dynamic> map) => PaymentModel(
        id:                 map['id'] as int?,
        membershipId:       map['membership_id'] as int,
        amount:             (map['amount'] as num).toDouble(),
        paymentDate:        DateTime.parse(map['payment_date'] as String),
        paymentMethod:      map['payment_method'] as String,
        notes:              map['notes'] as String?,
        createdBy:          map['created_by'] as int?,
        createdAt:          DateTime.parse(map['created_at'] as String),
        memberName:         map['member_name'] as String?,
        membershipTypeName: map['type_name'] as String?,
        membershipNumber:   map['membership_number'] as String?,
        createdByName:      map['created_by_name'] as String?,
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'membership_id':  membershipId,
        'amount':         amount,
        'payment_date':   paymentDate.toIso8601String(),
        'payment_method': paymentMethod,
        'notes':          notes,
        'created_by':     createdBy,
        'created_at':     createdAt.toIso8601String(),
      };
}
