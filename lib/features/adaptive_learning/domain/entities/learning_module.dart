import 'package:equatable/equatable.dart';

enum ContentFormat {
  deepArchitecture(label: 'Architecture Deep-Dive', iconName: 'architecture'),
  interactiveCode(label: 'Interactive Coding', iconName: 'code'),
  microSummary(label: '3-Min Micro-Bite', iconName: 'bolt'),
  audioTranscript(label: 'Audio & Digest', iconName: 'headphones'),
  flashcards(label: 'Spaced Recall Cards', iconName: 'style');

  final String label;
  final String iconName;
  const ContentFormat({required this.label, required this.iconName});
}

enum ModuleDifficulty {
  beginner(label: 'Introductory', level: 1),
  intermediate(label: 'Core Practitioner', level: 2),
  advanced(label: 'Senior Architect', level: 3),
  master(label: 'System Specialist', level: 4);

  final String label;
  final int level;
  const ModuleDifficulty({required this.label, required this.level});
}

class LearningModule extends Equatable {
  final String id;
  final String title;
  final String topic;
  final int estimatedMinutes;
  final ContentFormat format;
  final ModuleDifficulty difficulty;
  final double progress; // 0.0 to 1.0
  final bool isCachedOffline;
  final String summary;
  final List<String> bulletPoints;

  const LearningModule({
    required this.id,
    required this.title,
    required this.topic,
    required this.estimatedMinutes,
    required this.format,
    required this.difficulty,
    this.progress = 0.0,
    this.isCachedOffline = true,
    required this.summary,
    this.bulletPoints = const [],
  });

  bool get isCompleted => progress >= 1.0;

  LearningModule copyWith({
    String? id,
    String? title,
    String? topic,
    int? estimatedMinutes,
    ContentFormat? format,
    ModuleDifficulty? difficulty,
    double? progress,
    bool? isCachedOffline,
    String? summary,
    List<String>? bulletPoints,
  }) {
    return LearningModule(
      id: id ?? this.id,
      title: title ?? this.title,
      topic: topic ?? this.topic,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      format: format ?? this.format,
      difficulty: difficulty ?? this.difficulty,
      progress: progress ?? this.progress,
      isCachedOffline: isCachedOffline ?? this.isCachedOffline,
      summary: summary ?? this.summary,
      bulletPoints: bulletPoints ?? this.bulletPoints,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        topic,
        estimatedMinutes,
        format,
        difficulty,
        progress,
        isCachedOffline,
        summary,
        bulletPoints,
      ];
}
