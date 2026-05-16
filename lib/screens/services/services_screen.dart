import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_text_styles.dart';
import '../../models/service_item.dart';
import '../../repositories/service_repository.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  late Future<List<ServiceItem>> _servicesFuture;

  @override
  void initState() {
    super.initState();
    _loadServices();
  }

  void _loadServices() {
    _servicesFuture = context.read<ServiceRepository>().getActiveServices();
  }

  Future<void> _refreshServices() async {
    setState(_loadServices);
    await _servicesFuture;
  }

  Future<void> _openServiceDialog([ServiceItem? service]) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _ServiceDialog(service: service),
    );

    if (saved == true && mounted) {
      await _refreshServices();
    }
  }

  Future<void> _confirmDeactivate(ServiceItem service) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('إيقاف الخدمة'),
          content: Text('هل تريد إيقاف ${service.name}؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('إيقاف'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted || service.id == null) {
      return;
    }

    try {
      await context.read<ServiceRepository>().deactivateService(service.id!);
      if (!mounted) {
        return;
      }
      _showSnackBar('تم إيقاف الخدمة بنجاح');
      await _refreshServices();
    } catch (_) {
      if (!mounted) {
        return;
      }
      _showSnackBar('حدث خطأ أثناء إيقاف الخدمة', isError: true);
    }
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'الخدمات',
                    style: AppTextStyles.pageTitle(context),
                  ),
                ),
                FilledButton.icon(
                  onPressed: () => _openServiceDialog(),
                  icon: const Icon(Icons.add),
                  label: const Text('إضافة خدمة'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: FutureBuilder<List<ServiceItem>>(
                future: _servicesFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return const _EmptyState(
                      icon: Icons.error_outline,
                      message: 'حدث خطأ أثناء تحميل الخدمات',
                    );
                  }

                  final services = snapshot.data ?? [];
                  if (services.isEmpty) {
                    return const _EmptyState(
                      icon: Icons.design_services_outlined,
                      message: 'لا توجد خدمات حتى الآن',
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: _refreshServices,
                    child: ListView.separated(
                      itemCount: services.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final service = services[index];
                        return _ServiceCard(
                          service: service,
                          onEdit: () => _openServiceDialog(service),
                          onDeactivate: () => _confirmDeactivate(service),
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
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({
    required this.service,
    required this.onEdit,
    required this.onDeactivate,
  });

  final ServiceItem service;
  final VoidCallback onEdit;
  final VoidCallback onDeactivate;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
              child: const Icon(Icons.design_services_outlined),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                service.name,
                style: AppTextStyles.sectionTitle(context),
              ),
            ),
            Text(
              '${service.price.toStringAsFixed(2)} ج.م',
              style: AppTextStyles.cardValue(context),
            ),
            const SizedBox(width: 12),
            IconButton(
              tooltip: 'تعديل خدمة',
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'إيقاف',
              onPressed: onDeactivate,
              icon: const Icon(Icons.block_outlined),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServiceDialog extends StatefulWidget {
  const _ServiceDialog({this.service});

  final ServiceItem? service;

  @override
  State<_ServiceDialog> createState() => _ServiceDialogState();
}

class _ServiceDialogState extends State<_ServiceDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  bool _isSaving = false;

  bool get _isEditing => widget.service != null;

  @override
  void initState() {
    super.initState();
    final service = widget.service;
    _nameController = TextEditingController(text: service?.name ?? '');
    _priceController = TextEditingController(
      text: service == null ? '' : service.price.toString(),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final repository = context.read<ServiceRepository>();
    final service = ServiceItem(
      id: widget.service?.id,
      name: _nameController.text.trim(),
      price: _parseNumber(_priceController.text),
      createdAt: widget.service?.createdAt,
    );

    try {
      if (_isEditing) {
        await repository.updateService(service);
      } else {
        await repository.addService(service);
      }

      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing ? 'تم تعديل الخدمة بنجاح' : 'تم إضافة الخدمة بنجاح',
          ),
          backgroundColor: Theme.of(context).colorScheme.primary,
        ),
      );
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSaving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'حدث خطأ أثناء تعديل الخدمة'
                : 'حدث خطأ أثناء إضافة الخدمة',
          ),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEditing ? 'تعديل خدمة' : 'إضافة خدمة'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'اسم الخدمة',
                  prefixIcon: Icon(Icons.design_services_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'اسم الخدمة مطلوب';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _priceController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'السعر',
                  prefixIcon: Icon(Icons.payments_outlined),
                ),
                validator: (value) {
                  final number = _parseNumber(value ?? '');
                  if (number <= 0) {
                    return 'السعر يجب أن يكون أكبر من 0';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(false),
          child: const Text('إلغاء'),
        ),
        FilledButton.icon(
          onPressed: _isSaving ? null : _save,
          icon: _isSaving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.save_outlined),
          label: const Text('حفظ'),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.message});

  final IconData icon;
  final String message;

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
          ],
        ),
      ),
    );
  }
}

double _parseNumber(String value) {
  return double.tryParse(value.trim().replaceAll(',', '.')) ?? -1;
}
