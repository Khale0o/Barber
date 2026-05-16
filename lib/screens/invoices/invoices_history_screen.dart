import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/invoice.dart';
import '../../models/invoice_item.dart';
import '../../repositories/invoice_repository.dart';
import '../../repositories/settings_repository.dart';
import '../../services/pdf_invoice_service.dart';
import 'invoice_pdf_preview_screen.dart';

class InvoicesHistoryScreen extends StatefulWidget {
  const InvoicesHistoryScreen({super.key, this.showBackButton = true});

  final bool showBackButton;

  @override
  State<InvoicesHistoryScreen> createState() => _InvoicesHistoryScreenState();
}

class _InvoicesHistoryScreenState extends State<InvoicesHistoryScreen> {
  late Future<List<Invoice>> _invoicesFuture;
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    _loadInvoices();
  }

  void _loadInvoices() {
    final repository = context.read<InvoiceRepository>();
    if (_startDate != null && _endDate != null) {
      _invoicesFuture = repository.getInvoicesByDateRange(
        _startDate!,
        _endDate!,
      );
    } else {
      _invoicesFuture = repository.getInvoices();
    }
  }

  Future<void> _refreshInvoices() async {
    setState(_loadInvoices);
    await _invoicesFuture;
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 1),
      initialDateRange: _startDate == null || _endDate == null
          ? null
          : DateTimeRange(start: _startDate!, end: _endDate!),
    );

    if (range == null) {
      return;
    }

    setState(() {
      _startDate = range.start;
      _endDate = range.end;
      _loadInvoices();
    });
  }

  void _clearFilter() {
    setState(() {
      _startDate = null;
      _endDate = null;
      _loadInvoices();
    });
  }

  Future<void> _openDetails(Invoice invoice) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _InvoiceDetailsDialog(invoice: invoice),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel = _startDate == null || _endDate == null
        ? 'كل الفواتير'
        : '${_date(_startDate!)} - ${_date(_endDate!)}';

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (widget.showBackButton) ...[
                    IconButton(
                      tooltip: 'رجوع',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(
                      'سجل الفواتير',
                      style: AppTextStyles.pageTitle(context),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: _pickDateRange,
                    icon: const Icon(Icons.date_range_outlined),
                    label: Text(dateLabel),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    onPressed: _clearFilter,
                    icon: const Icon(Icons.filter_alt_off_outlined),
                    label: const Text('إلغاء الفلتر'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: FutureBuilder<List<Invoice>>(
                  future: _invoicesFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (snapshot.hasError) {
                      return _EmptyState(
                        icon: Icons.error_outline,
                        message: 'حدث خطأ أثناء تحميل الفواتير',
                        onRetry: _refreshInvoices,
                      );
                    }

                    final invoices = snapshot.data ?? [];
                    if (invoices.isEmpty) {
                      return _EmptyState(
                        icon: Icons.receipt_long_outlined,
                        message: 'لا توجد فواتير',
                        onRetry: _refreshInvoices,
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: _refreshInvoices,
                      child: ListView.separated(
                        itemCount: invoices.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final invoice = invoices[index];
                          return _InvoiceHistoryCard(
                            invoice: invoice,
                            onTap: () => _openDetails(invoice),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InvoiceHistoryCard extends StatelessWidget {
  const _InvoiceHistoryCard({required this.invoice, required this.onTap});

  final Invoice invoice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                foregroundColor: Theme.of(
                  context,
                ).colorScheme.onPrimaryContainer,
                child: const Icon(Icons.receipt_long_outlined),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      invoice.invoiceNumber,
                      style: AppTextStyles.sectionTitle(
                        context,
                      ).copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _dateTime(invoice.createdAt),
                      style: AppTextStyles.secondary(context),
                    ),
                  ],
                ),
              ),
              Expanded(child: Text(invoice.barberName)),
              Expanded(
                child: Text(
                  invoice.customerName?.trim().isEmpty ?? true
                      ? 'بدون عميل'
                      : invoice.customerName!,
                ),
              ),
              Expanded(child: Text(invoice.paymentMethod)),
              Text(
                _money(invoice.total),
                style: AppTextStyles.cardValue(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InvoiceDetailsDialog extends StatefulWidget {
  const _InvoiceDetailsDialog({required this.invoice});

  final Invoice invoice;

  @override
  State<_InvoiceDetailsDialog> createState() => _InvoiceDetailsDialogState();
}

class _InvoiceDetailsDialogState extends State<_InvoiceDetailsDialog> {
  late Future<List<InvoiceItem>> _itemsFuture;
  List<InvoiceItem> _items = const [];

  @override
  void initState() {
    super.initState();
    _itemsFuture = _loadItems();
  }

  Future<List<InvoiceItem>> _loadItems() async {
    final repository = context.read<InvoiceRepository>();
    final items = await repository.getInvoiceItems(widget.invoice.id!);
    if (mounted) {
      setState(() {
        _items = items;
      });
    }
    return items;
  }

  Future<void> _printInvoice() async {
    final settingsRepository = context.read<SettingsRepository>();
    final settings = await settingsRepository.getSettings();
    await PdfInvoiceService.printInvoice(
      settings: settings,
      invoice: widget.invoice,
      items: _items,
    );
  }

  Future<void> _previewInvoice() async {
    final settingsRepository = context.read<SettingsRepository>();
    final settings = await settingsRepository.getSettings();
    if (!mounted) {
      return;
    }

    Navigator.of(context).pop();
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => InvoicePdfPreviewScreen(
          settings: settings,
          invoice: widget.invoice,
          items: _items,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('تفاصيل ${widget.invoice.invoiceNumber}'),
      content: SizedBox(
        width: 720,
        child: FutureBuilder<List<InvoiceItem>>(
          future: _itemsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(
                height: 180,
                child: Center(child: CircularProgressIndicator()),
              );
            }

            final items = snapshot.data ?? const [];
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _DetailChip(
                      label: 'الحلاق',
                      value: widget.invoice.barberName,
                    ),
                    _DetailChip(
                      label: 'العميل',
                      value: widget.invoice.customerName?.trim().isEmpty ?? true
                          ? 'بدون عميل'
                          : widget.invoice.customerName!,
                    ),
                    _DetailChip(
                      label: 'الدفع',
                      value: widget.invoice.paymentMethod,
                    ),
                    _DetailChip(
                      label: 'التاريخ',
                      value: _dateTime(widget.invoice.createdAt),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ...items.map((item) => _InvoiceItemRow(item: item)),
                const SizedBox(height: 12),
                const Divider(),
                _TotalsRow(
                  label: 'الإجمالي',
                  value: _money(widget.invoice.subtotal),
                ),
                _TotalsRow(
                  label: 'الخصم',
                  value: _money(widget.invoice.discount),
                ),
                _TotalsRow(
                  label: 'الصافي',
                  value: _money(widget.invoice.total),
                  isTotal: true,
                ),
                if (widget.invoice.notes?.trim().isNotEmpty ?? false) ...[
                  const SizedBox(height: 12),
                  Text(
                    'ملاحظات',
                    style: AppTextStyles.sectionTitle(
                      context,
                    ).copyWith(fontSize: 16),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.invoice.notes!,
                    style: AppTextStyles.secondary(context),
                  ),
                ],
              ],
            );
          },
        ),
      ),
      actions: [
        TextButton.icon(
          onPressed: _items.isEmpty ? null : _printInvoice,
          icon: const Icon(Icons.print_outlined),
          label: const Text('طباعة الفاتورة'),
        ),
        TextButton.icon(
          onPressed: _items.isEmpty ? null : _previewInvoice,
          icon: const Icon(Icons.preview_outlined),
          label: const Text('معاينة الفاتورة'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إغلاق'),
        ),
      ],
    );
  }
}

class _InvoiceItemRow extends StatelessWidget {
  const _InvoiceItemRow({required this.item});

  final InvoiceItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.sidebar(context),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border(context)),
      ),
      child: Row(
        children: [
          Expanded(flex: 3, child: Text(item.serviceName)),
          Expanded(child: Text(_money(item.price))),
          Expanded(child: Text('${item.quantity}')),
          Expanded(child: Text(_money(item.total))),
        ],
      ),
    );
  }
}

class _DetailChip extends StatelessWidget {
  const _DetailChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.sidebar(context),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border(context)),
      ),
      child: Text('$label: $value', style: AppTextStyles.secondary(context)),
    );
  }
}

class _TotalsRow extends StatelessWidget {
  const _TotalsRow({
    required this.label,
    required this.value,
    this.isTotal = false,
  });

  final String label;
  final String value;
  final bool isTotal;

  @override
  Widget build(BuildContext context) {
    final style = isTotal
        ? AppTextStyles.cardValue(context)
        : AppTextStyles.secondary(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.message,
    required this.onRetry,
  });

  final IconData icon;
  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 52, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 12),
            Text(message, style: AppTextStyles.secondary(context)),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_outlined),
              label: const Text('تحديث'),
            ),
          ],
        ),
      ),
    );
  }
}

String _date(DateTime date) {
  return DateFormat('yyyy/MM/dd').format(date);
}

String _dateTime(String? value) {
  if (value == null) {
    return '';
  }

  final date = DateTime.tryParse(value);
  if (date == null) {
    return value;
  }

  return DateFormat('yyyy/MM/dd - HH:mm').format(date);
}

String _money(double value) {
  return '${value.toStringAsFixed(2)} ج.م';
}
