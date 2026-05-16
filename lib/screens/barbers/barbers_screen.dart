import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/barber.dart';
import '../../repositories/barber_repository.dart';

class BarbersScreen extends StatefulWidget {
  const BarbersScreen({super.key});

  @override
  State<BarbersScreen> createState() => _BarbersScreenState();
}

class _BarbersScreenState extends State<BarbersScreen> {
  late Future<List<Barber>> _barbersFuture;

  @override
  void initState() {
    super.initState();
    _loadBarbers();
  }

  void _loadBarbers() {
    _barbersFuture = context.read<BarberRepository>().getActiveBarbers();
  }

  Future<void> _refreshBarbers() async {
    setState(_loadBarbers);
    await _barbersFuture;
  }

  Future<void> _openBarberDialog([Barber? barber]) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _BarberDialog(barber: barber),
    );

    if (saved == true && mounted) {
      await _refreshBarbers();
    }
  }

  Future<void> _confirmDeactivate(Barber barber) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('إيقاف الحلاق'),
          content: Text('هل تريد إيقاف ${barber.name}؟'),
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

    if (confirmed != true || !mounted || barber.id == null) {
      return;
    }

    try {
      await context.read<BarberRepository>().deactivateBarber(barber.id!);
      if (!mounted) {
        return;
      }
      _showSnackBar('تم إيقاف الحلاق بنجاح');
      await _refreshBarbers();
    } catch (_) {
      if (!mounted) {
        return;
      }
      _showSnackBar('حدث خطأ أثناء إيقاف الحلاق', isError: true);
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
                    'الحلاقين',
                    style: AppTextStyles.pageTitle(context),
                  ),
                ),
                FilledButton.icon(
                  onPressed: () => _openBarberDialog(),
                  icon: const Icon(Icons.add),
                  label: const Text('إضافة حلاق'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: FutureBuilder<List<Barber>>(
                future: _barbersFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return _EmptyState(
                      icon: Icons.error_outline,
                      message: 'حدث خطأ أثناء تحميل الحلاقين',
                    );
                  }

                  final barbers = snapshot.data ?? [];
                  if (barbers.isEmpty) {
                    return const _EmptyState(
                      icon: Icons.groups_outlined,
                      message: 'لا يوجد حلاقين حتى الآن',
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: _refreshBarbers,
                    child: ListView.separated(
                      itemCount: barbers.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final barber = barbers[index];
                        return _BarberCard(
                          barber: barber,
                          onEdit: () => _openBarberDialog(barber),
                          onDeactivate: () => _confirmDeactivate(barber),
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

class _BarberCard extends StatelessWidget {
  const _BarberCard({
    required this.barber,
    required this.onEdit,
    required this.onDeactivate,
  });

  final Barber barber;
  final VoidCallback onEdit;
  final VoidCallback onDeactivate;

  @override
  Widget build(BuildContext context) {
    final commissionTypeLabel = barber.commissionType == 'percentage'
        ? 'نسبة مئوية'
        : 'مبلغ ثابت';
    final commissionValue = barber.commissionType == 'percentage'
        ? '${barber.commissionValue.toStringAsFixed(2)}%'
        : '${barber.commissionValue.toStringAsFixed(2)} ج.م';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
              child: const Icon(Icons.person_outline),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(barber.name, style: AppTextStyles.sectionTitle(context)),
                  const SizedBox(height: 6),
                  Text(
                    barber.phone.isEmpty ? 'بدون رقم هاتف' : barber.phone,
                    style: AppTextStyles.secondary(context),
                  ),
                ],
              ),
            ),
            _InfoChip(label: commissionTypeLabel),
            const SizedBox(width: 8),
            _InfoChip(label: commissionValue),
            const SizedBox(width: 12),
            IconButton(
              tooltip: 'تعديل حلاق',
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

class _BarberDialog extends StatefulWidget {
  const _BarberDialog({this.barber});

  final Barber? barber;

  @override
  State<_BarberDialog> createState() => _BarberDialogState();
}

class _BarberDialogState extends State<_BarberDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _commissionValueController;
  late String _commissionType;
  bool _isSaving = false;

  bool get _isEditing => widget.barber != null;

  @override
  void initState() {
    super.initState();
    final barber = widget.barber;
    _nameController = TextEditingController(text: barber?.name ?? '');
    _phoneController = TextEditingController(text: barber?.phone ?? '');
    _commissionType = barber?.commissionType ?? 'percentage';
    _commissionValueController = TextEditingController(
      text: barber == null ? '' : barber.commissionValue.toString(),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _commissionValueController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final repository = context.read<BarberRepository>();
    final commissionValue = _parseNumber(_commissionValueController.text);
    final barber = Barber(
      id: widget.barber?.id,
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      commissionType: _commissionType,
      commissionValue: commissionValue,
      createdAt: widget.barber?.createdAt,
    );

    try {
      if (_isEditing) {
        await repository.updateBarber(barber);
      } else {
        await repository.addBarber(barber);
      }

      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing ? 'تم تعديل الحلاق بنجاح' : 'تم إضافة الحلاق بنجاح',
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
                ? 'حدث خطأ أثناء تعديل الحلاق'
                : 'حدث خطأ أثناء إضافة الحلاق',
          ),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEditing ? 'تعديل حلاق' : 'إضافة حلاق'),
      content: SizedBox(
        width: 460,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'اسم الحلاق',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'اسم الحلاق مطلوب';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'رقم الهاتف',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _commissionType,
                decoration: const InputDecoration(
                  labelText: 'نوع العمولة',
                  prefixIcon: Icon(Icons.percent_outlined),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'percentage',
                    child: Text('نسبة مئوية'),
                  ),
                  DropdownMenuItem(value: 'fixed', child: Text('مبلغ ثابت')),
                ],
                onChanged: (value) {
                  if (value == null) {
                    return;
                  }
                  setState(() {
                    _commissionType = value;
                  });
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _commissionValueController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'قيمة العمولة',
                  prefixIcon: Icon(Icons.payments_outlined),
                ),
                validator: (value) {
                  final number = _parseNumber(value ?? '');
                  if (number < 0) {
                    return 'قيمة العمولة يجب أن تكون 0 أو أكثر';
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

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.sidebar(context),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border(context)),
      ),
      child: Text(label, style: AppTextStyles.secondary(context)),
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
