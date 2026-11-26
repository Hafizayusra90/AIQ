import 'package:adapt_iq/core/utils/result.dart';
import 'package:adapt_iq/features/context_engine/domain/entities/context_state.dart';
import 'package:adapt_iq/features/context_engine/domain/entities/task_deadline.dart';

/// Clean Architecture Repository contract for managing contextual signals and task deadlines.
abstract class ContextRepository {
  /// Evaluates current environment signals (connectivity, time, deadlines)
  /// and returns a fresh [ContextState].
  Future<Result<ContextState>> evaluateCurrentContext();

  /// Retrieves all persisted deadlines from local Hive storage.
  Future<Result<List<TaskDeadline>>> getTaskDeadlines();

  /// Creates or updates a local task deadline.
  Future<Result<void>> saveTaskDeadline(TaskDeadline deadline);

  /// Deletes a deadline by its [id].
  Future<Result<void>> deleteTaskDeadline(String id);

  /// Subscribes to connectivity and time changes to emit updated context state.
  Stream<ContextState> watchContextState();
}
