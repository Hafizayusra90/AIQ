import 'package:adapt_iq/features/context_engine/domain/entities/context_state.dart';
import 'package:adapt_iq/features/context_engine/domain/entities/study_mode.dart';
import 'package:adapt_iq/features/context_engine/domain/entities/task_deadline.dart';
import 'package:adapt_iq/features/eq_reflection/domain/entities/emotional_state.dart';

/// Pure domain service / use case calculating the optimal study mode.
class DetermineStudyModeUseCase {
  ({StudyMode mode, String rationale}) execute({
    required TimeOfDayPeriod period,
    required bool isOnline,
    TaskDeadline? nearestDeadline,
    EmotionalState? emotionalState,
    int? energyLevel, // 1 to 10
  }) {
    // 1. High Urgency Deadline Override (< 24 hours left)
    if (nearestDeadline != null && nearestDeadline.isDueWithin24Hours && !nearestDeadline.isCompleted) {
      return (
        mode: StudyMode.cramBurst,
        rationale: 'Urgent deadline approaching for "${nearestDeadline.title}". Focused high-yield summary mode prioritized.',
      );
    }

    // 2. Air-gapped Offline Mode (No internet connectivity)
    if (!isOnline) {
      return (
        mode: StudyMode.offlineReview,
        rationale: 'Device is offline. AdaptIQ switched seamlessly to local cached flashcards and downloaded audio modules.',
      );
    }

    // 3. User Reported Emotional State: Overwhelmed or Fatigued, or low energy
    if (emotionalState == EmotionalState.overwhelmed ||
        emotionalState == EmotionalState.fatigued ||
        (energyLevel != null && energyLevel <= 3)) {
      return (
        mode: StudyMode.microBite,
        rationale: 'Self-reported low energy/high cognitive load. Recommended low-friction 3-minute digestible segments.',
      );
    }

    // 4. Time-of-day heuristic
    switch (period) {
      case TimeOfDayPeriod.morningFocus:
        if (energyLevel == null || energyLevel >= 5) {
          return (
            mode: StudyMode.deepFocus,
            rationale: 'Morning analytical window: optimal cortisol & attention for heavy conceptual architecture and deep coding.',
          );
        } else {
          return (
            mode: StudyMode.microBite,
            rationale: 'Morning start with gentle warm-up modules.',
          );
        }

      case TimeOfDayPeriod.middayMomentum:
        return (
          mode: StudyMode.deepFocus,
          rationale: 'Midday problem-solving window. Ideal for code exercises and structured modules.',
        );

      case TimeOfDayPeriod.eveningReview:
        return (
          mode: StudyMode.spacedRepetition,
          rationale: 'Evening retention window. Spaced repetition consolidates concepts into long-term memory before sleep.',
        );

      case TimeOfDayPeriod.nightRestorative:
        return (
          mode: StudyMode.microBite,
          rationale: 'Late hours. Recommended low-contrast micro-bites and gentle review to avoid sleep disruption.',
        );
    }
  }
}
