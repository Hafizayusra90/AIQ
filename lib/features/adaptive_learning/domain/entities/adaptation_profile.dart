import 'package:adapt_iq/features/adaptive_learning/domain/entities/learning_module.dart';
import 'package:equatable/equatable.dart';

/// Computed profile synthesizing context + EQ state to drive curriculum delivery.
class AdaptationProfile extends Equatable {
  final ContentFormat preferredFormat;
  final int maxDurationMinutes;
  final ModuleDifficulty preferredDifficulty;
  final bool filterOfflineOnly;
  final String adaptationHeadline;
  final String cognitiveReasoning;

  const AdaptationProfile({
    required this.preferredFormat,
    required this.maxDurationMinutes,
    required this.preferredDifficulty,
    required this.filterOfflineOnly,
    required this.adaptationHeadline,
    required this.cognitiveReasoning,
  });

  @override
  List<Object?> get props => [
        preferredFormat,
        maxDurationMinutes,
        preferredDifficulty,
        filterOfflineOnly,
        adaptationHeadline,
        cognitiveReasoning,
      ];
}
