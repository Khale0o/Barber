import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../../models/app_settings.dart';
import '../../models/invoice.dart';
import '../../models/invoice_item.dart';
import '../../services/pdf_invoice_service.dart';

class InvoicePdfPreviewScreen extends StatelessWidget {
  const InvoicePdfPreviewScreen({
    super.key,
    required this.settings,
    required this.invoice,
    required this.items,
  });

  final AppSettings? settings;
  final Invoice invoice;
  final List<InvoiceItem> items;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('معاينة ${invoice.invoiceNumber}')),
      body: PdfPreview(
        canChangePageFormat: false,
        canChangeOrientation: false,
        allowSharing: false,
        build: (_) => PdfInvoiceService.buildInvoicePdf(
          settings: settings,
          invoice: invoice,
          items: items,
        ),
      ),
    );
  }
}
