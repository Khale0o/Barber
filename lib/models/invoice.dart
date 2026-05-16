class Invoice {
  const Invoice({
    this.id,
    required this.invoiceNumber,
    this.customerName,
    required this.barberId,
    required this.barberName,
    required this.subtotal,
    required this.discount,
    required this.total,
    required this.paymentMethod,
    this.notes,
    this.createdAt,
    this.updatedAt,
  });

  final int? id;
  final String invoiceNumber;
  final String? customerName;
  final int barberId;
  final String barberName;
  final double subtotal;
  final double discount;
  final double total;
  final String paymentMethod;
  final String? notes;
  final String? createdAt;
  final String? updatedAt;

  factory Invoice.fromMap(Map<String, Object?> map) {
    return Invoice(
      id: map['id'] as int?,
      invoiceNumber: map['invoice_number'] as String? ?? '',
      customerName: map['customer_name'] as String?,
      barberId: map['barber_id'] as int? ?? 0,
      barberName: map['barber_name'] as String? ?? '',
      subtotal: (map['subtotal'] as num?)?.toDouble() ?? 0,
      discount: (map['discount'] as num?)?.toDouble() ?? 0,
      total: (map['total'] as num?)?.toDouble() ?? 0,
      paymentMethod: map['payment_method'] as String? ?? '',
      notes: map['notes'] as String?,
      createdAt: map['created_at'] as String?,
      updatedAt: map['updated_at'] as String?,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'invoice_number': invoiceNumber,
      'customer_name': customerName,
      'barber_id': barberId,
      'barber_name': barberName,
      'subtotal': subtotal,
      'discount': discount,
      'total': total,
      'payment_method': paymentMethod,
      'notes': notes,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  Invoice copyWith({
    int? id,
    String? invoiceNumber,
    String? customerName,
    int? barberId,
    String? barberName,
    double? subtotal,
    double? discount,
    double? total,
    String? paymentMethod,
    String? notes,
    String? createdAt,
    String? updatedAt,
  }) {
    return Invoice(
      id: id ?? this.id,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      customerName: customerName ?? this.customerName,
      barberId: barberId ?? this.barberId,
      barberName: barberName ?? this.barberName,
      subtotal: subtotal ?? this.subtotal,
      discount: discount ?? this.discount,
      total: total ?? this.total,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
