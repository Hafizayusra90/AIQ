import 'package:adapt_iq/core/utils/result.dart';
import 'package:adapt_iq/features/adaptive_learning/domain/entities/learning_module.dart';

abstract class AdaptiveLearningRepository {
  Future<Result<List<LearningModule>>> getModules();
  Future<Result<LearningModule?>> getModuleById(String id);
  Future<Result<void>> updateProgress(String id, double progress);
  Future<Result<void>> saveModule(LearningModule module);
}
