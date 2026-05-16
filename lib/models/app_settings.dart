class AppSettings {
  const AppSettings({
    required this.id,
    required this.shopName,
    required this.shopPhone,
    required this.shopAddress,
    required this.invoiceFooter,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String shopName;
  final String shopPhone;
  final String shopAddress;
  final String invoiceFooter;
  final String createdAt;
  final String updatedAt;

  factory AppSettings.fromMap(Map<String, Object?> map) {
    return AppSettings(
      id: map['id'] as int,
      shopName: map['shop_name'] as String? ?? '',
      shopPhone: map['shop_phone'] as String? ?? '',
      shopAddress: map['shop_address'] as String? ?? '',
      invoiceFooter: map['invoice_footer'] as String? ?? '',
      createdAt: map['created_at'] as String? ?? '',
      updatedAt: map['updated_at'] as String? ?? '',
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'shop_name': shopName,
      'shop_phone': shopPhone,
      'shop_address': shopAddress,
      'invoice_footer': invoiceFooter,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  AppSettings copyWith({
    String? shopName,
    String? shopPhone,
    String? shopAddress,
    String? invoiceFooter,
    String? updatedAt,
  }) {
    return AppSettings(
      id: id,
      shopName: shopName ?? this.shopName,
      shopPhone: shopPhone ?? this.shopPhone,
      shopAddress: shopAddress ?? this.shopAddress,
      invoiceFooter: invoiceFooter ?? this.invoiceFooter,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
