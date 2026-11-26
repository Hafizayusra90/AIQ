import 'dart:async';
import 'package:adapt_iq/core/usecase/usecase.dart';
import 'package:adapt_iq/features/context_engine/domain/entities/context_state.dart';
import 'package:adapt_iq/features/context_engine/domain/entities/study_mode.dart';
import 'package:adapt_iq/features/context_engine/domain/entities/task_deadline.dart';
import 'package:adapt_iq/features/context_engine/domain/repositories/context_repository.dart';
import 'package:adapt_iq/features/context_engine/domain/usecases/get_current_context_usecase.dart';
import 'package:adapt_iq/features/context_engine/domain/usecases/manage_deadlines_usecase.dart';
import 'package:flutter/foundation.dart';

class ContextEngineProvider extends ChangeNotifier {
  final GetCurrentContextUseCase _getCurrentContextUseCase;
  final ManageDeadlinesUseCase _manageDeadlinesUseCase;
  final ContextRepository _repository;

  ContextState? _contextState;
  List<TaskDeadline> _deadlines = [];
  bool _isLoading = false;
  String? _errorMessage;

  StreamSubscription<ContextState>? _streamSubscription;

  ContextEngineProvider({
    required GetCurrentContextUseCase getCurrentContextUseCase,
    required ManageDeadlinesUseCase manageDeadlinesUseCase,
    required ContextRepository repository,
  })  : _getCurrentContextUseCase = getCurrentContextUseCase,
        _manageDeadlinesUseCase = manageDeadlinesUseCase,
        _repository = repository {
    _init();
  }

  ContextState? get contextState => _contextState;
  List<TaskDeadline> get deadlines => _deadlines;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool get isOnline => _contextState?.isOnline ?? true;
  StudyMode get activeStudyMode => _contextState?.recommendedStudyMode ?? StudyMode.deepFocus;

  void _init() {
    refreshContext();
    _streamSubscription = _repository.watchContextState().listen((updatedState) {
      _contextState = updatedState;
      notifyListeners();
    });
  }

  Future<void> refreshContext() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _getCurrentContextUseCase(const NoParams());
    final deadlineResult = await _manageDeadlinesUseCase.getDeadlines();

    result.when(
      onSuccess: (state) => _contextState = state,
      onError: (failure) => _errorMessage = failure.message,
    );

    deadlineResult.when(
      onSuccess: (list) => _deadlines = list,
      onError: (failure) => _errorMessage = failure.message,
    );

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addNewDeadline({
    required String title,
    required String subject,
    required DateTime dueDate,
    DeadlinePriority priority = DeadlinePriority.moderate,
  }) async {
    final deadline = TaskDeadline(
      id: 'dl_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      subject: subject,
      dueDate: dueDate,
      priority: priority,
    );

    await _manageDeadlinesUseCase.addDeadline(deadline);
    await refreshContext();
  }

  Future<void> toggleDeadline(TaskDeadline deadline) async {
    await _manageDeadlinesUseCase.toggleComplete(deadline);
    await refreshContext();
  }

  Future<void> removeDeadline(String id) async {
    await _manageDeadlinesUseCase.deleteDeadline(id);
    await refreshContext();
  }

  @override
  void dispose() {
    _streamSubscription?.cancel();
    super.dispose();
  }
}
