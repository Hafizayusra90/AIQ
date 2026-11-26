/// Contract for local zero-cloud storage adapters (Hive / SQLite).
/// Guarantees that all repositories interact with persistence uniformly
/// without vendor lock-in.
abstract class ILocalStorageService {
  /// Initializes the local storage engine and registers schema adapters.
  Future<void> init();

  /// Saves or updates a value at [key] inside [boxName].
  Future<void> put<T>(String boxName, String key, T value);

  /// Retrieves a typed value by [key] from [boxName], or null if absent.
  T? get<T>(String boxName, String key);

  /// Retrieves all values stored within [boxName].
  List<T> getAll<T>(String boxName);

  /// Removes an entry at [key] inside [boxName].
  Future<void> delete(String boxName, String key);

  /// Clears all entries within [boxName].
  Future<int> clear(String boxName);

  /// Returns total count of entries stored inside [boxName].
  int count(String boxName);

  /// Returns a boolean indicating if [key] exists in [boxName].
  bool containsKey(String boxName, String key);

  /// Clears all local boxes across the entire application (Irreversible Data Wipe).
  Future<void> purgeAllData();

  /// Calculates total entries stored across all boxes for Privacy Audits.
  Map<String, int> getStorageMetrics();

  /// Whether local boxes are encrypted with AES-256 on physical disk.
  bool get isAesEncrypted;

  /// Name of the encryption cipher standard.
  String get encryptionAlgorithm;
}
