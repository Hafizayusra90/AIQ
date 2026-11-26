import 'package:adapt_iq/features/context_engine/data/models/task_deadline_model.dart';
import 'package:adapt_iq/features/context_engine/domain/entities/context_state.dart';
import 'package:adapt_iq/features/context_engine/domain/entities/study_mode.dart';

class ContextStateModel extends ContextState {
  const ContextStateModel({
    required super.timePeriod,
    required super.isOnline,
    required super.networkTypeDescription,
    super.nearestDeadline,
    required super.recommendedStudyMode,
    required super.recommendationRationale,
    required super.timestamp,
  });

  factory ContextStateModel.fromEntity(ContextState entity) {
    return ContextStateModel(
      timePeriod: entity.timePeriod,
      isOnline: entity.isOnline,
      networkTypeDescription: entity.networkTypeDescription,
      nearestDeadline: entity.nearestDeadline,
      recommendedStudyMode: entity.recommendedStudyMode,
      recommendationRationale: entity.recommendationRationale,
      timestamp: entity.timestamp,
    );
  }

  factory ContextStateModel.fromMap(Map<String, dynamic> map) {
    return ContextStateModel(
      timePeriod: TimeOfDayPeriod.values.firstWhere(
        (t) => t.name == map['timePeriod'],
        orElse: () => TimeOfDayPeriod.morningFocus,
      ),
      isOnline: map['isOnline'] as bool? ?? true,
      networkTypeDescription: map['networkTypeDescription'] as String? ?? 'Local Network',
      nearestDeadline: map['nearestDeadline'] != null
          ? TaskDeadlineModel.fromMap(Map<String, dynamic>.from(map['nearestDeadline'] as Map))
          : null,
      recommendedStudyMode: StudyMode.values.firstWhere(
        (m) => m.name == map['recommendedStudyMode'],
        orElse: () => StudyMode.deepFocus,
      ),
      recommendationRationale: map['recommendationRationale'] as String? ?? '',
      timestamp: DateTime.parse(map['timestamp'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'timePeriod': timePeriod.name,
      'isOnline': isOnline,
      'networkTypeDescription': networkTypeDescription,
      'nearestDeadline': nearestDeadline != null
          ? TaskDeadlineModel.fromEntity(nearestDeadline!).toMap()
          : null,
      'recommendedStudyMode': recommendedStudyMode.name,
      'recommendationRationale': recommendationRationale,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}
