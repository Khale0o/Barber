class InvoiceItem {
  const InvoiceItem({
    this.id,
    this.invoiceId,
    required this.serviceId,
    required this.serviceName,
    required this.price,
    required this.quantity,
    required this.total,
    this.createdAt,
  });

  final int? id;
  final int? invoiceId;
  final int serviceId;
  final String serviceName;
  final double price;
  final int quantity;
  final double total;
  final String? createdAt;

  factory InvoiceItem.fromMap(Map<String, Object?> map) {
    return InvoiceItem(
      id: map['id'] as int?,
      invoiceId: map['invoice_id'] as int?,
      serviceId: map['service_id'] as int? ?? 0,
      serviceName: map['service_name'] as String? ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0,
      quantity: map['quantity'] as int? ?? 1,
      total: (map['total'] as num?)?.toDouble() ?? 0,
      createdAt: map['created_at'] as String?,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      if (invoiceId != null) 'invoice_id': invoiceId,
      'service_id': serviceId,
      'service_name': serviceName,
      'price': price,
      'quantity': quantity,
      'total': total,
      'created_at': createdAt,
    };
  }

  InvoiceItem copyWith({int? id, int? invoiceId, String? createdAt}) {
    return InvoiceItem(
      id: id ?? this.id,
      invoiceId: invoiceId ?? this.invoiceId,
      serviceId: serviceId,
      serviceName: serviceName,
      price: price,
      quantity: quantity,
      total: total,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
