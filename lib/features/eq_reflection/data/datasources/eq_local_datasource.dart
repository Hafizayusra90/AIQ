import 'package:adapt_iq/core/constants/app_constants.dart';
import 'package:adapt_iq/core/storage/local_storage_interface.dart';
import 'package:adapt_iq/features/eq_reflection/data/models/eq_reflection_model.dart';
import 'package:adapt_iq/features/eq_reflection/domain/entities/emotional_state.dart';

abstract class EqLocalDataSource {
  Future<void> saveReflection(EqReflectionModel model);
  Future<EqReflectionModel?> getLatestReflection();
  Future<List<EqReflectionModel>> getReflectionHistory({int limit = 20});
}

class EqLocalDataSourceImpl implements EqLocalDataSource {
  final ILocalStorageService _storage;

  EqLocalDataSourceImpl(this._storage);

  @override
  Future<void> saveReflection(EqReflectionModel model) async {
    await _storage.put(
      AppConstants.eqReflectionBoxName,
      model.id,
      model.toMap(),
    );
    // Persist pointer to latest in preferences box so reflection box metrics stay pure
    await _storage.put(
      AppConstants.userPreferencesBoxName,
      'latest_reflection_id',
      model.id,
    );
  }

  @override
  Future<EqReflectionModel?> getLatestReflection() async {
    final latestId = _storage.get<String>(
      AppConstants.userPreferencesBoxName,
      'latest_reflection_id',
    );

    if (latestId != null) {
      final raw = _storage.get<dynamic>(AppConstants.eqReflectionBoxName, latestId);
      if (raw != null) {
        return EqReflectionModel.fromMap(Map<String, dynamic>.from(raw as Map));
      }
    }

    final history = await getReflectionHistory(limit: 1);
    if (history.isNotEmpty) {
      return history.first;
    }

    // Default seeded baseline
    final initial = EqReflectionModel(
      id: 'eq_seed_init',
      timestamp: DateTime.now().subtract(const Duration(hours: 1)),
      emotionalState: EmotionalState.focused,
      energyLevel: 7,
      stressLevel: 2,
      tags: const ['Baseline', 'Deep Work'],
      personalNote: 'Initial calibration entry.',
    );
    await saveReflection(initial);
    return initial;
  }

  @override
  Future<List<EqReflectionModel>> getReflectionHistory({int limit = 20}) async {
    final rawList = _storage.getAll<dynamic>(AppConstants.eqReflectionBoxName);
    final results = <EqReflectionModel>[];

    for (final item in rawList) {
      if (item is Map) {
        // Skip string keys or pointer entries
        if (item.containsKey('emotionalState')) {
          results.add(EqReflectionModel.fromMap(Map<String, dynamic>.from(item)));
        }
      }
    }

    results.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return results.take(limit).toList();
  }
}
