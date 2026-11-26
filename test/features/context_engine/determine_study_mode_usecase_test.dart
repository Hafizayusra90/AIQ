import 'package:adapt_iq/features/context_engine/domain/entities/context_state.dart';
import 'package:adapt_iq/features/context_engine/domain/entities/study_mode.dart';
import 'package:adapt_iq/features/context_engine/domain/entities/task_deadline.dart';
import 'package:adapt_iq/features/context_engine/domain/usecases/determine_study_mode_usecase.dart';
import 'package:adapt_iq/features/eq_reflection/domain/entities/emotional_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late DetermineStudyModeUseCase useCase;

  setUp(() {
    useCase = DetermineStudyModeUseCase();
  });

  group('DetermineStudyModeUseCase Unit Tests', () {
    test('should return cramBurst if active deadline is due within 24 hours', () {
      final deadline = TaskDeadline(
        id: 'dl_urgent',
        title: 'Distributed Systems Exam',
        subject: 'CS',
        dueDate: DateTime.now().add(const Duration(hours: 12)),
      );

      final outcome = useCase.execute(
        period: TimeOfDayPeriod.morningFocus,
        isOnline: true,
        nearestDeadline: deadline,
      );

      expect(outcome.mode, equals(StudyMode.cramBurst));
      expect(outcome.rationale, contains('Urgent deadline'));
    });

    test('should return offlineReview if device is offline without urgent deadline', () {
      final outcome = useCase.execute(
        period: TimeOfDayPeriod.morningFocus,
        isOnline: false,
      );

      expect(outcome.mode, equals(StudyMode.offlineReview));
      expect(outcome.rationale, contains('offline'));
    });

    test('should return microBite if user self-reports overwhelmed or fatigued', () {
      final outcome = useCase.execute(
        period: TimeOfDayPeriod.morningFocus,
        isOnline: true,
        emotionalState: EmotionalState.overwhelmed,
        energyLevel: 2,
      );

      expect(outcome.mode, equals(StudyMode.microBite));
      expect(outcome.rationale, contains('low energy/high cognitive load'));
    });

    test('should return deepFocus during morning with high energy', () {
      final outcome = useCase.execute(
        period: TimeOfDayPeriod.morningFocus,
        isOnline: true,
        energyLevel: 8,
      );

      expect(outcome.mode, equals(StudyMode.deepFocus));
    });

    test('should return spacedRepetition during evening synthesis window', () {
      final outcome = useCase.execute(
        period: TimeOfDayPeriod.eveningReview,
        isOnline: true,
        energyLevel: 6,
      );

      expect(outcome.mode, equals(StudyMode.spacedRepetition));
    });
  });
}
