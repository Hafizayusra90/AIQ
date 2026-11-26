import 'package:adapt_iq/core/utils/result.dart';
import 'package:adapt_iq/features/adaptive_learning/domain/entities/learning_module.dart';
import 'package:adapt_iq/features/adaptive_learning/domain/repositories/adaptive_learning_repository.dart';
import 'package:adapt_iq/features/adaptive_learning/domain/usecases/get_recommended_modules_usecase.dart';
import 'package:adapt_iq/features/context_engine/domain/entities/context_state.dart';
import 'package:adapt_iq/features/context_engine/domain/entities/study_mode.dart';
import 'package:adapt_iq/features/eq_reflection/domain/entities/emotional_state.dart';
import 'package:adapt_iq/features/eq_reflection/domain/entities/eq_reflection_entry.dart';
import 'package:flutter_test/flutter_test.dart';

class MockAdaptiveLearningRepository implements AdaptiveLearningRepository {
  final List<LearningModule> modules;

  MockAdaptiveLearningRepository(this.modules);

  @override
  Future<Result<List<LearningModule>>> getModules() async {
    return Success(modules);
  }

  @override
  Future<Result<LearningModule?>> getModuleById(String id) async {
    final match = modules.where((m) => m.id == id).firstOrNull;
    return Success(match);
  }

  @override
  Future<Result<void>> updateProgress(String id, double progress) async {
    return const Success(null);
  }

  @override
  Future<Result<void>> saveModule(LearningModule module) async {
    return const Success(null);
  }
}

void main() {
  late MockAdaptiveLearningRepository repository;
  late GetRecommendedModulesUseCase useCase;

  final sampleModules = [
    const LearningModule(
      id: 'mod_deep',
      title: 'Advanced Distributed Consensus',
      topic: 'Architecture',
      estimatedMinutes: 45,
      format: ContentFormat.deepArchitecture,
      difficulty: ModuleDifficulty.advanced,
      summary: 'Deep synthesis',
    ),
    const LearningModule(
      id: 'mod_micro',
      title: '3-Min Micro Syntax',
      topic: 'Dart',
      estimatedMinutes: 3,
      format: ContentFormat.microSummary,
      difficulty: ModuleDifficulty.beginner,
      summary: 'Quick bite',
    ),
  ];

  setUp(() {
    repository = MockAdaptiveLearningRepository(sampleModules);
    useCase = GetRecommendedModulesUseCase(repository);
  });

  group('GetRecommendedModulesUseCase Tests', () {
    test('should prioritize micro-modules when user reports low energy/fatigued', () async {
      final contextState = ContextState(
        timePeriod: TimeOfDayPeriod.middayMomentum,
        isOnline: true,
        networkTypeDescription: 'Wi-Fi',
        recommendedStudyMode: StudyMode.microBite,
        recommendationRationale: 'Low battery',
        timestamp: DateTime(2026, 1, 1),
      );

      final eqEntry = EqReflectionEntry(
        id: 'eq_1',
        timestamp: DateTime(2026, 1, 1),
        emotionalState: EmotionalState.fatigued,
        energyLevel: 2,
      );

      final result = await useCase.execute(
        contextState: contextState,
        eqEntry: eqEntry,
      );

      expect(result.isSuccess, isTrue);
      final output = result.dataOrNull!;
      expect(output.modules.first.id, equals('mod_micro'));
      expect(output.profile.preferredFormat, equals(ContentFormat.microSummary));
    });

    test('should prioritize deep architecture when user reports focused & high energy', () async {
      final contextState = ContextState(
        timePeriod: TimeOfDayPeriod.morningFocus,
        isOnline: true,
        networkTypeDescription: 'Wi-Fi',
        recommendedStudyMode: StudyMode.deepFocus,
        recommendationRationale: 'Morning peak',
        timestamp: DateTime(2026, 1, 1),
      );

      final eqEntry = EqReflectionEntry(
        id: 'eq_2',
        timestamp: DateTime(2026, 1, 1),
        emotionalState: EmotionalState.focused,
        energyLevel: 9,
      );

      final result = await useCase.execute(
        contextState: contextState,
        eqEntry: eqEntry,
      );

      expect(result.isSuccess, isTrue);
      final output = result.dataOrNull!;
      expect(output.modules.first.id, equals('mod_deep'));
      expect(output.profile.preferredFormat, equals(ContentFormat.deepArchitecture));
    });
  });
}
