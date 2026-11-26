import 'package:adapt_iq/features/eq_reflection/domain/entities/emotional_state.dart';
import 'package:equatable/equatable.dart';

/// Represents a single camera-free, self-reported EQ check-in entry.
class EqReflectionEntry extends Equatable {
  final String id;
  final DateTime timestamp;
  final EmotionalState emotionalState;
  final int energyLevel; // 1 to 10
  final int stressLevel; // 1 to 5
  final List<String> tags;
  final String? personalNote;

  const EqReflectionEntry({
    required this.id,
    required this.timestamp,
    required this.emotionalState,
    required this.energyLevel,
    this.stressLevel = 2,
    this.tags = const [],
    this.personalNote,
  });

  bool get isHighCognitiveLoad =>
      emotionalState == EmotionalState.overwhelmed ||
      emotionalState == EmotionalState.fatigued ||
      energyLevel <= 3;

  @override
  List<Object?> get props => [
        id,
        timestamp,
        emotionalState,
        energyLevel,
        stressLevel,
        tags,
        personalNote,
      ];
}
