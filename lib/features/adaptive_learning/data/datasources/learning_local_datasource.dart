import 'package:adapt_iq/core/constants/app_constants.dart';
import 'package:adapt_iq/core/storage/local_storage_interface.dart';
import 'package:adapt_iq/features/adaptive_learning/data/datasources/mock_curriculum_seed.dart';
import 'package:adapt_iq/features/adaptive_learning/data/models/learning_module_model.dart';

abstract class LearningLocalDataSource {
  Future<List<LearningModuleModel>> getModules();
  Future<LearningModuleModel?> getModuleById(String id);
  Future<void> saveModule(LearningModuleModel module);
  Future<void> updateProgress(String id, double progress);
}

class LearningLocalDataSourceImpl implements LearningLocalDataSource {
  final ILocalStorageService _storage;

  LearningLocalDataSourceImpl(this._storage);

  @override
  Future<List<LearningModuleModel>> getModules() async {
    final rawList = _storage.getAll<dynamic>(AppConstants.learningModulesBoxName);

    if (rawList.isEmpty) {
      // Seed curriculum
      final seeds = MockCurriculumSeed.getInitialModules();
      for (final seed in seeds) {
        await saveModule(seed);
      }
      return seeds;
    }

    return rawList.map((item) {
      return LearningModuleModel.fromMap(Map<String, dynamic>.from(item as Map));
    }).toList();
  }

  @override
  Future<LearningModuleModel?> getModuleById(String id) async {
    final raw = _storage.get<dynamic>(AppConstants.learningModulesBoxName, id);
    if (raw == null) return null;
    return LearningModuleModel.fromMap(Map<String, dynamic>.from(raw as Map));
  }

  @override
  Future<void> saveModule(LearningModuleModel module) async {
    await _storage.put(
      AppConstants.learningModulesBoxName,
      module.id,
      module.toMap(),
    );
  }

  @override
  Future<void> updateProgress(String id, double progress) async {
    final module = await getModuleById(id);
    if (module != null) {
      final updated = module.copyWith(progress: progress.clamp(0.0, 1.0));
      await saveModule(LearningModuleModel.fromEntity(updated));
    }
  }
}
