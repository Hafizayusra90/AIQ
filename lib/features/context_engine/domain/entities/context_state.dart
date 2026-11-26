import 'package:adapt_iq/features/context_engine/domain/entities/study_mode.dart';
import 'package:adapt_iq/features/context_engine/domain/entities/task_deadline.dart';
import 'package:equatable/equatable.dart';

enum TimeOfDayPeriod {
  morningFocus(title: 'Morning Focus Window', subtitle: 'Peak analytical alertness (06:00 - 12:00)'),
  middayMomentum(title: 'Midday Momentum', subtitle: 'Interactive practice & active problem solving (12:00 - 18:00)'),
  eveningReview(title: 'Evening Synthesis', subtitle: 'Spaced repetition & memory consolidation (18:00 - 22:00)'),
  nightRestorative(title: 'Night Micro-Review', subtitle: 'Gentle low-strain recap & audio summaries (22:00 - 06:00)');

  final String title;
  final String subtitle;
  const TimeOfDayPeriod({required this.title, required this.subtitle});
}

/// Comprehensive contextual snapshot generated entirely on-device.
class ContextState extends Equatable {
  final TimeOfDayPeriod timePeriod;
  final bool isOnline;
  final String networkTypeDescription;
  final TaskDeadline? nearestDeadline;
  final StudyMode recommendedStudyMode;
  final String recommendationRationale;
  final DateTime timestamp;

  const ContextState({
    required this.timePeriod,
    required this.isOnline,
    required this.networkTypeDescription,
    this.nearestDeadline,
    required this.recommendedStudyMode,
    required this.recommendationRationale,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [
        timePeriod,
        isOnline,
        networkTypeDescription,
        nearestDeadline,
        recommendedStudyMode,
        recommendationRationale,
        timestamp,
      ];
}
