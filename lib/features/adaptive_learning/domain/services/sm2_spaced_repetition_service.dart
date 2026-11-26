import 'dart:math' as math;

/// Represents the SuperMemo SM-2 spaced repetition state for an individual item.
class Sm2ItemState {
  final String itemId;
  final int repetition; // Number of consecutive successful recalls (n)
  final double easeFactor; // Ease factor (EF), starts at 2.5, minimum 1.3
  final int intervalDays; // Interval in days before next review (I)
  final DateTime lastReviewedAt;
  final DateTime nextReviewDate;

  const Sm2ItemState({
    required this.itemId,
    this.repetition = 0,
    this.easeFactor = 2.5,
    this.intervalDays = 1,
    required this.lastReviewedAt,
    required this.nextReviewDate,
  });

  bool get isDueToday {
    final now = DateTime.now();
    return nextReviewDate.isBefore(now) ||
        (nextReviewDate.year == now.year &&
            nextReviewDate.month == now.month &&
            nextReviewDate.day == now.day);
  }

  Map<String, dynamic> toMap() {
    return {
      'itemId': itemId,
      'repetition': repetition,
      'easeFactor': easeFactor,
      'intervalDays': intervalDays,
      'lastReviewedAt': lastReviewedAt.toIso8601String(),
      'nextReviewDate': nextReviewDate.toIso8601String(),
    };
  }

  factory Sm2ItemState.fromMap(Map<String, dynamic> map) {
    return Sm2ItemState(
      itemId: map['itemId'] as String,
      repetition: map['repetition'] as int? ?? 0,
      easeFactor: (map['easeFactor'] as num?)?.toDouble() ?? 2.5,
      intervalDays: map['intervalDays'] as int? ?? 1,
      lastReviewedAt: DateTime.tryParse(map['lastReviewedAt'] as String? ?? '') ?? DateTime.now(),
      nextReviewDate: DateTime.tryParse(map['nextReviewDate'] as String? ?? '') ?? DateTime.now(),
    );
  }
}

/// SuperMemo SM-2 Spaced Repetition Algorithm Implementation.
/// Standard cognitive science algorithm for optimal memory retention.
class Sm2SpacedRepetitionService {
  const Sm2SpacedRepetitionService();

  /// Calculates the next SM-2 interval and ease factor based on user recall rating.
  /// [qualityRating]: 0 to 5 (5=perfect recall, 4=good, 3=pass with effort, 2=hard, 1=bad, 0=complete blackout)
  Sm2ItemState calculateNextReview({
    required Sm2ItemState currentState,
    required int qualityRating,
    DateTime? reviewTimestamp,
  }) {
    final now = reviewTimestamp ?? DateTime.now();
    final q = qualityRating.clamp(0, 5);

    double newEaseFactor = currentState.easeFactor +
        (0.1 - (5 - q) * (0.08 + (5 - q) * 0.02));
    if (newEaseFactor < 1.3) {
      newEaseFactor = 1.3;
    }

    int newRepetition;
    int newIntervalDays;

    if (q < 3) {
      // Failed recall: reset repetitions and schedule for tomorrow
      newRepetition = 0;
      newIntervalDays = 1;
    } else {
      // Successful recall
      if (currentState.repetition == 0) {
        newIntervalDays = 1;
      } else if (currentState.repetition == 1) {
        newIntervalDays = 6;
      } else {
        newIntervalDays = (currentState.intervalDays * newEaseFactor).round();
      }
      newRepetition = currentState.repetition + 1;
    }

    final nextDate = now.add(Duration(days: math.max(1, newIntervalDays)));

    return Sm2ItemState(
      itemId: currentState.itemId,
      repetition: newRepetition,
      easeFactor: double.parse(newEaseFactor.toStringAsFixed(3)),
      intervalDays: newIntervalDays,
      lastReviewedAt: now,
      nextReviewDate: nextDate,
    );
  }
}
