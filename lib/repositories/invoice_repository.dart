import 'package:intl/intl.dart';

import '../core/database/database_service.dart';
import '../models/invoice.dart';
import '../models/invoice_item.dart';

class InvoiceRepository {
  const InvoiceRepository(this._databaseService);

  final DatabaseService _databaseService;

  Future<int> createInvoice(Invoice invoice, List<InvoiceItem> items) async {
    final db = await _databaseService.database;
    final now = DateTime.now().toIso8601String();

    return db.transaction((txn) async {
      final invoiceId = await txn.insert(
        'invoices',
        invoice.copyWith(createdAt: now, updatedAt: now).toMap()..remove('id'),
      );

      for (final item in items) {
        await txn.insert(
          'invoice_items',
          item.copyWith(invoiceId: invoiceId, createdAt: now).toMap()
            ..remove('id'),
        );
      }

      return invoiceId;
    });
  }

  Future<List<Invoice>> getInvoices() async {
    final db = await _databaseService.database;
    final rows = await db.query(
      'invoices',
      orderBy: 'created_at DESC, id DESC',
    );
    return rows.map(Invoice.fromMap).toList();
  }

  Future<Invoice?> getInvoiceById(int id) async {
    final db = await _databaseService.database;
    final rows = await db.query(
      'invoices',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }

    return Invoice.fromMap(rows.first);
  }

  Future<List<InvoiceItem>> getInvoiceItems(int invoiceId) async {
    final db = await _databaseService.database;
    final rows = await db.query(
      'invoice_items',
      where: 'invoice_id = ?',
      whereArgs: [invoiceId],
      orderBy: 'id ASC',
    );

    return rows.map(InvoiceItem.fromMap).toList();
  }

  Future<List<Invoice>> getInvoicesByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final db = await _databaseService.database;
    final start = DateTime(
      startDate.year,
      startDate.month,
      startDate.day,
    ).toIso8601String();
    final end = DateTime(
      endDate.year,
      endDate.month,
      endDate.day,
      23,
      59,
      59,
      999,
    ).toIso8601String();
    final rows = await db.query(
      'invoices',
      where: 'created_at >= ? AND created_at <= ?',
      whereArgs: [start, end],
      orderBy: 'created_at DESC, id DESC',
    );

    return rows.map(Invoice.fromMap).toList();
  }

  Future<String> generateNextInvoiceNumber() async {
    final db = await _databaseService.database;
    final datePart = DateFormat('yyyyMMdd').format(DateTime.now());
    final prefix = 'INV-$datePart-';
    final rows = await db.query(
      'invoices',
      columns: ['invoice_number'],
      where: 'invoice_number LIKE ?',
      whereArgs: ['$prefix%'],
      orderBy: 'invoice_number DESC',
      limit: 1,
    );

    var nextNumber = 1;
    if (rows.isNotEmpty) {
      final lastNumber = rows.first['invoice_number'] as String;
      final sequence = int.tryParse(lastNumber.split('-').last) ?? 0;
      nextNumber = sequence + 1;
    }

    return '$prefix${nextNumber.toString().padLeft(4, '0')}';
  }
}
