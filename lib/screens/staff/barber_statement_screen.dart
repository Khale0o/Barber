import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_text_styles.dart';
import '../../models/barber.dart';
import '../../repositories/barber_repository.dart';
import '../../repositories/reports_repository.dart';

class BarberStatementScreen extends StatefulWidget {
  const BarberStatementScreen({super.key});

  @override
  State<BarberStatementScreen> createState() => _BarberStatementScreenState();
}

class _BarberStatementScreenState extends State<BarberStatementScreen> {
  Barber? _selectedBarber;
  DateTimeRange? _range;
  Future<BarberStatement?>? _statementFuture;
  late Future<List<Barber>> _barbersFuture;

  @override
  void initState() {
    super.initState();
    _barbersFuture = context.read<BarberRepository>().getActiveBarbers();
  }

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 1),
      initialDateRange: _range,
    );
    if (picked != null) {
      setState(() => _range = picked);
    }
  }

  void _loadStatement() {
    final barber = _selectedBarber;
    final range = _range;
    if (barber == null || range == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اختر الحلاق والفترة أولًا')),
      );
      return;
    }
    setState(() {
      _statementFuture = context.read<ReportsRepository>().getBarberStatement(
        barber.id!,
        range.start,
        range.end,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final rangeLabel = _range == null
        ? 'اختر الفترة'
        : '${_date(_range!.start)} - ${_date(_range!.end)}';

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: 'رجوع',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'كشف حساب حلاق',
                      style: AppTextStyles.pageTitle(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Expanded(
                        child: FutureBuilder<List<Barber>>(
                          future: _barbersFuture,
                          builder: (context, snapshot) {
                            final barbers = snapshot.data ?? [];
                            return DropdownButtonFormField<Barber>(
                              initialValue: _selectedBarber,
                              decoration: const InputDecoration(
                                labelText: 'الحلاق',
                              ),
                              items: barbers
                                  .map(
                                    (b) => DropdownMenuItem(
                                      value: b,
                                      child: Text(b.name),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                setState(() => _selectedBarber = value);
                              },
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton.icon(
                        onPressed: _pickRange,
                        icon: const Icon(Icons.date_range_outlined),
                        label: Text(rangeLabel),
                      ),
                      const SizedBox(width: 12),
                      FilledButton.icon(
                        onPressed: _loadStatement,
                        icon: const Icon(Icons.search),
                        label: const Text('عرض'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: FutureBuilder<BarberStatement?>(
                  future: _statementFuture,
                  builder: (context, snapshot) {
                    if (_statementFuture == null) {
                      return Center(
                        child: Text(
                          'اختر الحلاق والفترة لعرض كشف الحساب',
                          style: AppTextStyles.secondary(context),
                        ),
                      );
                    }
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError || snapshot.data == null) {
                      return Center(
                        child: Text(
                          'تعذر تحميل كشف الحساب',
                          style: AppTextStyles.secondary(context),
                        ),
                      );
                    }
                    return _StatementCard(statement: snapshot.data!);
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

class _StatementCard extends StatelessWidget {
  const _StatementCard({required this.statement});

  final BarberStatement statement;

  @override
  Widget build(BuildContext context) {
    final commissionType = statement.commissionType == 'percentage'
        ? 'نسبة مئوية'
        : 'مبلغ ثابت';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              statement.barberName,
              style: AppTextStyles.sectionTitle(context),
            ),
            const SizedBox(height: 18),
            _Row('إجمالي المبيعات', _money(statement.totalSales)),
            _Row('عدد الفواتير', '${statement.invoiceCount}'),
            _Row('نوع العمولة', commissionType),
            _Row('قيمة العمولة', _commissionValue(statement)),
            _Row('إجمالي العمولة', _money(statement.grossCommission)),
            _Row('إجمالي السلف', _money(statement.totalAdvances)),
            _Row('إجمالي الخصومات', _money(statement.totalDeductions)),
            const Divider(height: 24),
            _Row('صافي المستحق', _money(statement.netPayable), isTotal: true),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.isTotal = false});

  final String label;
  final String value;
  final bool isTotal;

  @override
  Widget build(BuildContext context) {
    final style = isTotal
        ? AppTextStyles.cardValue(context)
        : AppTextStyles.secondary(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}

String _commissionValue(BarberStatement statement) {
  if (statement.commissionType == 'percentage') {
    return '${statement.commissionValue.toStringAsFixed(2)}%';
  }
  return _money(statement.commissionValue);
}

String _date(DateTime date) {
  return '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}';
}

String _money(double value) => '${value.toStringAsFixed(2)} ج.م';
