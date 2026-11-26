import 'package:adapt_iq/core/utils/result.dart';
import 'package:adapt_iq/features/adaptive_learning/domain/entities/adaptation_profile.dart';
import 'package:adapt_iq/features/adaptive_learning/domain/entities/learning_module.dart';
import 'package:adapt_iq/features/adaptive_learning/domain/repositories/adaptive_learning_repository.dart';
import 'package:adapt_iq/features/context_engine/domain/entities/context_state.dart';
import 'package:adapt_iq/features/context_engine/domain/entities/study_mode.dart';
import 'package:adapt_iq/features/eq_reflection/domain/entities/emotional_state.dart';
import 'package:adapt_iq/features/eq_reflection/domain/entities/eq_reflection_entry.dart';

class RecommendedModulesOutput {
  final AdaptationProfile profile;
  final List<LearningModule> modules;

  const RecommendedModulesOutput({
    required this.profile,
    required this.modules,
  });
}

class GetRecommendedModulesUseCase {
  final AdaptiveLearningRepository _repository;

  GetRecommendedModulesUseCase(this._repository);

  Future<Result<RecommendedModulesOutput>> execute({
    required ContextState contextState,
    EqReflectionEntry? eqEntry,
  }) async {
    final modulesResult = await _repository.getModules();

    return modulesResult.when(
      onSuccess: (allModules) {
        final profile = _synthesizeAdaptationProfile(contextState, eqEntry);
        final sorted = _scoreAndSortModules(allModules, profile, contextState);
        return Success(RecommendedModulesOutput(profile: profile, modules: sorted));
      },
      onError: (failure) => Error(failure),
    );
  }

  AdaptationProfile _synthesizeAdaptationProfile(
    ContextState contextState,
    EqReflectionEntry? eqEntry,
  ) {
    final isOffline = !contextState.isOnline;
    final energy = eqEntry?.energyLevel ?? 6;
    final mood = eqEntry?.emotionalState ?? EmotionalState.calm;
    final isUrgentDeadline = contextState.nearestDeadline?.isDueWithin24Hours ?? false;

    // 1. Offline Air-gap Priority
    if (isOffline) {
      return const AdaptationProfile(
        preferredFormat: ContentFormat.microSummary,
        maxDurationMinutes: 15,
        preferredDifficulty: ModuleDifficulty.intermediate,
        filterOfflineOnly: true,
        adaptationHeadline: 'Air-Gapped Offline Vault Mode',
        cognitiveReasoning:
            'Network connectivity unavailable. Serving exclusively local-cached interactive modules and revision cards.',
      );
    }

    // 2. Urgent Deadline Approach (< 24h)
    if (isUrgentDeadline) {
      return AdaptationProfile(
        preferredFormat: ContentFormat.flashcards,
        maxDurationMinutes: 20,
        preferredDifficulty: ModuleDifficulty.advanced,
        filterOfflineOnly: false,
        adaptationHeadline: 'High-Yield Exam Sprint',
        cognitiveReasoning:
            'Target deadline "${contextState.nearestDeadline?.title}" is due soon. Emphasizing active recall drills and distilled architecture cards.',
      );
    }

    // 3. Low Energy or Overwhelmed State
    if (energy <= 3 || mood == EmotionalState.overwhelmed || mood == EmotionalState.fatigued) {
      return const AdaptationProfile(
        preferredFormat: ContentFormat.microSummary,
        maxDurationMinutes: 5,
        preferredDifficulty: ModuleDifficulty.beginner,
        filterOfflineOnly: false,
        adaptationHeadline: 'Gentle Cognitive Recharge',
        cognitiveReasoning:
            'Self-reported low energy or cognitive strain. Heavy synthesis reduced; showing bite-sized 3-5 minute concept refreshers.',
      );
    }

    // 4. Peak Energy / Focused Flow
    if (energy >= 7 || mood == EmotionalState.focused || mood == EmotionalState.energized) {
      return const AdaptationProfile(
        preferredFormat: ContentFormat.deepArchitecture,
        maxDurationMinutes: 45,
        preferredDifficulty: ModuleDifficulty.advanced,
        filterOfflineOnly: false,
        adaptationHeadline: 'Deep Focus Architectural Flow',
        cognitiveReasoning:
            'High alertness and optimal mood detected. Surfacing complex architectural tradeoffs, systems patterns, and coding modules.',
      );
    }

    // 5. Default Balanced Profile based on Time of Day
    if (contextState.recommendedStudyMode == StudyMode.spacedRepetition) {
      return const AdaptationProfile(
        preferredFormat: ContentFormat.flashcards,
        maxDurationMinutes: 15,
        preferredDifficulty: ModuleDifficulty.intermediate,
        filterOfflineOnly: false,
        adaptationHeadline: 'Evening Spaced Memory Consolidation',
        cognitiveReasoning:
            'Evening circadian cycle: optimal for spaced repetition and consolidating learned concepts into long-term memory.',
      );
    }

    return const AdaptationProfile(
      preferredFormat: ContentFormat.interactiveCode,
      maxDurationMinutes: 25,
      preferredDifficulty: ModuleDifficulty.intermediate,
      filterOfflineOnly: false,
      adaptationHeadline: 'Balanced Modular Learning',
      cognitiveReasoning:
          'Standard balanced mode matching moderate cognitive capacity and steady focus.',
    );
  }

  List<LearningModule> _scoreAndSortModules(
    List<LearningModule> list,
    AdaptationProfile profile,
    ContextState contextState,
  ) {
    final filtered = profile.filterOfflineOnly
        ? list.where((m) => m.isCachedOffline).toList()
        : List<LearningModule>.from(list);

    filtered.sort((a, b) {
      int scoreA = 0;
      int scoreB = 0;

      // Bonus if format matches preferred format
      if (a.format == profile.preferredFormat) scoreA += 10;
      if (b.format == profile.preferredFormat) scoreB += 10;

      // Bonus if within target duration
      if (a.estimatedMinutes <= profile.maxDurationMinutes) scoreA += 6;
      if (b.estimatedMinutes <= profile.maxDurationMinutes) scoreB += 6;

      // Bonus if difficulty matches
      if (a.difficulty == profile.preferredDifficulty) scoreA += 4;
      if (b.difficulty == profile.preferredDifficulty) scoreB += 4;

      // Prioritize uncompleted modules over finished
      if (!a.isCompleted) scoreA += 5;
      if (!b.isCompleted) scoreB += 5;

      return scoreB.compareTo(scoreA);
    });

    return filtered;
  }
}
