import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_text_styles.dart';
import '../../repositories/reports_repository.dart';
import '../staff/barber_statement_screen.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  late int _month;
  late int _year;
  late DateTime _startDate;
  late DateTime _endDate;
  late Future<_HistoricalReportData> _future;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = now.month;
    _year = now.year;
    _startDate = DateTime(now.year, now.month, 1);
    _endDate = DateTime(now.year, now.month + 1, 0);
    _future = _load();
  }

  Future<_HistoricalReportData> _load() async {
    final repo = context.read<ReportsRepository>();
    final monthStart = DateTime(_year, _month, 1);
    final monthEnd = DateTime(_year, _month + 1, 0);
    return _HistoricalReportData(
      monthStart: monthStart,
      monthEnd: monthEnd,
      rangeStart: _startDate,
      rangeEnd: _endDate,
      monthRevenue: await repo.getRevenueByDateRange(monthStart, monthEnd),
      monthInvoiceCount: await repo.getInvoiceCountByDateRange(
        monthStart,
        monthEnd,
      ),
      monthAverageInvoice: await repo.getAverageInvoiceByDateRange(
        monthStart,
        monthEnd,
      ),
      topBarber: await repo.getTopBarber(monthStart, monthEnd),
      topService: await repo.getTopService(monthStart, monthEnd),
      monthPaymentMethods: await repo.getRevenueByPaymentMethod(
        monthStart,
        monthEnd,
      ),
      rangeRevenue: await repo.getRevenueByDateRange(_startDate, _endDate),
      rangeInvoiceCount: await repo.getInvoiceCountByDateRange(
        _startDate,
        _endDate,
      ),
      rangeAverageInvoice: await repo.getAverageInvoiceByDateRange(
        _startDate,
        _endDate,
      ),
      rangeBarbers: await repo.getRevenueByBarber(_startDate, _endDate),
      rangeServices: await repo.getRevenueByService(_startDate, _endDate),
      rangePaymentMethods: await repo.getRevenueByPaymentMethod(
        _startDate,
        _endDate,
      ),
    );
  }

  void _showReport() {
    setState(() {
      _future = _load();
    });
  }

  Future<void> _pickStartDate() async {
    final picked = await _pickDate(_startDate);
    if (picked != null) {
      setState(() => _startDate = picked);
    }
  }

  Future<void> _pickEndDate() async {
    final picked = await _pickDate(_endDate);
    if (picked != null) {
      setState(() => _endDate = picked);
    }
  }

  Future<DateTime?> _pickDate(DateTime initialDate) {
    return showDatePicker(
      context: context,
      firstDate: DateTime(DateTime.now().year - 10),
      lastDate: DateTime(DateTime.now().year + 1, 12, 31),
      initialDate: initialDate,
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
                    'التقارير',
                    style: AppTextStyles.pageTitle(context),
                  ),
                ),
                FilledButton.icon(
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
            const SizedBox(height: 16),
            _FiltersCard(
              month: _month,
              year: _year,
              startDate: _startDate,
              endDate: _endDate,
              onMonthChanged: (value) => setState(() => _month = value),
              onYearChanged: (value) => setState(() => _year = value),
              onPickStart: _pickStartDate,
              onPickEnd: _pickEndDate,
              onShow: _showReport,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: FutureBuilder<_HistoricalReportData>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return _MessageState(
                      message: 'حدث خطأ أثناء تحميل التقرير',
                      onRetry: _showReport,
                    );
                  }
                  final data = snapshot.data!;
                  return SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'تقرير الفترة من ${_date(data.rangeStart)} إلى ${_date(data.rangeEnd)}',
                          style: AppTextStyles.sectionTitle(context),
                        ),
                        const SizedBox(height: 12),
                        _MonthlyReport(data: data),
                        const SizedBox(height: 16),
                        _RangeReport(data: data),
                      ],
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

class _FiltersCard extends StatelessWidget {
  const _FiltersCard({
    required this.month,
    required this.year,
    required this.startDate,
    required this.endDate,
    required this.onMonthChanged,
    required this.onYearChanged,
    required this.onPickStart,
    required this.onPickEnd,
    required this.onShow,
  });

