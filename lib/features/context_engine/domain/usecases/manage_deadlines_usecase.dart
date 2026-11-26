import 'package:adapt_iq/core/utils/result.dart';
import 'package:adapt_iq/features/context_engine/domain/entities/task_deadline.dart';
import 'package:adapt_iq/features/context_engine/domain/repositories/context_repository.dart';

class ManageDeadlinesUseCase {
  final ContextRepository _repository;

  ManageDeadlinesUseCase(this._repository);

  Future<Result<List<TaskDeadline>>> getDeadlines() async {
    return await _repository.getTaskDeadlines();
  }

  Future<Result<void>> addDeadline(TaskDeadline deadline) async {
    return await _repository.saveTaskDeadline(deadline);
  }

  Future<Result<void>> toggleComplete(TaskDeadline deadline) async {
    final updated = deadline.copyWith(isCompleted: !deadline.isCompleted);
    return await _repository.saveTaskDeadline(updated);
  }

  Future<Result<void>> deleteDeadline(String id) async {
    return await _repository.deleteTaskDeadline(id);
  }
}
