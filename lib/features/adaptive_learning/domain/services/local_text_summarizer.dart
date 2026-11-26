import 'dart:math' as math;

class SummarizedContent {
  final String title;
  final String microBiteSummary;
  final List<String> keyBulletPoints;
  final List<({String question, String answer})> flashcards;
  final int estimatedMinutes;
  final int originalWordCount;
  final int summarizedWordCount;

  const SummarizedContent({
    required this.title,
    required this.microBiteSummary,
    required this.keyBulletPoints,
    required this.flashcards,
    required this.estimatedMinutes,
    required this.originalWordCount,
    required this.summarizedWordCount,
  });

  double get compressionRatio =>
      originalWordCount > 0 ? (summarizedWordCount / originalWordCount) : 1.0;
}

/// 100% On-Device Extractive NLP Summarizer Engine.
/// Generates 3-minute micro-bites and flashcards without external LLM API calls.
class LocalTextSummarizer {
  const LocalTextSummarizer();

  static const Set<String> _stopWords = {
    'the', 'a', 'an', 'and', 'or', 'but', 'is', 'are', 'was', 'were', 'to',
    'of', 'in', 'for', 'on', 'with', 'at', 'by', 'from', 'this', 'that',
    'it', 'as', 'be', 'has', 'have', 'had', 'which', 'will', 'would', 'can',
    'could', 'should', 'all', 'any', 'each', 'more', 'also', 'than', 'then',
  };

  SummarizedContent summarize(String text, {String? customTitle}) {
    final cleanText = text.trim();
    if (cleanText.isEmpty) {
      return const SummarizedContent(
        title: 'Empty Content',
        microBiteSummary: 'No text provided to summarize.',
        keyBulletPoints: [],
        flashcards: [],
        estimatedMinutes: 1,
        originalWordCount: 0,
        summarizedWordCount: 0,
      );
    }

    final words = cleanText.split(RegExp(r'\s+'));
    final totalWords = words.length;

    // Split text into candidate sentences
    final sentences = cleanText
        .split(RegExp(r'(?<=[.!?])\s+'))
        .map((s) => s.trim())
        .where((s) => s.length > 15)
        .toList();

    if (sentences.isEmpty) {
      return SummarizedContent(
        title: customTitle ?? 'Quick Insight',
        microBiteSummary: cleanText,
        keyBulletPoints: [cleanText],
        flashcards: [(question: 'Key Insight', answer: cleanText)],
        estimatedMinutes: 1,
        originalWordCount: totalWords,
        summarizedWordCount: totalWords,
      );
    }

    // 1. Calculate word frequencies (excluding stop words)
    final Map<String, int> wordFreq = {};
    for (final rawWord in words) {
      final w = rawWord.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
      if (w.length > 2 && !_stopWords.contains(w)) {
        wordFreq[w] = (wordFreq[w] ?? 0) + 1;
      }
    }

    // 2. Score sentences based on term frequencies and position
    final List<({String sentence, double score, int index})> scoredSentences = [];
    for (int i = 0; i < sentences.length; i++) {
      final s = sentences[i];
      final sentenceWords = s.toLowerCase().split(RegExp(r'\s+'));
      double score = 0;
      for (final rawW in sentenceWords) {
        final w = rawW.replaceAll(RegExp(r'[^a-z0-9]'), '');
        score += (wordFreq[w] ?? 0);
      }
      // Normalize by sentence length to prevent bias towards long sentences
      if (sentenceWords.isNotEmpty) {
        score = score / math.sqrt(sentenceWords.length);
      }
      // Positional boost: earlier sentences in a paragraph often convey main theme
      if (i == 0) score *= 1.35;
      if (i == 1) score *= 1.15;

      scoredSentences.add((sentence: s, score: score, index: i));
    }

    // Sort by score descending
    final topScored = List.of(scoredSentences)..sort((a, b) => b.score.compareTo(a.score));

    // Pick top 3 sentences for summary, restored to original chronological order
    final selectedCount = math.min(3, topScored.length);
    final topThree = topScored.take(selectedCount).toList()
      ..sort((a, b) => a.index.compareTo(b.index));

    final microBite = topThree.map((e) => e.sentence).join(' ');

    // Extract bullet points (top 4-5 key takeaways)
    final bulletCount = math.min(5, topScored.length);
    final bulletSentences = topScored.take(bulletCount).toList()
      ..sort((a, b) => a.index.compareTo(b.index));
    final bulletPoints = bulletSentences.map((e) => e.sentence).toList();

    // Generate Flashcards (QA pairs)
    final List<({String question, String answer})> flashcards = [];
    for (int i = 0; i < math.min(3, topScored.length); i++) {
      final s = topScored[i].sentence;
      // Derive a question from the highest frequency keyword in this sentence
      final sWords = s.toLowerCase().split(RegExp(r'\s+'));
      String topKeyword = 'Core Concept';
      int maxKFreq = 0;
      for (final rawW in sWords) {
        final w = rawW.replaceAll(RegExp(r'[^a-z0-9]'), '');
        if ((wordFreq[w] ?? 0) > maxKFreq && !_stopWords.contains(w) && w.length > 3) {
          maxKFreq = wordFreq[w]!;
          topKeyword = rawW.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
        }
      }

      flashcards.add((
        question: 'What is the role of "${topKeyword.toUpperCase()}" in this context?',
        answer: s,
      ));
    }

    // Estimate read time: ~200 words per minute
    final summarizedWords = microBite.split(RegExp(r'\s+')).length;
    final estMinutes = math.max(1, (summarizedWords / 70).ceil());

    // Title generation
    String resolvedTitle = customTitle ?? 'Extracted Architecture Synthesis';
    if (customTitle == null && topScored.isNotEmpty) {
      final firstSent = topScored.first.sentence;
      final parts = firstSent.split(RegExp(r'[,;:]'));
      resolvedTitle = parts.first.trim();
      if (resolvedTitle.length > 45) {
        resolvedTitle = '${resolvedTitle.substring(0, 42)}...';
      }
    }

    return SummarizedContent(
      title: resolvedTitle,
      microBiteSummary: microBite,
      keyBulletPoints: bulletPoints,
      flashcards: flashcards,
      estimatedMinutes: estMinutes,
      originalWordCount: totalWords,
      summarizedWordCount: summarizedWords,
    );
  }
}
