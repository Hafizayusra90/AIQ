import 'package:adapt_iq/core/utils/result.dart';
import 'package:adapt_iq/features/adaptive_learning/domain/repositories/adaptive_learning_repository.dart';

class UpdateModuleProgressUseCase {
  final AdaptiveLearningRepository _repository;

  UpdateModuleProgressUseCase(this._repository);

  Future<Result<void>> execute(String moduleId, double progress) async {
    return await _repository.updateProgress(moduleId, progress);
  }
}
