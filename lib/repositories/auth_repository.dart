import '../core/database/database_service.dart';
import '../models/app_user.dart';

class AuthRepository {
  const AuthRepository(this._databaseService);

  final DatabaseService _databaseService;

  Future<AppUser?> login({
    required String username,
    required String password,
  }) async {
    final db = await _databaseService.database;
    final rows = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username.trim(), password],
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }

    return AppUser.fromMap(rows.first);
  }
}
