import '../core/database/database_service.dart';

/// The desktop backup UI is unavailable for an IndexedDB-backed database.
class BackupService {
  const BackupService(DatabaseService database);
  Future<String?> exportBackup() async => null;
  Future<bool> restoreBackup() async => false;
}
