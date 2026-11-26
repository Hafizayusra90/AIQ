import 'package:adapt_iq/features/adaptive_learning/domain/entities/learning_module.dart';

class LearningModuleModel extends LearningModule {
  const LearningModuleModel({
    required super.id,
    required super.title,
    required super.topic,
    required super.estimatedMinutes,
    required super.format,
    required super.difficulty,
    super.progress,
    super.isCachedOffline,
    required super.summary,
    super.bulletPoints,
  });

  factory LearningModuleModel.fromEntity(LearningModule entity) {
    return LearningModuleModel(
      id: entity.id,
      title: entity.title,
      topic: entity.topic,
      estimatedMinutes: entity.estimatedMinutes,
      format: entity.format,
      difficulty: entity.difficulty,
      progress: entity.progress,
      isCachedOffline: entity.isCachedOffline,
      summary: entity.summary,
      bulletPoints: entity.bulletPoints,
    );
  }

  factory LearningModuleModel.fromMap(Map<String, dynamic> map) {
    return LearningModuleModel(
      id: map['id'] as String,
      title: map['title'] as String,
      topic: map['topic'] as String,
      estimatedMinutes: (map['estimatedMinutes'] as num?)?.toInt() ?? 15,
      format: ContentFormat.values.firstWhere(
        (f) => f.name == map['format'],
        orElse: () => ContentFormat.interactiveCode,
      ),
      difficulty: ModuleDifficulty.values.firstWhere(
        (d) => d.name == map['difficulty'],
        orElse: () => ModuleDifficulty.intermediate,
      ),
      progress: (map['progress'] as num?)?.toDouble() ?? 0.0,
      isCachedOffline: map['isCachedOffline'] as bool? ?? true,
      summary: map['summary'] as String? ?? '',
      bulletPoints: (map['bulletPoints'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'topic': topic,
      'estimatedMinutes': estimatedMinutes,
      'format': format.name,
      'difficulty': difficulty.name,
      'progress': progress,
      'isCachedOffline': isCachedOffline,
      'summary': summary,
      'bulletPoints': bulletPoints,
    };
  }
}
