import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';

import '../core/database/database_service.dart';

class BackupService {
  const BackupService(this._databaseService);

  final DatabaseService _databaseService;

  Future<String?> exportBackup() async {
    final timestamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    final outputPath = await FilePicker.platform.saveFile(
      dialogTitle: 'إنشاء نسخة احتياطية',
      fileName: 'barber_backup_$timestamp.db',
      type: FileType.custom,
      allowedExtensions: ['db'],
    );

    if (outputPath == null) {
      return null;
    }

    final sourcePath = await _databaseService.getDatabasePath();
    await File(sourcePath).copy(outputPath);
    return outputPath;
  }

  Future<bool> restoreBackup() async {
    final result = await FilePicker.platform.pickFiles(
      dialogTitle: 'استعادة نسخة احتياطية',
      type: FileType.custom,
      allowedExtensions: ['db'],
      allowMultiple: false,
    );

    final selectedPath = result?.files.single.path;
    if (selectedPath == null) {
      return false;
    }

    final targetPath = await _databaseService.getDatabasePath();
    await _databaseService.close();
    await File(selectedPath).copy(targetPath);
    await _databaseService.initialize();
    return true;
  }
}
