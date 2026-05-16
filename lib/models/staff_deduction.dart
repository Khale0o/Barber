class StaffDeduction {
  const StaffDeduction({
    this.id,
    required this.barberId,
    required this.barberName,
    required this.amount,
    this.reason,
    this.createdAt,
  });

  final int? id;
  final int barberId;
  final String barberName;
  final double amount;
  final String? reason;
  final String? createdAt;

  factory StaffDeduction.fromMap(Map<String, Object?> map) {
    return StaffDeduction(
      id: map['id'] as int?,
      barberId: map['barber_id'] as int? ?? 0,
      barberName: map['barber_name'] as String? ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0,
      reason: map['reason'] as String?,
      createdAt: map['created_at'] as String?,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'barber_id': barberId,
      'barber_name': barberName,
      'amount': amount,
      'reason': reason,
      'created_at': createdAt,
    };
  }
}
