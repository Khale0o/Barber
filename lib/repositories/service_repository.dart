import '../core/database/database_service.dart';
import '../models/service_item.dart';

class ServiceRepository {
  const ServiceRepository(this._databaseService);

  final DatabaseService _databaseService;

  Future<List<ServiceItem>> getActiveServices() {
    return _getServices(where: 'is_active = ?', whereArgs: [1]);
  }

  Future<List<ServiceItem>> getAllServices() {
    return _getServices();
  }

  Future<int> addService(ServiceItem service) async {
    final db = await _databaseService.database;
    final now = DateTime.now().toIso8601String();
    final values =
        service.copyWith(createdAt: now, updatedAt: now, isActive: true).toMap()
          ..remove('id');

    return db.insert('services', values);
  }

  Future<int> updateService(ServiceItem service) async {
    final id = service.id;
    if (id == null) {
      throw ArgumentError('Service id is required for update.');
    }

    final db = await _databaseService.database;
    final values =
        service.copyWith(updatedAt: DateTime.now().toIso8601String()).toMap()
          ..remove('id')
          ..remove('created_at');

    return db.update('services', values, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deactivateService(int id) async {
    final db = await _databaseService.database;
    return db.update(
      'services',
      {'is_active': 0, 'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<ServiceItem>> _getServices({
    String? where,
    List<Object?>? whereArgs,
  }) async {
    final db = await _databaseService.database;
    final rows = await db.query(
      'services',
      where: where,
      whereArgs: whereArgs,
      orderBy: 'id DESC',
    );

    return rows.map(ServiceItem.fromMap).toList();
  }
}
