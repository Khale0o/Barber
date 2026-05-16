import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/app_settings.dart';
import '../models/invoice.dart';
import '../models/invoice_item.dart';

class PdfInvoiceService {
  const PdfInvoiceService._();

  static Future<void> printInvoice({
    required AppSettings? settings,
    required Invoice invoice,
    required List<InvoiceItem> items,
  }) async {
    await Printing.layoutPdf(
      name: invoice.invoiceNumber,
      onLayout: (_) =>
          buildInvoicePdf(settings: settings, invoice: invoice, items: items),
    );
  }

  static Future<Uint8List> buildInvoicePdf({
    required AppSettings? settings,
    required Invoice invoice,
    required List<InvoiceItem> items,
  }) async {
    final font = await _loadArabicFont();
    final document = pw.Document();
    final shopName = _fallback(settings?.shopName, 'صالون الرجولة');
    final shopPhone = _fallback(settings?.shopPhone, '01000000000');
    final shopAddress = _fallback(settings?.shopAddress, 'العنوان هنا');
    final footer = _fallback(settings?.invoiceFooter, 'شكرًا لزيارتكم');

    document.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        theme: pw.ThemeData.withFont(base: font, bold: font),
        textDirection: pw.TextDirection.rtl,
        build: (context) {
          return pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                pw.Text(
                  shopName,
                  textAlign: pw.TextAlign.center,
                  style: pw.TextStyle(
                    fontSize: 22,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 6),
                pw.Text(
                  '$shopPhone - $shopAddress',
                  textAlign: pw.TextAlign.center,
                  style: const pw.TextStyle(fontSize: 11),
                ),
                pw.Divider(height: 28),
                _infoRow('رقم الفاتورة', invoice.invoiceNumber),
                _infoRow('التاريخ', _dateTime(invoice.createdAt)),
                _infoRow('الحلاق', invoice.barberName),
                if (invoice.customerName?.trim().isNotEmpty ?? false)
                  _infoRow('العميل', invoice.customerName!),
                _infoRow('طريقة الدفع', invoice.paymentMethod),
                pw.SizedBox(height: 18),
                _itemsTable(items),
                pw.SizedBox(height: 16),
                _totalRow('الإجمالي', invoice.subtotal),
                _totalRow('الخصم', invoice.discount),
                pw.Divider(height: 18),
                _totalRow('الصافي', invoice.total, isTotal: true),
                if (invoice.notes?.trim().isNotEmpty ?? false) ...[
                  pw.SizedBox(height: 16),
                  pw.Text(
                    'ملاحظات',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(invoice.notes!),
                ],
                pw.Spacer(),
                pw.Divider(),
                pw.Text(
                  footer,
                  textAlign: pw.TextAlign.center,
                  style: const pw.TextStyle(fontSize: 12),
                ),
              ],
            ),
          );
        },
      ),
    );

    return document.save();
  }

  static pw.Widget _itemsTable(List<InvoiceItem> items) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
      columnWidths: const {
        0: pw.FlexColumnWidth(3),
        1: pw.FlexColumnWidth(1.4),
        2: pw.FlexColumnWidth(1),
        3: pw.FlexColumnWidth(1.4),
      },
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey200),
          children: [
            _cell('اسم الخدمة', isHeader: true),
            _cell('السعر', isHeader: true),
            _cell('الكمية', isHeader: true),
            _cell('الإجمالي', isHeader: true),
          ],
        ),
        ...items.map(
          (item) => pw.TableRow(
            children: [
              _cell(item.serviceName),
              _cell(_money(item.price)),
              _cell('${item.quantity}'),
              _cell(_money(item.total)),
            ],
          ),
        ),
      ],
    );
  }

  static pw.Widget _cell(String text, {bool isHeader = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        textAlign: pw.TextAlign.center,
        style: pw.TextStyle(
          fontSize: 10,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }

  static pw.Widget _infoRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 3),
      child: pw.Row(
        children: [
          pw.Text(
            '$label: ',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.Expanded(child: pw.Text(value)),
        ],
      ),
    );
  }

  static pw.Widget _totalRow(
    String label,
    double value, {
    bool isTotal = false,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 3),
      child: pw.Row(
        children: [
          pw.Expanded(
            child: pw.Text(
              label,
              style: pw.TextStyle(
                fontSize: isTotal ? 14 : 11,
                fontWeight: isTotal ? pw.FontWeight.bold : pw.FontWeight.normal,
              ),
            ),
          ),
          pw.Text(
            _money(value),
            style: pw.TextStyle(
              fontSize: isTotal ? 14 : 11,
              fontWeight: isTotal ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  static Future<pw.Font> _loadArabicFont() async {
    // Replace assets/fonts/arabic.ttf with Cairo or Amiri if desired.
    // The asset must remain local because the Windows app is offline-first.
    final data = await rootBundle.load('assets/fonts/arabic.ttf');
    return pw.Font.ttf(data);
  }

  static String _fallback(String? value, String fallback) {
    final trimmed = value?.trim() ?? '';
    return trimmed.isEmpty ? fallback : trimmed;
  }

  static String _dateTime(String? value) {
    final date = value == null ? null : DateTime.tryParse(value);
    if (date == null) {
      return value ?? '';
    }

    return DateFormat('yyyy/MM/dd - HH:mm').format(date);
  }

  static String _money(double value) {
    return '${value.toStringAsFixed(2)} ج.م';
  }
}
