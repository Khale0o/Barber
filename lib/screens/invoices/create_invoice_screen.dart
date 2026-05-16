import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/barber.dart';
import '../../models/invoice.dart';
import '../../models/invoice_item.dart';
import '../../models/service_item.dart';
import '../../repositories/barber_repository.dart';
import '../../repositories/invoice_repository.dart';
import '../../repositories/service_repository.dart';
import '../../repositories/settings_repository.dart';
import '../../services/pdf_invoice_service.dart';
import 'invoice_pdf_preview_screen.dart';
import 'invoices_history_screen.dart';

class CreateInvoiceScreen extends StatefulWidget {
  const CreateInvoiceScreen({super.key});

  @override
  State<CreateInvoiceScreen> createState() => _CreateInvoiceScreenState();
}

class _CreateInvoiceScreenState extends State<CreateInvoiceScreen> {
  final _customerController = TextEditingController();
  final _discountController = TextEditingController(text: '0');
  final _notesController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  late Future<_InvoiceLookups> _lookupsFuture;
  Barber? _selectedBarber;
  String _paymentMethod = 'كاش';
  final List<InvoiceItem> _items = [];
  bool _isSaving = false;

  double get _subtotal => _items.fold(0, (sum, item) => sum + item.total);
  double get _discount => _parseNumber(_discountController.text);
  double get _total => _subtotal - (_discount < 0 ? 0 : _discount);

  @override
  void initState() {
    super.initState();
    _lookupsFuture = _loadLookups();
  }

  @override
  void dispose() {
    _customerController.dispose();
    _discountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<_InvoiceLookups> _loadLookups() async {
    final barberRepository = context.read<BarberRepository>();
    final serviceRepository = context.read<ServiceRepository>();
    final barbers = await barberRepository.getActiveBarbers();
    final services = await serviceRepository.getActiveServices();
    return _InvoiceLookups(barbers: barbers, services: services);
  }

  void _addService(ServiceItem service) {
    final index = _items.indexWhere((item) => item.serviceId == service.id);
    setState(() {
      if (index == -1) {
        _items.add(
          InvoiceItem(
            serviceId: service.id!,
            serviceName: service.name,
            price: service.price,
            quantity: 1,
            total: service.price,
          ),
        );
      } else {
        _items[index] = _withQuantity(
          _items[index],
          _items[index].quantity + 1,
        );
      }
    });
  }

  void _increaseQuantity(int index) {
    setState(() {
      _items[index] = _withQuantity(_items[index], _items[index].quantity + 1);
    });
  }

  void _decreaseQuantity(int index) {
    if (_items[index].quantity <= 1) {
      return;
    }

    setState(() {
      _items[index] = _withQuantity(_items[index], _items[index].quantity - 1);
    });
  }

  void _removeItem(int index) {
    setState(() {
      _items.removeAt(index);
    });
  }

  Future<void> _saveInvoice() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final barber = _selectedBarber;
    if (barber == null) {
      _showSnackBar('من فضلك اختر الحلاق', isError: true);
      return;
    }

    if (_items.isEmpty) {
      _showSnackBar('من فضلك أضف خدمة واحدة على الأقل', isError: true);
      return;
    }

    if (_discount < 0) {
      _showSnackBar('الخصم لا يمكن أن يكون سالبًا', isError: true);
      return;
    }

    if (_discount > _subtotal) {
      _showSnackBar('الخصم لا يمكن أن يكون أكبر من الإجمالي', isError: true);
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final repository = context.read<InvoiceRepository>();
      final invoiceNumber = await repository.generateNextInvoiceNumber();
      final invoice = Invoice(
        invoiceNumber: invoiceNumber,
        customerName: _emptyToNull(_customerController.text),
        barberId: barber.id!,
        barberName: barber.name,
        subtotal: _subtotal,
        discount: _discount,
        total: _total,
        paymentMethod: _paymentMethod,
        notes: _emptyToNull(_notesController.text),
      );

      final invoiceId = await repository.createInvoice(
        invoice,
        List.of(_items),
      );
      final savedInvoice = await repository.getInvoiceById(invoiceId);
      final savedItems = await repository.getInvoiceItems(invoiceId);

      if (!mounted || savedInvoice == null) {
        return;
      }

      await _showSavedDialog(savedInvoice, savedItems);

      if (!mounted) {
        return;
      }

      _clearForm(force: true);
    } catch (_) {
      if (!mounted) {
        return;
      }
      _showSnackBar('حدث خطأ أثناء حفظ الفاتورة', isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Future<void> _showSavedDialog(
    Invoice invoice,
    List<InvoiceItem> items,
  ) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('تم حفظ الفاتورة'),
          content: Text('رقم الفاتورة: ${invoice.invoiceNumber}'),
          actions: [
            TextButton.icon(
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                await _printInvoice(invoice, items);
              },
              icon: const Icon(Icons.print_outlined),
              label: const Text('طباعة الفاتورة'),
            ),
            TextButton.icon(
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                await _previewInvoice(invoice, items);
              },
              icon: const Icon(Icons.preview_outlined),
              label: const Text('معاينة الفاتورة'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('إغلاق'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _printInvoice(Invoice invoice, List<InvoiceItem> items) async {
    final settingsRepository = context.read<SettingsRepository>();
    final settings = await settingsRepository.getSettings();
    await PdfInvoiceService.printInvoice(
      settings: settings,
      invoice: invoice,
      items: items,
    );
  }

  Future<void> _previewInvoice(Invoice invoice, List<InvoiceItem> items) async {
    final settingsRepository = context.read<SettingsRepository>();
    final settings = await settingsRepository.getSettings();
    if (!mounted) {
      return;
    }

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => InvoicePdfPreviewScreen(
          settings: settings,
          invoice: invoice,
          items: items,
        ),
      ),
    );
  }

  Future<void> _clearForm({bool force = false}) async {
    if (!force && _items.isNotEmpty) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('مسح الفاتورة'),
            content: const Text('هل تريد مسح الفاتورة الحالية؟'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('إلغاء'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('مسح'),
              ),
            ],
          );
        },
      );

      if (confirmed != true) {
        return;
      }
    }

