import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../constants/app_constants.dart';

class DatabaseService {
  Database? _database;
  String? _databasePath;

  Future<Database> get database async {
    final existingDatabase = _database;
    if (existingDatabase != null) {
      return existingDatabase;
    }

    return initialize();
  }

  Future<Database> initialize() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;

    final supportDirectory = await getApplicationSupportDirectory();
    final databasePath = p.join(
      supportDirectory.path,
      AppConstants.databaseName,
    );
    _databasePath = databasePath;

    _database = await databaseFactory.openDatabase(
      databasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await _createTables(db);
          await _seedDefaults(db);
        },
        onOpen: (db) async {
          await _createTables(db);
          await _seedDefaults(db);
        },
      ),
    );

    return _database!;
  }

  Future<String> getDatabasePath() async {
    if (_databasePath != null) {
      return _databasePath!;
    }

    final supportDirectory = await getApplicationSupportDirectory();
    _databasePath = p.join(supportDirectory.path, AppConstants.databaseName);
    return _databasePath!;
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }

  Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS app_settings (
        id INTEGER PRIMARY KEY,
        shop_name TEXT,
        shop_phone TEXT,
        shop_address TEXT,
        invoice_footer TEXT,
        created_at TEXT,
        updated_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE,
        password TEXT,
        role TEXT,
        created_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS barbers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT,
        commission_type TEXT NOT NULL,
        commission_value REAL NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT,
        updated_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS services (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        price REAL NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT,
        updated_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS invoices (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        invoice_number TEXT NOT NULL UNIQUE,
        customer_name TEXT,
        barber_id INTEGER NOT NULL,
        barber_name TEXT NOT NULL,
        subtotal REAL NOT NULL,
        discount REAL NOT NULL DEFAULT 0,
        total REAL NOT NULL,
        payment_method TEXT NOT NULL,
        notes TEXT,
        created_at TEXT,
        updated_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS invoice_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        invoice_id INTEGER NOT NULL,
        service_id INTEGER NOT NULL,
        service_name TEXT NOT NULL,
        price REAL NOT NULL,
        quantity INTEGER NOT NULL DEFAULT 1,
        total REAL NOT NULL,
        created_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS staff_advances (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        barber_id INTEGER NOT NULL,
        barber_name TEXT NOT NULL,
        amount REAL NOT NULL,
        reason TEXT,
        created_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS staff_deductions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        barber_id INTEGER NOT NULL,
        barber_name TEXT NOT NULL,
        amount REAL NOT NULL,
        reason TEXT,
        created_at TEXT
      )
    ''');
  }

  Future<void> _seedDefaults(Database db) async {
    final now = DateTime.now().toIso8601String();

    final adminCount = await _count(
      db,
      'SELECT COUNT(*) FROM users WHERE username = ?',
      [AppConstants.defaultUsername],
    );

    if (adminCount == 0) {
      await db.insert('users', {
        'username': AppConstants.defaultUsername,
        'password': AppConstants.defaultPassword,
        'role': AppConstants.defaultRole,
        'created_at': now,
      });
    }

    final settingsCount = await _count(
      db,
      'SELECT COUNT(*) FROM app_settings WHERE id = 1',
    );

    if (settingsCount == 0) {
      await db.insert('app_settings', {
        'id': 1,
        'shop_name': AppConstants.defaultShopName,
        'shop_phone': AppConstants.defaultShopPhone,
        'shop_address': AppConstants.defaultShopAddress,
        'invoice_footer': AppConstants.defaultInvoiceFooter,
        'created_at': now,
        'updated_at': now,
      });
    }

    final servicesCount = await _count(db, 'SELECT COUNT(*) FROM services');

    if (servicesCount == 0) {
      final defaultServices = [
        ('قص شعر', 100.0),
        ('حلاقة دقن', 60.0),
        ('شعر ودقن', 150.0),
        ('تنظيف بشرة', 200.0),
        ('ماسك', 120.0),
      ];

      for (final service in defaultServices) {
        await db.insert('services', {
          'name': service.$1,
          'price': service.$2,
          'is_active': 1,
          'created_at': now,
          'updated_at': now,
        });
      }
    }
  }

  Future<int> _count(
    Database db,
    String sql, [
    List<Object?> arguments = const [],
  ]) async {
    final result = await db.rawQuery(sql, arguments);
    return result.first.values.first as int? ?? 0;
  }
}
