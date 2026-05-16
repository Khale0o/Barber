import '../core/database/database_service.dart';

class ReportsRepository {
  const ReportsRepository(this._databaseService);

  final DatabaseService _databaseService;

  Future<double> getTodayRevenue() {
    final now = DateTime.now();
    return _sumInvoices(_startOfDay(now), _endOfDay(now));
  }

  Future<int> getTodayInvoiceCount() {
    final now = DateTime.now();
    return _countInvoices(_startOfDay(now), _endOfDay(now));
  }

  Future<double> getMonthRevenue(int month, int year) {
    return _sumInvoices(_startOfMonth(month, year), _endOfMonth(month, year));
  }

  Future<int> getMonthInvoiceCount(int month, int year) {
    return _countInvoices(_startOfMonth(month, year), _endOfMonth(month, year));
  }

  Future<double> getRevenueByDateRange(DateTime startDate, DateTime endDate) {
    return _sumInvoices(_startOfDay(startDate), _endOfDay(endDate));
  }

  Future<int> getInvoiceCountByDateRange(DateTime startDate, DateTime endDate) {
    return _countInvoices(_startOfDay(startDate), _endOfDay(endDate));
  }

  Future<double> getAverageInvoiceByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final revenue = await getRevenueByDateRange(startDate, endDate);
    final count = await getInvoiceCountByDateRange(startDate, endDate);
    return count == 0 ? 0 : revenue / count;
  }

  Future<List<PaymentMethodRevenueReport>> getRevenueByPaymentMethod(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final db = await _databaseService.database;
    final rows = await db.rawQuery(
      '''
      SELECT payment_method, SUM(total) AS total_sales, COUNT(*) AS invoice_count
      FROM invoices
      WHERE created_at >= ? AND created_at <= ?
      GROUP BY payment_method
      ORDER BY total_sales DESC
      ''',
      [_startOfDay(startDate), _endOfDay(endDate)],
    );
    return rows.map(PaymentMethodRevenueReport.fromMap).toList();
  }

  Future<BarberRevenueReport?> getTopBarber(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final rows = await getRevenueByBarber(startDate, endDate);
    return rows.isEmpty ? null : rows.first;
  }

  Future<ServiceRevenueReport?> getTopService(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final rows = await getRevenueByService(startDate, endDate);
    return rows.isEmpty ? null : rows.first;
  }

  Future<List<BarberRevenueReport>> getRevenueByBarber(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final db = await _databaseService.database;
    final rows = await db.rawQuery(
      '''
      SELECT barber_id, barber_name, SUM(total) AS total_sales, COUNT(*) AS invoice_count
      FROM invoices
      WHERE created_at >= ? AND created_at <= ?
      GROUP BY barber_id, barber_name
      ORDER BY total_sales DESC
      ''',
      [_startOfDay(startDate), _endOfDay(endDate)],
    );
    return rows.map(BarberRevenueReport.fromMap).toList();
  }

  Future<List<ServiceRevenueReport>> getRevenueByService(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final db = await _databaseService.database;
    final rows = await db.rawQuery(
      '''
      SELECT ii.service_id, ii.service_name, SUM(ii.quantity) AS quantity, SUM(ii.total) AS total_sales
      FROM invoice_items ii
      INNER JOIN invoices i ON i.id = ii.invoice_id
      WHERE i.created_at >= ? AND i.created_at <= ?
      GROUP BY ii.service_id, ii.service_name
      ORDER BY quantity DESC, total_sales DESC
      ''',
      [_startOfDay(startDate), _endOfDay(endDate)],
    );
    return rows.map(ServiceRevenueReport.fromMap).toList();
  }

  Future<BarberStatement> getBarberStatement(
    int barberId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final db = await _databaseService.database;
    final start = _startOfDay(startDate);
    final end = _endOfDay(endDate);

    final barberRows = await db.query(
      'barbers',
      where: 'id = ?',
      whereArgs: [barberId],
      limit: 1,
    );
    if (barberRows.isEmpty) {
      throw StateError('Barber not found.');
    }
    final barber = barberRows.first;

    final invoiceRows = await db.rawQuery(
      '''
      SELECT SUM(total) AS total_sales, COUNT(*) AS invoice_count
      FROM invoices
      WHERE barber_id = ? AND created_at >= ? AND created_at <= ?
      ''',
      [barberId, start, end],
    );
    final totalSales = _double(invoiceRows.first['total_sales']);
    final invoiceCount = _int(invoiceRows.first['invoice_count']);

    final advanceRows = await db.rawQuery(
      '''
      SELECT SUM(amount) AS total
      FROM staff_advances
      WHERE barber_id = ? AND created_at >= ? AND created_at <= ?
      ''',
      [barberId, start, end],
    );
    final deductionRows = await db.rawQuery(
      '''
      SELECT SUM(amount) AS total
      FROM staff_deductions
      WHERE barber_id = ? AND created_at >= ? AND created_at <= ?
      ''',
      [barberId, start, end],
    );

    final commissionType = barber['commission_type'] as String? ?? 'percentage';
    final commissionValue = _double(barber['commission_value']);
    final grossCommission = commissionType == 'percentage'
        ? totalSales * commissionValue / 100
        : invoiceCount * commissionValue;
    final advances = _double(advanceRows.first['total']);
    final deductions = _double(deductionRows.first['total']);

    return BarberStatement(
      barberName: barber['name'] as String? ?? '',
      totalSales: totalSales,
      invoiceCount: invoiceCount,
      commissionType: commissionType,
      commissionValue: commissionValue,
      grossCommission: grossCommission,
      totalAdvances: advances,
      totalDeductions: deductions,
      netPayable: grossCommission - advances - deductions,
    );
  }

  Future<double> _sumInvoices(String start, String end) async {
    final db = await _databaseService.database;
    final rows = await db.rawQuery(
      'SELECT SUM(total) AS total FROM invoices WHERE created_at >= ? AND created_at <= ?',
      [start, end],
    );
    return _double(rows.first['total']);
  }

  Future<int> _countInvoices(String start, String end) async {
    final db = await _databaseService.database;
    final rows = await db.rawQuery(
      'SELECT COUNT(*) AS count FROM invoices WHERE created_at >= ? AND created_at <= ?',
      [start, end],
    );
    return _int(rows.first['count']);
  }
}