    setState(() {
      _selectedBarber = null;
      _paymentMethod = 'كاش';
      _items.clear();
      _customerController.clear();
      _discountController.text = '0';
      _notesController.clear();
    });
  }

  void _showSnackBar(String message, {bool isError = false}) {
    final colorScheme = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? colorScheme.error : colorScheme.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: FutureBuilder<_InvoiceLookups>(
          future: _lookupsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return _EmptyState(
                icon: Icons.error_outline,
                message: 'حدث خطأ أثناء تحميل بيانات الفاتورة',
                onRetry: () {
                  setState(() {
                    _lookupsFuture = _loadLookups();
                  });
                },
              );
            }

            final lookups = snapshot.data!;
            return Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Header(
                    onHistory: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const InvoicesHistoryScreen(),
                        ),
                      );
                    },
                    onClear: () => _clearForm(),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 4,
                          child: SingleChildScrollView(
                            child: _InvoiceFormCard(
                              barbers: lookups.barbers,
                              services: lookups.services,
                              selectedBarber: _selectedBarber,
                              customerController: _customerController,
                              discountController: _discountController,
                              notesController: _notesController,
                              paymentMethod: _paymentMethod,
                              onBarberChanged: (barber) {
                                setState(() => _selectedBarber = barber);
                              },
                              onPaymentMethodChanged: (method) {
                                setState(() => _paymentMethod = method);
                              },
                              onDiscountChanged: (_) => setState(() {}),
                              onServiceTap: _addService,
                            ),
                          ),
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          flex: 5,
                          child: _InvoiceItemsCard(
                            items: _items,
                            subtotal: _subtotal,
                            discount: _discount < 0 ? 0 : _discount,
                            total: _total < 0 ? 0 : _total,
                            isSaving: _isSaving,
                            onIncrease: _increaseQuantity,
                            onDecrease: _decreaseQuantity,
                            onRemove: _removeItem,
                            onSave: _saveInvoice,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onHistory, required this.onClear});

  final VoidCallback onHistory;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text('الفواتير', style: AppTextStyles.pageTitle(context)),
        ),
        OutlinedButton.icon(
          onPressed: onHistory,
          icon: const Icon(Icons.history_outlined),
          label: const Text('سجل الفواتير'),
        ),
        const SizedBox(width: 10),
        OutlinedButton.icon(
          onPressed: onClear,
          icon: const Icon(Icons.refresh_outlined),
          label: const Text('مسح'),
        ),
      ],
    );
  }
}

class _InvoiceFormCard extends StatelessWidget {
  const _InvoiceFormCard({
    required this.barbers,
    required this.services,
    required this.selectedBarber,
    required this.customerController,
    required this.discountController,
    required this.notesController,
    required this.paymentMethod,
    required this.onBarberChanged,
    required this.onPaymentMethodChanged,
    required this.onDiscountChanged,
    required this.onServiceTap,
  });

