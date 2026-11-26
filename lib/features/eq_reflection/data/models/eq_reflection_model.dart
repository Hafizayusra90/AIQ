import 'package:adapt_iq/features/eq_reflection/domain/entities/emotional_state.dart';
import 'package:adapt_iq/features/eq_reflection/domain/entities/eq_reflection_entry.dart';

class EqReflectionModel extends EqReflectionEntry {
  const EqReflectionModel({
    required super.id,
    required super.timestamp,
    required super.emotionalState,
    required super.energyLevel,
    super.stressLevel,
    super.tags,
    super.personalNote,
  });

  factory EqReflectionModel.fromEntity(EqReflectionEntry entity) {
    return EqReflectionModel(
      id: entity.id,
      timestamp: entity.timestamp,
      emotionalState: entity.emotionalState,
      energyLevel: entity.energyLevel,
      stressLevel: entity.stressLevel,
      tags: entity.tags,
      personalNote: entity.personalNote,
    );
  }

  factory EqReflectionModel.fromMap(Map<String, dynamic> map) {
    return EqReflectionModel(
      id: map['id'] as String,
      timestamp: DateTime.parse(map['timestamp'] as String),
      emotionalState: EmotionalState.values.firstWhere(
        (s) => s.name == map['emotionalState'],
        orElse: () => EmotionalState.calm,
      ),
      energyLevel: (map['energyLevel'] as num?)?.toInt() ?? 5,
      stressLevel: (map['stressLevel'] as num?)?.toInt() ?? 2,
      tags: (map['tags'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      personalNote: map['personalNote'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'emotionalState': emotionalState.name,
      'energyLevel': energyLevel,
      'stressLevel': stressLevel,
      'tags': tags,
      'personalNote': personalNote,
    };
  }
}
