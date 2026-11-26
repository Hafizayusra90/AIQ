import 'package:adapt_iq/core/constants/app_constants.dart';
import 'package:adapt_iq/core/storage/local_storage_interface.dart';
import 'package:adapt_iq/features/context_engine/data/models/context_state_model.dart';
import 'package:adapt_iq/features/context_engine/data/models/task_deadline_model.dart';
import 'package:adapt_iq/features/context_engine/domain/entities/task_deadline.dart';

abstract class ContextLocalDataSource {
  Future<void> cacheContextState(ContextStateModel model);
  ContextStateModel? getCachedContextState();
  Future<List<TaskDeadlineModel>> getDeadlines();
  Future<void> saveDeadline(TaskDeadlineModel deadline);
  Future<void> deleteDeadline(String id);
}

class ContextLocalDataSourceImpl implements ContextLocalDataSource {
  final ILocalStorageService _storage;

  ContextLocalDataSourceImpl(this._storage);

  @override
  Future<void> cacheContextState(ContextStateModel model) async {
    await _storage.put(
      AppConstants.contextBoxName,
      'latest_context',
      model.toMap(),
    );
  }

  @override
  ContextStateModel? getCachedContextState() {
    final raw = _storage.get<dynamic>(AppConstants.contextBoxName, 'latest_context');
    if (raw == null) return null;
    return ContextStateModel.fromMap(Map<String, dynamic>.from(raw as Map));
  }

  @override
  Future<List<TaskDeadlineModel>> getDeadlines() async {
    final rawList = _storage.getAll<dynamic>(AppConstants.taskDeadlinesBoxName);

    if (rawList.isEmpty) {
      // Seed initial sample deadlines for immediate interactive demo
      final initialDeadlines = _seedInitialDeadlines();
      for (final item in initialDeadlines) {
        await saveDeadline(item);
      }
      return initialDeadlines;
    }

    return rawList.map((item) {
      return TaskDeadlineModel.fromMap(Map<String, dynamic>.from(item as Map));
    }).toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
  }

  @override
  Future<void> saveDeadline(TaskDeadlineModel deadline) async {
    await _storage.put(
      AppConstants.taskDeadlinesBoxName,
      deadline.id,
      deadline.toMap(),
    );
  }

  @override
  Future<void> deleteDeadline(String id) async {
    await _storage.delete(AppConstants.taskDeadlinesBoxName, id);
  }

  List<TaskDeadlineModel> _seedInitialDeadlines() {
    final now = DateTime.now();
    return [
      TaskDeadlineModel(
        id: 'dl_1',
        title: 'Distributed Systems Architecture Quiz',
        subject: 'Computer Science 401',
        dueDate: now.add(const Duration(hours: 18)),
        priority: DeadlinePriority.urgent,
        isCompleted: false,
      ),
      TaskDeadlineModel(
        id: 'dl_2',
        title: 'Clean Architecture State Pattern Milestone',
        subject: 'Advanced Mobile Systems',
        dueDate: now.add(const Duration(days: 2, hours: 6)),
        priority: DeadlinePriority.moderate,
        isCompleted: false,
      ),
      TaskDeadlineModel(
        id: 'dl_3',
        title: 'End-to-End Cryptography Paper Review',
        subject: 'Information Security',
        dueDate: now.add(const Duration(days: 5)),
        priority: DeadlinePriority.planned,
        isCompleted: false,
      ),
    ];
  }
}