  final List<Barber> barbers;
  final List<ServiceItem> services;
  final Barber? selectedBarber;
  final TextEditingController customerController;
  final TextEditingController discountController;
  final TextEditingController notesController;
  final String paymentMethod;
  final ValueChanged<Barber?> onBarberChanged;
  final ValueChanged<String> onPaymentMethodChanged;
  final ValueChanged<String> onDiscountChanged;
  final ValueChanged<ServiceItem> onServiceTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('بيانات الفاتورة', style: AppTextStyles.sectionTitle(context)),
            const SizedBox(height: 16),
            DropdownButtonFormField<Barber>(
              initialValue: selectedBarber,
              decoration: const InputDecoration(
                labelText: 'اختيار الحلاق',
                prefixIcon: Icon(Icons.person_outline),
              ),
              items: barbers
                  .map(
                    (barber) => DropdownMenuItem(
                      value: barber,
                      child: Text(barber.name),
                    ),
                  )
                  .toList(),
              onChanged: onBarberChanged,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: customerController,
              decoration: const InputDecoration(
                labelText: 'اسم العميل اختياري',
                prefixIcon: Icon(Icons.badge_outlined),
              ),
            ),
            const SizedBox(height: 18),
            Text('الخدمات المتاحة', style: AppTextStyles.sectionTitle(context)),
            const SizedBox(height: 12),
            if (services.isEmpty)
              Text(
                'لا توجد خدمات نشطة',
                style: AppTextStyles.secondary(context),
              )
            else
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: services
                    .map(
                      (service) => _ServiceButton(
                        service: service,
                        onTap: () => onServiceTap(service),
                      ),
                    )
                    .toList(),
              ),
            const SizedBox(height: 18),
            TextFormField(
              controller: discountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: onDiscountChanged,
              decoration: const InputDecoration(
                labelText: 'الخصم',
                prefixIcon: Icon(Icons.discount_outlined),
              ),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: paymentMethod,
              decoration: const InputDecoration(
                labelText: 'طريقة الدفع',
                prefixIcon: Icon(Icons.payments_outlined),
              ),
              items: const ['كاش', 'إنستاباي', 'محفظة', 'كارت']
                  .map(
                    (method) =>
                        DropdownMenuItem(value: method, child: Text(method)),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  onPaymentMethodChanged(value);
                }
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: notesController,
              minLines: 3,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'ملاحظات',
                prefixIcon: Icon(Icons.notes_outlined),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServiceButton extends StatelessWidget {
  const _ServiceButton({required this.service, required this.onTap});

  final ServiceItem service;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        width: 150,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.sidebar(context),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border(context)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              service.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.sectionTitle(context).copyWith(fontSize: 15),
            ),
            const SizedBox(height: 6),
            Text(
              _money(service.price),
              style: AppTextStyles.secondary(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _InvoiceItemsCard extends StatelessWidget {
  const _InvoiceItemsCard({
    required this.items,
    required this.subtotal,
    required this.discount,
    required this.total,
    required this.isSaving,
    required this.onIncrease,
    required this.onDecrease,
    required this.onRemove,
    required this.onSave,
  });

  final List<InvoiceItem> items;
  final double subtotal;
  final double discount;
  final double total;
  final bool isSaving;
  final ValueChanged<int> onIncrease;
  final ValueChanged<int> onDecrease;
  final ValueChanged<int> onRemove;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'الفاتورة الحالية',
              style: AppTextStyles.sectionTitle(context),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: items.isEmpty
                  ? Center(
                      child: Text(
                        'لم يتم إضافة خدمات بعد',
                        style: AppTextStyles.secondary(context),
                      ),
                    )
                  : ListView.separated(
                      itemCount: items.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return _InvoiceItemTile(
                          item: item,
                          onIncrease: () => onIncrease(index),
                          onDecrease: () => onDecrease(index),
                          onRemove: () => onRemove(index),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 14),
            _TotalsRow(label: 'الإجمالي', value: _money(subtotal)),
            _TotalsRow(label: 'الخصم', value: _money(discount)),
            const Divider(height: 20),
            _TotalsRow(label: 'الصافي', value: _money(total), isTotal: true),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: isSaving ? null : onSave,
              icon: isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_outlined),
              label: const Text('حفظ الفاتورة'),
            ),
          ],
        ),
      ),
    );
  }
}

class _InvoiceItemTile extends StatelessWidget {
  const _InvoiceItemTile({
    required this.item,
    required this.onIncrease,
    required this.onDecrease,
    required this.onRemove,
  });

  final InvoiceItem item;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.sidebar(context),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border(context)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              item.serviceName,
              style: AppTextStyles.sectionTitle(context).copyWith(fontSize: 16),
            ),
          ),
          Expanded(child: Text(_money(item.price))),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'تقليل',
                onPressed: item.quantity <= 1 ? null : onDecrease,
                icon: const Icon(Icons.remove_circle_outline),
              ),
              SizedBox(
                width: 32,
                child: Text(
                  '${item.quantity}',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.sectionTitle(
                    context,
                  ).copyWith(fontSize: 16),
                ),
              ),
              IconButton(
                tooltip: 'زيادة',
                onPressed: onIncrease,
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
          Expanded(child: Text(_money(item.total))),
          IconButton(
            tooltip: 'حذف',
            onPressed: onRemove,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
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
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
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
            label: const Text('إعادة المحاولة'),
          ),
        ],
      ),
    );
  }
}

class _InvoiceLookups {
  const _InvoiceLookups({required this.barbers, required this.services});

  final List<Barber> barbers;
  final List<ServiceItem> services;
}

InvoiceItem _withQuantity(InvoiceItem item, int quantity) {
  return InvoiceItem(
    id: item.id,
    invoiceId: item.invoiceId,
    serviceId: item.serviceId,
    serviceName: item.serviceName,
    price: item.price,
    quantity: quantity,
    total: item.price * quantity,
    createdAt: item.createdAt,
  );
}

double _parseNumber(String value) {
  return double.tryParse(value.trim().replaceAll(',', '.')) ?? 0;
}

String? _emptyToNull(String value) {
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

String _money(double value) {
  return '${value.toStringAsFixed(2)} ج.م';
}
