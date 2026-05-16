import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/database/database_service.dart';
import 'core/constants/app_brand.dart';
import 'core/theme/app_theme.dart';
import 'repositories/auth_repository.dart';
import 'repositories/barber_repository.dart';
import 'repositories/invoice_repository.dart';
import 'repositories/reports_repository.dart';
import 'repositories/service_repository.dart';
import 'repositories/settings_repository.dart';
import 'repositories/staff_advance_repository.dart';
import 'repositories/staff_deduction_repository.dart';
import 'services/backup_service.dart';
import 'screens/splash/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final databaseService = DatabaseService();
  await databaseService.initialize();

  runApp(BarberCashierApp(databaseService: databaseService));
}

class BarberCashierApp extends StatelessWidget {
  const BarberCashierApp({super.key, required this.databaseService});

  final DatabaseService databaseService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<DatabaseService>.value(value: databaseService),
        Provider<AuthRepository>(
          create: (_) => AuthRepository(databaseService),
        ),
        Provider<BarberRepository>(
          create: (_) => BarberRepository(databaseService),
        ),
        Provider<ServiceRepository>(
          create: (_) => ServiceRepository(databaseService),
        ),
        Provider<InvoiceRepository>(
          create: (_) => InvoiceRepository(databaseService),
        ),
        Provider<SettingsRepository>(
          create: (_) => SettingsRepository(databaseService),
        ),
        Provider<StaffAdvanceRepository>(
          create: (_) => StaffAdvanceRepository(databaseService),
        ),
        Provider<StaffDeductionRepository>(
          create: (_) => StaffDeductionRepository(databaseService),
        ),
        Provider<ReportsRepository>(
          create: (_) => ReportsRepository(databaseService),
        ),
        Provider<BackupService>(create: (_) => BackupService(databaseService)),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: AppBrand.windowTitle,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        locale: const Locale('ar'),
        builder: (context, child) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: const SplashScreen(),
      ),
    );
  }
}
