import 'package:adapt_iq/features/adaptive_learning/domain/services/local_text_summarizer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const summarizer = LocalTextSummarizer();

  group('LocalTextSummarizer Tests', () {
    test('handles empty input gracefully', () {
      final result = summarizer.summarize('');
      expect(result.originalWordCount, 0);
      expect(result.summarizedWordCount, 0);
      expect(result.keyBulletPoints, isEmpty);
      expect(result.flashcards, isEmpty);
    });

    test('summarizes technical article into micro-bite, bullets, and flashcards', () {
      const sampleText =
          'Clean Architecture separates software concerns into concentric layers. '
          'The innermost layer is the Domain layer containing pure business logic and entities. '
          'Use cases coordinate the flow of data between entities and repositories. '
          'The presentation layer and data layer depend inwards on domain interfaces. '
          'Dependency inversion ensures that business logic remains completely independent of databases.';

      final result = summarizer.summarize(sampleText, customTitle: 'Clean Architecture Test');

      expect(result.title, 'Clean Architecture Test');
      expect(result.originalWordCount, greaterThan(30));
      expect(result.summarizedWordCount, greaterThan(0));
      expect(result.microBiteSummary, isNotEmpty);
      expect(result.keyBulletPoints, isNotEmpty);
      expect(result.flashcards, isNotEmpty);
      expect(result.compressionRatio, lessThanOrEqualTo(1.0));
      expect(result.estimatedMinutes, greaterThanOrEqualTo(1));
    });
  });
}
