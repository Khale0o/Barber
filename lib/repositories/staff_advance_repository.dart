import '../core/database/database_service.dart';
import '../models/staff_advance.dart';

class StaffAdvanceRepository {
  const StaffAdvanceRepository(this._databaseService);

  final DatabaseService _databaseService;

  Future<int> addAdvance(StaffAdvance advance) async {
    final db = await _databaseService.database;
    return db.insert('staff_advances', {
      ...advance.toMap()..remove('id'),
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<List<StaffAdvance>> getAdvances() async {
    final db = await _databaseService.database;
    final rows = await db.query(
      'staff_advances',
      orderBy: 'created_at DESC, id DESC',
    );
    return rows.map(StaffAdvance.fromMap).toList();
  }
}
