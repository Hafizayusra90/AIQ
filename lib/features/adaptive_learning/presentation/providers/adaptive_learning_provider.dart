import 'package:adapt_iq/features/adaptive_learning/domain/entities/adaptation_profile.dart';
import 'package:adapt_iq/features/adaptive_learning/domain/entities/learning_module.dart';
import 'package:adapt_iq/features/adaptive_learning/domain/usecases/get_recommended_modules_usecase.dart';
import 'package:adapt_iq/features/adaptive_learning/domain/usecases/update_module_progress_usecase.dart';
import 'package:adapt_iq/features/context_engine/domain/entities/context_state.dart';
import 'package:adapt_iq/features/eq_reflection/domain/entities/eq_reflection_entry.dart';
import 'package:flutter/foundation.dart';

class AdaptiveLearningProvider extends ChangeNotifier {
  final GetRecommendedModulesUseCase _getRecommendedModulesUseCase;
  final UpdateModuleProgressUseCase _updateProgressUseCase;

  List<LearningModule> _recommendedModules = [];
  AdaptationProfile? _adaptationProfile;
  bool _isLoading = false;
  String? _errorMessage;

  AdaptiveLearningProvider({
    required GetRecommendedModulesUseCase getRecommendedModulesUseCase,
    required UpdateModuleProgressUseCase updateProgressUseCase,
  })  : _getRecommendedModulesUseCase = getRecommendedModulesUseCase,
        _updateProgressUseCase = updateProgressUseCase;

  List<LearningModule> get recommendedModules => _recommendedModules;
  AdaptationProfile? get adaptationProfile => _adaptationProfile;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Recalculates curriculum rankings given latest context state and optional EQ entry.
  Future<void> adaptCurriculum({
    required ContextState contextState,
    EqReflectionEntry? eqEntry,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _getRecommendedModulesUseCase.execute(
      contextState: contextState,
      eqEntry: eqEntry,
    );

    result.when(
      onSuccess: (output) {
        _adaptationProfile = output.profile;
        _recommendedModules = output.modules;
      },
      onError: (failure) {
        _errorMessage = failure.message;
      },
    );

    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateProgress(String moduleId, double progress) async {
    await _updateProgressUseCase.execute(moduleId, progress);

    // Update in-memory list
    final index = _recommendedModules.indexWhere((m) => m.id == moduleId);
    if (index != -1) {
      _recommendedModules[index] =
          _recommendedModules[index].copyWith(progress: progress);
      notifyListeners();
    }
  }
}