class BarberRevenueReport {
  const BarberRevenueReport({
    required this.barberId,
    required this.barberName,
    required this.totalSales,
    required this.invoiceCount,
  });

  final int barberId;
  final String barberName;
  final double totalSales;
  final int invoiceCount;

  factory BarberRevenueReport.fromMap(Map<String, Object?> map) {
    return BarberRevenueReport(
      barberId: map['barber_id'] as int? ?? 0,
      barberName: map['barber_name'] as String? ?? '',
      totalSales: _double(map['total_sales']),
      invoiceCount: _int(map['invoice_count']),
    );
  }
}

class ServiceRevenueReport {
  const ServiceRevenueReport({
    required this.serviceId,
    required this.serviceName,
    required this.quantity,
    required this.totalSales,
  });

  final int serviceId;
  final String serviceName;
  final int quantity;
  final double totalSales;

  factory ServiceRevenueReport.fromMap(Map<String, Object?> map) {
    return ServiceRevenueReport(
      serviceId: map['service_id'] as int? ?? 0,
      serviceName: map['service_name'] as String? ?? '',
      quantity: _int(map['quantity']),
      totalSales: _double(map['total_sales']),
    );
  }
}

class PaymentMethodRevenueReport {
  const PaymentMethodRevenueReport({
    required this.paymentMethod,
    required this.totalSales,
    required this.invoiceCount,
  });

  final String paymentMethod;
  final double totalSales;
  final int invoiceCount;

  factory PaymentMethodRevenueReport.fromMap(Map<String, Object?> map) {
    return PaymentMethodRevenueReport(
      paymentMethod: map['payment_method'] as String? ?? '',
      totalSales: _double(map['total_sales']),
      invoiceCount: _int(map['invoice_count']),
    );
  }
}

class BarberStatement {
  const BarberStatement({
    required this.barberName,
    required this.totalSales,
    required this.invoiceCount,
    required this.commissionType,
    required this.commissionValue,
    required this.grossCommission,
    required this.totalAdvances,
    required this.totalDeductions,
    required this.netPayable,
  });

  final String barberName;
  final double totalSales;
  final int invoiceCount;
  final String commissionType;
  final double commissionValue;
  final double grossCommission;
  final double totalAdvances;
  final double totalDeductions;
  final double netPayable;
}

String _startOfDay(DateTime date) {
  return DateTime(date.year, date.month, date.day).toIso8601String();
}

String _endOfDay(DateTime date) {
  return DateTime(
    date.year,
    date.month,
    date.day,
    23,
    59,
    59,
    999,
  ).toIso8601String();
}

String _startOfMonth(int month, int year) {
  return DateTime(year, month).toIso8601String();
}

String _endOfMonth(int month, int year) {
  return DateTime(
    year,
    month + 1,
  ).subtract(const Duration(milliseconds: 1)).toIso8601String();
}

double _double(Object? value) {
  return (value as num?)?.toDouble() ?? 0;
}

int _int(Object? value) {
  return (value as num?)?.toInt() ?? 0;
}
