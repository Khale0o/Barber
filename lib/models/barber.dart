class Barber {
  const Barber({
    this.id,
    required this.name,
    required this.phone,
    required this.commissionType,
    required this.commissionValue,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  });

  final int? id;
  final String name;
  final String phone;
  final String commissionType;
  final double commissionValue;
  final bool isActive;
  final String? createdAt;
  final String? updatedAt;

  factory Barber.fromMap(Map<String, Object?> map) {
    return Barber(
      id: map['id'] as int?,
      name: map['name'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      commissionType: map['commission_type'] as String? ?? 'percentage',
      commissionValue: (map['commission_value'] as num?)?.toDouble() ?? 0,
      isActive: (map['is_active'] as int? ?? 1) == 1,
      createdAt: map['created_at'] as String?,
      updatedAt: map['updated_at'] as String?,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'phone': phone,
      'commission_type': commissionType,
      'commission_value': commissionValue,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  Barber copyWith({
    int? id,
    String? name,
    String? phone,
    String? commissionType,
    double? commissionValue,
    bool? isActive,
    String? createdAt,
    String? updatedAt,
  }) {
    return Barber(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      commissionType: commissionType ?? this.commissionType,
      commissionValue: commissionValue ?? this.commissionValue,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
