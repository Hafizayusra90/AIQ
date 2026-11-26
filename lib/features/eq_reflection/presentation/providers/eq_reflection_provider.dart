import 'dart:async';
import 'package:adapt_iq/core/usecase/usecase.dart';
import 'package:adapt_iq/features/eq_reflection/domain/entities/emotional_state.dart';
import 'package:adapt_iq/features/eq_reflection/domain/entities/eq_reflection_entry.dart';
import 'package:adapt_iq/features/eq_reflection/domain/repositories/eq_reflection_repository.dart';
import 'package:adapt_iq/features/eq_reflection/domain/usecases/get_latest_reflection_usecase.dart';
import 'package:adapt_iq/features/eq_reflection/domain/usecases/get_reflection_history_usecase.dart';
import 'package:adapt_iq/features/eq_reflection/domain/usecases/save_reflection_usecase.dart';
import 'package:flutter/foundation.dart';

class EqReflectionProvider extends ChangeNotifier {
  final SaveReflectionUseCase _saveReflectionUseCase;
  final GetLatestReflectionUseCase _getLatestReflectionUseCase;
  final GetReflectionHistoryUseCase _getReflectionHistoryUseCase;
  final EqReflectionRepository _repository;

  EqReflectionEntry? _latestReflection;
  List<EqReflectionEntry> _history = [];
  bool _isLoading = false;
  String? _errorMessage;

  StreamSubscription<EqReflectionEntry?>? _subscription;

  EqReflectionProvider({
    required SaveReflectionUseCase saveReflectionUseCase,
    required GetLatestReflectionUseCase getLatestReflectionUseCase,
    required GetReflectionHistoryUseCase getReflectionHistoryUseCase,
    required EqReflectionRepository repository,
  })  : _saveReflectionUseCase = saveReflectionUseCase,
        _getLatestReflectionUseCase = getLatestReflectionUseCase,
        _getReflectionHistoryUseCase = getReflectionHistoryUseCase,
        _repository = repository {
    _init();
  }

  EqReflectionEntry? get latestReflection => _latestReflection;
  List<EqReflectionEntry> get history => _history;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void _init() {
    refreshReflectionData();
    _subscription = _repository.watchLatestReflection().listen((entry) {
      if (entry != null) {
        _latestReflection = entry;
        _history.insert(0, entry);
        notifyListeners();
      }
    });
  }

  Future<void> refreshReflectionData() async {
    _isLoading = true;
    notifyListeners();

    final latestResult = await _getLatestReflectionUseCase(const NoParams());
    final historyResult = await _getReflectionHistoryUseCase(20);

    latestResult.when(
      onSuccess: (entry) => _latestReflection = entry,
      onError: (failure) => _errorMessage = failure.message,
    );

    historyResult.when(
      onSuccess: (list) => _history = list,
      onError: (failure) => _errorMessage = failure.message,
    );

    _isLoading = false;
    notifyListeners();
  }

  Future<void> recordCheckIn({
    required EmotionalState emotionalState,
    required int energyLevel,
    int stressLevel = 2,
    List<String> tags = const [],
    String? note,
  }) async {
    final entry = EqReflectionEntry(
      id: 'eq_${DateTime.now().millisecondsSinceEpoch}',
      timestamp: DateTime.now(),
      emotionalState: emotionalState,
      energyLevel: energyLevel,
      stressLevel: stressLevel,
      tags: tags,
      personalNote: note,
    );

    final result = await _saveReflectionUseCase(entry);
    result.when(
      onSuccess: (_) {
        _latestReflection = entry;
        _history.insert(0, entry);
        notifyListeners();
      },
      onError: (failure) {
        _errorMessage = failure.message;
        notifyListeners();
      },
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
