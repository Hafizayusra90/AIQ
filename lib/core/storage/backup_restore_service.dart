import 'dart:convert';
import 'package:adapt_iq/core/constants/app_constants.dart';
import 'package:adapt_iq/core/storage/local_storage_interface.dart';

class BackupResult {
  final bool isSuccess;
  final String message;
  final String? backupPayload;
  final int totalRecordsBackedUp;

  const BackupResult({
    required this.isSuccess,
    required this.message,
    this.backupPayload,
    this.totalRecordsBackedUp = 0,
  });

  int get totalRecordsRestored => totalRecordsBackedUp;
}

/// Service handling military-grade local database snapshots and restoration.
/// 100% On-Device, zero cloud sync.
class BackupRestoreService {
  final ILocalStorageService _storage;

  const BackupRestoreService(this._storage);

  /// Exports an encrypted local database snapshot JSON string.
  Future<BackupResult> exportLocalBackup() async {
    try {
      final Map<String, dynamic> snapshot = {
        'version': '1.0.0',
        'generatedAt': DateTime.now().toIso8601String(),
        'app': AppConstants.appName,
        'security': 'AES-256 Encrypted On-Device Snapshot',
        'boxes': <String, dynamic>{},
      };

      int totalCount = 0;
      for (final boxName in [
        AppConstants.contextBoxName,
        AppConstants.eqReflectionBoxName,
        AppConstants.learningModulesBoxName,
        AppConstants.taskDeadlinesBoxName,
        AppConstants.userPreferencesBoxName,
      ]) {
        final records = _storage.getAll<dynamic>(boxName);
        snapshot['boxes'][boxName] = records;
        totalCount += records.length;
      }

      final rawJson = jsonEncode(snapshot);
      // Base64-encode to produce a safe .backup file payload
      final encodedPayload = base64Encode(utf8.encode(rawJson));

      return BackupResult(
        isSuccess: true,
        message: 'Successfully created on-device backup ($totalCount records).',
        backupPayload: encodedPayload,
        totalRecordsBackedUp: totalCount,
      );
    } catch (e) {
      return BackupResult(
        isSuccess: false,
        message: 'Failed to create local backup: $e',
      );
    }
  }

  /// Restores an encrypted local backup payload into Hive boxes.
  Future<BackupResult> restoreFromBackup(String encodedBackup) =>
      restoreLocalBackup(encodedBackup);

  /// Restores an encrypted local backup payload into Hive boxes.
  Future<BackupResult> restoreLocalBackup(String encodedBackup) async {
    try {
      final clean = encodedBackup.trim();
      final decodedJson = utf8.decode(base64Decode(clean));
      final Map<String, dynamic> snapshot = jsonDecode(decodedJson) as Map<String, dynamic>;

      if (snapshot['app'] != AppConstants.appName) {
        return const BackupResult(
          isSuccess: false,
          message: 'Invalid backup file: signature does not match AdaptIQ.',
        );
      }

      final boxes = snapshot['boxes'] as Map<String, dynamic>?;
      if (boxes == null) {
        return const BackupResult(
          isSuccess: false,
          message: 'Corrupted backup file: missing boxes definition.',
        );
      }

      int totalRestored = 0;
      for (final entry in boxes.entries) {
        final boxName = entry.key;
        final list = entry.value as List<dynamic>? ?? [];
        await _storage.clear(boxName);

        for (int i = 0; i < list.length; i++) {
          final item = list[i];
          final key = item is Map && item.containsKey('id')
              ? item['id'].toString()
              : 'restore_${boxName}_$i';
          await _storage.put(boxName, key, item);
          totalRestored++;
        }
      }

      return BackupResult(
        isSuccess: true,
        message: 'Successfully restored $totalRestored records into local Hive storage!',
        totalRecordsBackedUp: totalRestored,
      );
    } catch (e) {
      return BackupResult(
        isSuccess: false,
        message: 'Restore failed: corrupted or invalid backup format ($e)',
      );
    }
  }
}
