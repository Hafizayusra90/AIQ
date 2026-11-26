import 'package:adapt_iq/core/error/failures.dart';
import 'package:adapt_iq/core/utils/result.dart';
import 'package:adapt_iq/features/adaptive_learning/data/datasources/learning_local_datasource.dart';
import 'package:adapt_iq/features/adaptive_learning/data/models/learning_module_model.dart';
import 'package:adapt_iq/features/adaptive_learning/domain/entities/learning_module.dart';
import 'package:adapt_iq/features/adaptive_learning/domain/repositories/adaptive_learning_repository.dart';

class AdaptiveLearningRepositoryImpl implements AdaptiveLearningRepository {
  final LearningLocalDataSource _localDataSource;

  AdaptiveLearningRepositoryImpl(this._localDataSource);

  @override
  Future<Result<List<LearningModule>>> getModules() async {
    try {
      final list = await _localDataSource.getModules();
      return Success(list);
    } catch (e) {
      return Error(AdaptiveLearningFailure('Failed to fetch modules: $e'));
    }
  }

  @override
  Future<Result<LearningModule?>> getModuleById(String id) async {
    try {
      final module = await _localDataSource.getModuleById(id);
      return Success(module);
    } catch (e) {
      return Error(AdaptiveLearningFailure('Failed to fetch module $id: $e'));
    }
  }

  @override
  Future<Result<void>> updateProgress(String id, double progress) async {
    try {
      await _localDataSource.updateProgress(id, progress);
      return const Success(null);
    } catch (e) {
      return Error(AdaptiveLearningFailure('Failed to update progress: $e'));
    }
  }

  @override
  Future<Result<void>> saveModule(LearningModule module) async {
    try {
      await _localDataSource.saveModule(LearningModuleModel.fromEntity(module));
      return const Success(null);
    } catch (e) {
      return Error(AdaptiveLearningFailure('Failed to save module: $e'));
    }
  }
}
