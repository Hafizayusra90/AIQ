import 'package:adapt_iq/core/constants/app_constants.dart';
import 'package:adapt_iq/core/storage/backup_restore_service.dart';
import 'package:adapt_iq/core/storage/local_storage_interface.dart';
import 'package:flutter_test/flutter_test.dart';

class MockLocalStorageService implements ILocalStorageService {
  final Map<String, Map<String, dynamic>> _boxes = {};

  @override
  Future<void> init() async {}

  @override
  Future<void> put<T>(String boxName, String key, T value) async {
    _boxes.putIfAbsent(boxName, () => {})[key] = value;
  }

  @override
  T? get<T>(String boxName, String key) => _boxes[boxName]?[key] as T?;

  @override
  List<T> getAll<T>(String boxName) => _boxes[boxName]?.values.cast<T>().toList() ?? [];

  @override
  Future<void> delete(String boxName, String key) async {
    _boxes[boxName]?.remove(key);
  }

  @override
  Future<int> clear(String boxName) async {
    final count = _boxes[boxName]?.length ?? 0;
    _boxes[boxName]?.clear();
    return count;
  }

  @override
  int count(String boxName) => _boxes[boxName]?.length ?? 0;

  @override
  bool containsKey(String boxName, String key) => _boxes[boxName]?.containsKey(key) ?? false;

  @override
  Future<void> purgeAllData() async {
    _boxes.clear();
  }

  @override
  Map<String, int> getStorageMetrics() => _boxes.map((k, v) => MapEntry(k, v.length));

  @override
  bool get isAesEncrypted => true;

  @override
  String get encryptionAlgorithm => 'AES-256-CBC';
}

void main() {
  late MockLocalStorageService storage;
  late BackupRestoreService backupService;

  setUp(() {
    storage = MockLocalStorageService();
    backupService = BackupRestoreService(storage);
  });

  group('BackupRestoreService Tests', () {
    test('exports and restores encrypted local snapshot successfully', () async {
      // Seed some test data
      await storage.put(AppConstants.learningModulesBoxName, 'mod_1', {'id': 'mod_1', 'title': 'Clean Architecture'});
      await storage.put(AppConstants.taskDeadlinesBoxName, 'task_1', {'id': 'task_1', 'subject': 'Distributed Systems'});

      // Export backup
      final exportResult = await backupService.exportLocalBackup();
      expect(exportResult.isSuccess, isTrue);
      expect(exportResult.totalRecordsBackedUp, 2);
      expect(exportResult.backupPayload, isNotNull);

      // Clear storage
      await storage.purgeAllData();
      expect(storage.count(AppConstants.learningModulesBoxName), 0);
      expect(storage.count(AppConstants.taskDeadlinesBoxName), 0);

      // Restore backup
      final restoreResult = await backupService.restoreFromBackup(exportResult.backupPayload!);
      expect(restoreResult.isSuccess, isTrue);
      expect(restoreResult.totalRecordsRestored, 2);
      expect(storage.count(AppConstants.learningModulesBoxName), 1);
      expect(storage.count(AppConstants.taskDeadlinesBoxName), 1);
    });

    test('fails gracefully on invalid payload', () async {
      final restoreResult = await backupService.restoreFromBackup('invalid_base64_payload_???');
      expect(restoreResult.isSuccess, isFalse);
    });
  });
}
