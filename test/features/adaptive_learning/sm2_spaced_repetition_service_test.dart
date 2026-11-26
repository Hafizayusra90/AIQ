import 'package:adapt_iq/features/adaptive_learning/domain/services/sm2_spaced_repetition_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Sm2SpacedRepetitionService service;

  setUp(() {
    service = const Sm2SpacedRepetitionService();
  });

  group('SM-2 Spaced Repetition Algorithm Tests', () {
    test('Initial item starts with repetition 0, interval 1, ease factor 2.5', () {
      final now = DateTime.now();
      final item = Sm2ItemState(
        itemId: 'item_1',
        lastReviewedAt: now,
        nextReviewDate: now,
      );

      expect(item.repetition, 0);
      expect(item.intervalDays, 1);
      expect(item.easeFactor, 2.5);
      expect(item.isDueToday, isTrue);
    });

    test('Successful first recall (q=4) advances repetition to 1 and interval to 1 day', () {
      final now = DateTime.now();
      final item = Sm2ItemState(
        itemId: 'item_1',
        lastReviewedAt: now,
        nextReviewDate: now,
      );

      final next = service.calculateNextReview(
        currentState: item,
        qualityRating: 4,
        reviewTimestamp: now,
      );

      expect(next.repetition, 1);
      expect(next.intervalDays, 1);
      expect(next.easeFactor, closeTo(2.5, 0.05));
    });

    test('Successful second recall (q=5) advances repetition to 2 and interval to 6 days', () {
      final now = DateTime.now();
      final item = Sm2ItemState(
        itemId: 'item_1',
        repetition: 1,
        intervalDays: 1,
        easeFactor: 2.5,
        lastReviewedAt: now,
        nextReviewDate: now,
      );

      final next = service.calculateNextReview(
        currentState: item,
        qualityRating: 5,
        reviewTimestamp: now,
      );

      expect(next.repetition, 2);
      expect(next.intervalDays, 6);
      expect(next.easeFactor, greaterThan(2.5));
    });

    test('Failed recall (q=2) resets repetition to 0 and interval to 1 day', () {
      final now = DateTime.now();
      final item = Sm2ItemState(
        itemId: 'item_1',
        repetition: 3,
        intervalDays: 15,
        easeFactor: 2.6,
        lastReviewedAt: now,
        nextReviewDate: now,
      );

      final next = service.calculateNextReview(
        currentState: item,
        qualityRating: 2,
        reviewTimestamp: now,
      );

      expect(next.repetition, 0);
      expect(next.intervalDays, 1);
      expect(next.easeFactor, lessThan(2.6));
    });

    test('Ease factor never drops below minimum threshold of 1.3', () {
      final now = DateTime.now();
      var item = Sm2ItemState(
        itemId: 'item_1',
        easeFactor: 1.35,
        lastReviewedAt: now,
        nextReviewDate: now,
      );

      // Repeat failures
      for (int i = 0; i < 5; i++) {
        item = service.calculateNextReview(
          currentState: item,
          qualityRating: 0,
          reviewTimestamp: now,
        );
      }

      expect(item.easeFactor, 1.3);
    });
  });
}