  final int month;
  final int year;
  final DateTime startDate;
  final DateTime endDate;
  final ValueChanged<int> onMonthChanged;
  final ValueChanged<int> onYearChanged;
  final VoidCallback onPickStart;
  final VoidCallback onPickEnd;
  final VoidCallback onShow;

  @override
  Widget build(BuildContext context) {
    final currentYear = DateTime.now().year;
    final years = List.generate(12, (index) => currentYear - 10 + index);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<int>(
                initialValue: month,
                decoration: const InputDecoration(labelText: 'اختيار الشهر'),
                items: List.generate(
                  12,
                  (index) => DropdownMenuItem(
                    value: index + 1,
                    child: Text('${index + 1}'),
                  ),
                ),
                onChanged: (value) {
                  if (value != null) onMonthChanged(value);
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonFormField<int>(
                initialValue: year,
                decoration: const InputDecoration(labelText: 'اختيار السنة'),
                items: years
                    .map((y) => DropdownMenuItem(value: y, child: Text('$y')))
                    .toList(),
                onChanged: (value) {
                  if (value != null) onYearChanged(value);
                },
              ),
            ),
            const SizedBox(width: 12),
            OutlinedButton.icon(
              onPressed: onPickStart,
              icon: const Icon(Icons.date_range_outlined),
              label: Text('من تاريخ ${_date(startDate)}'),
            ),
            const SizedBox(width: 12),
            OutlinedButton.icon(
              onPressed: onPickEnd,
              icon: const Icon(Icons.date_range_outlined),
              label: Text('إلى تاريخ ${_date(endDate)}'),
            ),
            const SizedBox(width: 12),
            FilledButton.icon(
              onPressed: onShow,
              icon: const Icon(Icons.search),
              label: const Text('عرض التقرير'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthlyReport extends StatelessWidget {
  const _MonthlyReport({required this.data});

  final _HistoricalReportData data;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'تقرير الشهر ${data.monthStart.month}/${data.monthStart.year}',
      child: data.monthInvoiceCount == 0
          ? const _EmptyPeriod()
          : Column(
              children: [
                _MetricGrid(
                  rows: [
                    ('إجمالي الإيراد', _money(data.monthRevenue)),
                    ('عدد الفواتير', '${data.monthInvoiceCount}'),
                    ('متوسط الفاتورة', _money(data.monthAverageInvoice)),
                    ('أفضل حلاق', data.topBarber?.barberName ?? 'لا يوجد'),
                    (
                      'أكثر خدمة مبيعًا',
                      data.topService?.serviceName ?? 'لا يوجد',
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _PaymentTable(rows: data.monthPaymentMethods),
              ],
            ),
    );
  }
}

class _RangeReport extends StatelessWidget {
  const _RangeReport({required this.data});

  final _HistoricalReportData data;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title:
          'تقرير الفترة من ${_date(data.rangeStart)} إلى ${_date(data.rangeEnd)}',
      child: data.rangeInvoiceCount == 0
          ? const _EmptyPeriod()
          : Column(
              children: [
                _MetricGrid(
                  rows: [
                    ('إجمالي الإيراد', _money(data.rangeRevenue)),
                    ('عدد الفواتير', '${data.rangeInvoiceCount}'),
                    ('متوسط الفاتورة', _money(data.rangeAverageInvoice)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _BarberTable(rows: data.rangeBarbers)),
                    const SizedBox(width: 12),
                    Expanded(child: _ServiceTable(rows: data.rangeServices)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _PaymentTable(rows: data.rangePaymentMethods),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppTextStyles.sectionTitle(context)),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

class _MetricGrid extends StatelessWidget {
  const _MetricGrid({required this.rows});

  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: rows
          .map(
            (row) => SizedBox(
              width: 220,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(row.$1, style: AppTextStyles.secondary(context)),
                      const SizedBox(height: 8),
                      Text(row.$2, style: AppTextStyles.cardValue(context)),
                    ],
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _BarberTable extends StatelessWidget {
  const _BarberTable({required this.rows});

  final List<BarberRevenueReport> rows;

  @override
  Widget build(BuildContext context) {
    return _TableCard(
      title: 'الإيراد حسب الحلاق',
      empty: 'لا توجد فواتير في هذه الفترة',
      headers: const ['اسم الحلاق', 'إجمالي الإيراد', 'عدد الفواتير'],
      rows: rows
          .map((r) => [r.barberName, _money(r.totalSales), '${r.invoiceCount}'])
          .toList(),
    );
  }
}

class _ServiceTable extends StatelessWidget {
  const _ServiceTable({required this.rows});

  final List<ServiceRevenueReport> rows;

  @override
  Widget build(BuildContext context) {
    return _TableCard(
      title: 'الإيراد حسب الخدمة',
      empty: 'لا توجد فواتير في هذه الفترة',
      headers: const ['اسم الخدمة', 'الكمية', 'إجمالي الإيراد'],
      rows: rows
          .map((r) => [r.serviceName, '${r.quantity}', _money(r.totalSales)])
          .toList(),
    );
  }
}

class _PaymentTable extends StatelessWidget {
  const _PaymentTable({required this.rows});

  final List<PaymentMethodRevenueReport> rows;

  @override
  Widget build(BuildContext context) {
    return _TableCard(
      title: 'الإيراد حسب طريقة الدفع',
      empty: 'لا توجد فواتير في هذه الفترة',
      headers: const ['طريقة الدفع', 'إجمالي الإيراد', 'عدد الفواتير'],
      rows: rows
          .map(
            (r) => [r.paymentMethod, _money(r.totalSales), '${r.invoiceCount}'],
          )
          .toList(),
    );
  }
}

class _TableCard extends StatelessWidget {
  const _TableCard({
    required this.title,
    required this.empty,
    required this.headers,
    required this.rows,
  });

  final String title;
  final String empty;
  final List<String> headers;
  final List<List<String>> rows;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: AppTextStyles.sectionTitle(context).copyWith(fontSize: 18),
            ),
            const SizedBox(height: 10),
            if (rows.isEmpty)
              Padding(
                padding: const EdgeInsets.all(18),
                child: Center(
                  child: Text(empty, style: AppTextStyles.secondary(context)),
                ),
              )
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: headers
                      .map((h) => DataColumn(label: Text(h)))
                      .toList(),
                  rows: rows
                      .map(
                        (row) => DataRow(
                          cells: row.map((c) => DataCell(Text(c))).toList(),
                        ),
                      )
                      .toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EmptyPeriod extends StatelessWidget {
  const _EmptyPeriod();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          'لا توجد فواتير في هذه الفترة',
          style: AppTextStyles.secondary(context),
        ),
      ),
    );
  }
}

class _MessageState extends StatelessWidget {
  const _MessageState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: FilledButton.icon(
        onPressed: onRetry,
        icon: const Icon(Icons.refresh_outlined),
        label: Text(message),
      ),
    );
  }
}

class _HistoricalReportData {
  const _HistoricalReportData({
    required this.monthStart,
    required this.monthEnd,
    required this.rangeStart,
    required this.rangeEnd,
    required this.monthRevenue,
    required this.monthInvoiceCount,
    required this.monthAverageInvoice,
    required this.topBarber,
    required this.topService,
    required this.monthPaymentMethods,
    required this.rangeRevenue,
    required this.rangeInvoiceCount,
    required this.rangeAverageInvoice,
    required this.rangeBarbers,
    required this.rangeServices,
    required this.rangePaymentMethods,
  });

  final DateTime monthStart;
  final DateTime monthEnd;
  final DateTime rangeStart;
  final DateTime rangeEnd;
  final double monthRevenue;
  final int monthInvoiceCount;
  final double monthAverageInvoice;
  final BarberRevenueReport? topBarber;
  final ServiceRevenueReport? topService;
  final List<PaymentMethodRevenueReport> monthPaymentMethods;
  final double rangeRevenue;
  final int rangeInvoiceCount;
  final double rangeAverageInvoice;
  final List<BarberRevenueReport> rangeBarbers;
  final List<ServiceRevenueReport> rangeServices;
  final List<PaymentMethodRevenueReport> rangePaymentMethods;
}

String _date(DateTime value) {
  return '${value.year}/${value.month.toString().padLeft(2, '0')}/${value.day.toString().padLeft(2, '0')}';
}

String _money(double value) => '${value.toStringAsFixed(2)} ج.م';
