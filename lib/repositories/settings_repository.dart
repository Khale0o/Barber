import '../core/database/database_service.dart';
import '../models/app_settings.dart';

class SettingsRepository {
  const SettingsRepository(this._databaseService);

  final DatabaseService _databaseService;

  Future<AppSettings?> getSettings() async {
    final db = await _databaseService.database;
    final rows = await db.query(
      'app_settings',
      where: 'id = ?',
      whereArgs: [1],
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }

    return AppSettings.fromMap(rows.first);
  }

  Future<void> updateSettings(AppSettings settings) async {
    final db = await _databaseService.database;
    await db.update(
      'app_settings',
      settings.copyWith(updatedAt: DateTime.now().toIso8601String()).toMap(),
      where: 'id = ?',
      whereArgs: [settings.id],
    );
  }
}
