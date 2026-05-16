import '../core/database/database_service.dart';
import '../models/staff_deduction.dart';

class StaffDeductionRepository {
  const StaffDeductionRepository(this._databaseService);

  final DatabaseService _databaseService;

  Future<int> addDeduction(StaffDeduction deduction) async {
    final db = await _databaseService.database;
    return db.insert('staff_deductions', {
      ...deduction.toMap()..remove('id'),
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<List<StaffDeduction>> getDeductions() async {
    final db = await _databaseService.database;
    final rows = await db.query(
      'staff_deductions',
      orderBy: 'created_at DESC, id DESC',
    );
    return rows.map(StaffDeduction.fromMap).toList();
  }
}
