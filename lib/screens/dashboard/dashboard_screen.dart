import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/app_settings.dart';
import '../../models/app_user.dart';
import '../../repositories/barber_repository.dart';
import '../../repositories/reports_repository.dart';
import '../../repositories/settings_repository.dart';
import '../../widgets/dashboard_stat_card.dart';
import '../barbers/barbers_screen.dart';
import '../invoices/create_invoice_screen.dart';
import '../invoices/invoices_history_screen.dart';
import '../reports/reports_screen.dart';
import '../services/services_screen.dart';
import '../settings/settings_screen.dart';
import '../staff/advances_deductions_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, required this.user});

  final AppUser user;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  int _settingsRefreshKey = 0;

  final _menuItems = const [
    _DashboardMenuItem('لوحة التحكم', Icons.dashboard_outlined),
    _DashboardMenuItem('الحلاقين', Icons.groups_outlined),
    _DashboardMenuItem('الخدمات', Icons.design_services_outlined),
    _DashboardMenuItem('الفواتير', Icons.receipt_long_outlined),
    _DashboardMenuItem('سجل الفواتير', Icons.history_outlined),
    _DashboardMenuItem('التقارير', Icons.bar_chart_outlined),
    _DashboardMenuItem('السلف والخصومات', Icons.payments_outlined),
    _DashboardMenuItem('الإعدادات', Icons.settings_outlined),
  ];

  void _refreshSettings() {
    setState(() => _settingsRefreshKey++);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Row(
        children: [
          _Sidebar(
            refreshKey: _settingsRefreshKey,
            items: _menuItems,
            selectedIndex: _selectedIndex,
            onSelected: (index) => setState(() => _selectedIndex = index),
          ),
          Expanded(
            child: ColoredBox(
              color: colorScheme.surface,
              child: _contentForSelectedItem(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _contentForSelectedItem() {
    return switch (_selectedIndex) {
      0 => _DashboardContent(
        username: widget.user.username,
        refreshKey: _settingsRefreshKey,
      ),
      1 => const BarbersScreen(),
      2 => const ServicesScreen(),
      3 => const CreateInvoiceScreen(),
      4 => const InvoicesHistoryScreen(showBackButton: false),
      5 => const ReportsScreen(),
      6 => const AdvancesDeductionsScreen(),
      7 => SettingsScreen(onSettingsChanged: _refreshSettings),
      _ => _ComingSoon(title: _menuItems[_selectedIndex].title),
    };
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.refreshKey,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  final int refreshKey;
  final List<_DashboardMenuItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: 280,
      color: AppColors.sidebar(context),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FutureBuilder<AppSettings?>(
                key: ValueKey(refreshKey),
                future: context.read<SettingsRepository>().getSettings(),
                builder: (context, snapshot) {
                  final settings = snapshot.data;
                  return Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.content_cut_rounded,
                          color: colorScheme.onPrimary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              settings?.shopName.trim().isNotEmpty == true
                                  ? settings!.shopName
                                  : 'صالون الرجولة',
                              style: AppTextStyles.sectionTitle(
                                context,
                              ).copyWith(fontSize: 16),
                            ),
                            Text(
                              'نظام الكاشير',
                              style: AppTextStyles.secondary(context),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 28),
              Expanded(
                child: ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 6),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final isSelected = selectedIndex == index;

                    return ListTile(
                      selected: isSelected,
                      selectedTileColor: colorScheme.primaryContainer,
                      iconColor: AppColors.secondaryText(context),
                      textColor: AppColors.primaryText(context),
                      selectedColor: colorScheme.onPrimaryContainer,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      leading: Icon(item.icon),
                      title: Text(
                        item.title,
                        style: TextStyle(
                          color: isSelected
                              ? colorScheme.onPrimaryContainer
                              : AppColors.primaryText(context),
                          fontSize: 14,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                      onTap: () => onSelected(index),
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

class _DashboardContent extends StatefulWidget {
  const _DashboardContent({required this.username, required this.refreshKey});

  final String username;
  final int refreshKey;

  @override
  State<_DashboardContent> createState() => _DashboardContentState();
}

class _DashboardContentState extends State<_DashboardContent> {
  late Future<_DashboardData> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  void didUpdateWidget(covariant _DashboardContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshKey != widget.refreshKey) {
      _future = _load();
    }
  }

  Future<_DashboardData> _load() async {
    final reports = context.read<ReportsRepository>();
    final barbers = context.read<BarberRepository>();
    final settings = context.read<SettingsRepository>();
    final now = DateTime.now();
    return _DashboardData(
      settings: await settings.getSettings(),
      todayRevenue: await reports.getTodayRevenue(),
      monthRevenue: await reports.getMonthRevenue(now.month, now.year),
      todayInvoiceCount: await reports.getTodayInvoiceCount(),
      barberCount: await barbers.getActiveBarberCount(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: FutureBuilder<_DashboardData>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final data = snapshot.data ?? const _DashboardData();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('لوحة التحكم', style: AppTextStyles.pageTitle(context)),
                const SizedBox(height: 6),
                Text(
                  'مرحبًا ${widget.username}، ${data.shopName}',
                  style: AppTextStyles.secondary(context),
                ),
                const SizedBox(height: 28),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 880;
                    return GridView.count(
                      crossAxisCount: isWide ? 4 : 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: isWide ? 1.65 : 2.15,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        DashboardStatCard(
                          title: 'إيراد اليوم',
                          value: _money(data.todayRevenue),
                          icon: Icons.today_outlined,
                        ),
                        DashboardStatCard(
                          title: 'إيراد الشهر',
                          value: _money(data.monthRevenue),
                          icon: Icons.calendar_month_outlined,
                        ),
                        DashboardStatCard(
                          title: 'عدد فواتير اليوم',
                          value: '${data.todayInvoiceCount}',
                          icon: Icons.receipt_outlined,
                        ),
                        DashboardStatCard(
                          title: 'عدد الحلاقين',
                          value: '${data.barberCount}',
                          icon: Icons.groups_outlined,
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: Card(
                    child: Center(
                      child: Text(
                        'استخدم القائمة الجانبية لإدارة النظام',
                        style: AppTextStyles.secondary(context),
                      ),
                    ),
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

class _ComingSoon extends StatelessWidget {
  const _ComingSoon({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.construction_outlined,
              size: 56,
              color: colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(title, style: AppTextStyles.pageTitle(context)),
            const SizedBox(height: 8),
            Text('قريبًا', style: AppTextStyles.secondary(context)),
          ],
        ),
      ),
    );
  }
}

class _DashboardMenuItem {
  const _DashboardMenuItem(this.title, this.icon);

  final String title;
  final IconData icon;
}

class _DashboardData {
  const _DashboardData({
    this.settings,
    this.todayRevenue = 0,
    this.monthRevenue = 0,
    this.todayInvoiceCount = 0,
    this.barberCount = 0,
  });

  final AppSettings? settings;
  final double todayRevenue;
  final double monthRevenue;
  final int todayInvoiceCount;
  final int barberCount;

  String get shopName {
    final value = settings?.shopName.trim() ?? '';
    return value.isEmpty ? 'صالون الرجولة' : value;
  }
}

String _money(double value) => '${value.toStringAsFixed(2)} ج.م';
