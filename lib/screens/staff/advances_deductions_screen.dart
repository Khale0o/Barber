import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_text_styles.dart';
import '../../models/barber.dart';
import '../../models/staff_advance.dart';
import '../../models/staff_deduction.dart';
import '../../repositories/barber_repository.dart';
import '../../repositories/staff_advance_repository.dart';
import '../../repositories/staff_deduction_repository.dart';
import 'barber_statement_screen.dart';

class AdvancesDeductionsScreen extends StatefulWidget {
  const AdvancesDeductionsScreen({super.key});

  @override
  State<AdvancesDeductionsScreen> createState() =>
      _AdvancesDeductionsScreenState();
}

class _AdvancesDeductionsScreenState extends State<AdvancesDeductionsScreen> {
  late Future<_StaffData> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_StaffData> _load() async {
    final barberRepository = context.read<BarberRepository>();
    final advanceRepository = context.read<StaffAdvanceRepository>();
    final deductionRepository = context.read<StaffDeductionRepository>();
    return _StaffData(
      barbers: await barberRepository.getActiveBarbers(),
      advances: await advanceRepository.getAdvances(),
      deductions: await deductionRepository.getDeductions(),
    );
  }

  Future<void> _openEntryDialog(bool isAdvance) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _EntryDialog(isAdvance: isAdvance),
    );
    if (saved == true && mounted) {
      setState(() => _future = _load());
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: FutureBuilder<_StaffData>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final data =
                snapshot.data ??
                const _StaffData(barbers: [], advances: [], deductions: []);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'السلف والخصومات',
                        style: AppTextStyles.pageTitle(context),
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: () => _openEntryDialog(true),
                      icon: const Icon(Icons.add),
                      label: const Text('إضافة سلفة'),
                    ),
                    const SizedBox(width: 10),
                    FilledButton.icon(
                      onPressed: () => _openEntryDialog(false),
                      icon: const Icon(Icons.remove),
                      label: const Text('إضافة خصم'),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const BarberStatementScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.account_balance_wallet_outlined),
                      label: const Text('كشف حساب حلاق'),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: _EntryList(
                          title: 'السلف',
                          rows: data.advances
                              .map(
                                (a) => _EntryRow(
                                  barberName: a.barberName,
                                  amount: a.amount,
                                  reason: a.reason,
                                  createdAt: a.createdAt,
                                ),
                              )
                              .toList(),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _EntryList(
                          title: 'الخصومات',
                          rows: data.deductions
                              .map(
                                (d) => _EntryRow(
                                  barberName: d.barberName,
                                  amount: d.amount,
                                  reason: d.reason,
                                  createdAt: d.createdAt,
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _EntryDialog extends StatefulWidget {
  const _EntryDialog({required this.isAdvance});

  final bool isAdvance;

  @override
  State<_EntryDialog> createState() => _EntryDialogState();
}

class _EntryDialogState extends State<_EntryDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _reasonController = TextEditingController();
  Barber? _barber;
  late Future<List<Barber>> _barbersFuture;

  @override
  void initState() {
    super.initState();
    _barbersFuture = context.read<BarberRepository>().getActiveBarbers();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _barber == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('من فضلك اختر الحلاق وأدخل مبلغ صحيح')),
      );
      return;
    }
    final amount = double.parse(_amountController.text.replaceAll(',', '.'));
    if (widget.isAdvance) {
      await context.read<StaffAdvanceRepository>().addAdvance(
        StaffAdvance(
          barberId: _barber!.id!,
          barberName: _barber!.name,
          amount: amount,
          reason: _emptyToNull(_reasonController.text),
        ),
      );
    } else {
      await context.read<StaffDeductionRepository>().addDeduction(
        StaffDeduction(
          barberId: _barber!.id!,
          barberName: _barber!.name,
          amount: amount,
          reason: _emptyToNull(_reasonController.text),
        ),
      );
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(widget.isAdvance ? 'تم حفظ السلفة' : 'تم حفظ الخصم'),
      ),
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.isAdvance ? 'إضافة سلفة' : 'إضافة خصم'),
      content: SizedBox(
        width: 420,
        child: FutureBuilder<List<Barber>>(
          future: _barbersFuture,
          builder: (context, snapshot) {
            final barbers = snapshot.data ?? [];
            return Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<Barber>(
                    initialValue: _barber,
                    decoration: const InputDecoration(labelText: 'الحلاق'),
                    items: barbers
                        .map(
                          (b) =>
                              DropdownMenuItem(value: b, child: Text(b.name)),
                        )
                        .toList(),
                    validator: (_) => _barber == null ? 'الحلاق مطلوب' : null,
                    onChanged: (value) => setState(() => _barber = value),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(labelText: 'المبلغ'),
                    validator: (value) {
                      final amount =
                          double.tryParse((value ?? '').replaceAll(',', '.')) ??
                          0;
                      return amount > 0 ? null : 'المبلغ يجب أن يكون أكبر من 0';
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _reasonController,
                    decoration: const InputDecoration(labelText: 'السبب'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('إلغاء'),
        ),
        FilledButton(onPressed: _save, child: const Text('حفظ')),
      ],
    );
  }
}

class _EntryList extends StatelessWidget {
  const _EntryList({required this.title, required this.rows});

  final String title;
  final List<_EntryRow> rows;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppTextStyles.sectionTitle(context)),
            const SizedBox(height: 12),
            Expanded(
              child: rows.isEmpty
                  ? Center(
                      child: Text(
                        'لا توجد بيانات',
                        style: AppTextStyles.secondary(context),
                      ),
                    )
                  : ListView.separated(
                      itemCount: rows.length,
                      separatorBuilder: (context, index) => const Divider(),
                      itemBuilder: (_, index) => rows[index],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({
    required this.barberName,
    required this.amount,
    required this.reason,
    required this.createdAt,
  });

  final String barberName;
  final double amount;
  final String? reason;
  final String? createdAt;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(barberName),
      subtitle: Text(
        'السبب: ${reason?.trim().isEmpty ?? true ? 'بدون سبب' : reason}\nالتاريخ: ${_dateTime(createdAt)}',
      ),
      trailing: Text(_money(amount), style: AppTextStyles.cardValue(context)),
    );
  }
}

class _StaffData {
  const _StaffData({
    required this.barbers,
    required this.advances,
    required this.deductions,
  });

  final List<Barber> barbers;
  final List<StaffAdvance> advances;
  final List<StaffDeduction> deductions;
}

String? _emptyToNull(String value) {
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

String _dateTime(String? value) {
  final date = value == null ? null : DateTime.tryParse(value);
  return date == null ? '' : DateFormat('yyyy/MM/dd - HH:mm').format(date);
}

String _money(double value) => '${value.toStringAsFixed(2)} ج.م';
