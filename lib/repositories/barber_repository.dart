import '../core/database/database_service.dart';
import '../models/barber.dart';

class BarberRepository {
  const BarberRepository(this._databaseService);

  final DatabaseService _databaseService;

  Future<List<Barber>> getActiveBarbers() {
    return _getBarbers(where: 'is_active = ?', whereArgs: [1]);
  }

  Future<List<Barber>> getAllBarbers() {
    return _getBarbers();
  }

  Future<int> getActiveBarberCount() async {
    final db = await _databaseService.database;
    final rows = await db.rawQuery(
      'SELECT COUNT(*) AS count FROM barbers WHERE is_active = ?',
      [1],
    );
    return (rows.first['count'] as num?)?.toInt() ?? 0;
  }

  Future<int> addBarber(Barber barber) async {
    final db = await _databaseService.database;
    final now = DateTime.now().toIso8601String();
    final values =
        barber.copyWith(createdAt: now, updatedAt: now, isActive: true).toMap()
          ..remove('id');

    return db.insert('barbers', values);
  }

  Future<int> updateBarber(Barber barber) async {
    final id = barber.id;
    if (id == null) {
      throw ArgumentError('Barber id is required for update.');
    }

    final db = await _databaseService.database;
    final values =
        barber.copyWith(updatedAt: DateTime.now().toIso8601String()).toMap()
          ..remove('id')
          ..remove('created_at');

    return db.update('barbers', values, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deactivateBarber(int id) async {
    final db = await _databaseService.database;
    return db.update(
      'barbers',
      {'is_active': 0, 'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Barber>> _getBarbers({
    String? where,
    List<Object?>? whereArgs,
  }) async {
    final db = await _databaseService.database;
    final rows = await db.query(
      'barbers',
      where: where,
      whereArgs: whereArgs,
      orderBy: 'id DESC',
    );

    return rows.map(Barber.fromMap).toList();
  }
}
