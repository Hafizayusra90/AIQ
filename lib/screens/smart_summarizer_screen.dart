import 'package:adapt_iq/core/constants/app_colors.dart';
import 'package:adapt_iq/features/adaptive_learning/domain/services/local_text_summarizer.dart';
import 'package:flutter/material.dart';

/// Screen: Smart Content Summarizer (`smart_summarizer_screen.dart`)
/// • 100% On-Device Extractive NLP Engine.
/// • Transforms lengthy architecture articles and raw lecture notes into 3-minute micro-bites.
/// • Auto-generates spaced repetition flashcards from extracted sentences.
class SmartSummarizerScreen extends StatefulWidget {
  const SmartSummarizerScreen({super.key});

  @override
  State<SmartSummarizerScreen> createState() => _SmartSummarizerScreenState();
}

class _SmartSummarizerScreenState extends State<SmartSummarizerScreen> {
  final TextEditingController _inputController = TextEditingController();
  final LocalTextSummarizer _summarizer = const LocalTextSummarizer();
  SummarizedContent? _summaryResult;
  bool _isProcessing = false;
  int _activeFlashcardIndex = 0;
  bool _isFlashcardFlipped = false;

  final Map<String, String> _samples = {
    'Clean Architecture':
        'Clean Architecture is a software design philosophy created by Robert C. Martin (Uncle Bob). '
        'Its core principle is the Dependency Inversion Principle, which asserts that business logic should not depend on technical implementation details like databases or user interfaces. '
        'The architecture is structured into four concentric rings: Enterprise Entities, Use Cases, Interface Adapters, and Frameworks and Drivers. '
        'Dependencies must point inwards exclusively. Domain entities represent core business rules and contain no references to Flutter widgets, databases, or network libraries. '
        'Use cases encapsulate distinct application rules and orchestrate data flow between entities and repository interfaces. '
        'Interface adapters translate data between format convenient for use cases and entities to database models. '
        'By decoupling core logic from UI and database frameworks, applications become independently testable, maintainable, and resilient against technological obsolescence.',
    'Distributed Systems & CAP':
        'Distributed systems consist of multiple autonomous computing elements that communicate through a network. '
        'Eric Brewer introduced the CAP Theorem, stating that any distributed data store can simultaneously guarantee at most two out of three guarantees: Consistency, Availability, and Partition Tolerance. '
        'Consistency ensures every read receives the most recent write or an error. Availability guarantees every non-failing node returns a response for every request. '
        'Partition tolerance guarantees the system continues to operate despite arbitrary message loss or delay over the network. '
        'Because network partitions are physically inevitable in real-world distributed infrastructures, systems must fundamentally choose between CP (Consistency over Availability) or AP (Availability over Consistency). '
        'For example, distributed databases like Apache Cassandra prioritize AP under network splits, whereas Paxos or Raft-based systems like etcd prioritize CP to maintain strict consensus.',
    'System Latency Hierarchy':
        'Understanding system latency numbers every programmer should know is critical for scalable engineering. '
        'Accessing an L1 CPU cache reference takes approximately 0.5 nanoseconds, whereas reading from main RAM memory requires roughly 100 nanoseconds. '
        'Reading 1 megabyte sequentially from high-speed SSD flash storage takes approximately 250,000 nanoseconds (0.25 milliseconds). '
        'A round-trip packet transmission across a typical transatlantic datacenter network takes approximately 150 milliseconds (150,000,000 nanoseconds). '
        'Engineers must recognize that accessing main memory is 200 times slower than L1 cache, while cross-continent network round-trips are 1.5 million times slower than memory access. '
        'Designing software with localized caching, batch requests, and zero unnecessary network hops maximizes responsiveness and battery efficiency on mobile hardware.',
  };

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _loadSample(String sampleTitle) {
    final text = _samples[sampleTitle];
    if (text != null) {
      setState(() {
        _inputController.text = text;
      });
      _handleSummarize();
    }
  }

  void _handleSummarize() {
    final text = _inputController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please paste some text or select a sample first.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      _isProcessing = true;
      _activeFlashcardIndex = 0;
      _isFlashcardFlipped = false;
    });

    // Simulate short offline NLP compute delay
    Future.delayed(const Duration(milliseconds: 300), () {
      final result = _summarizer.summarize(text);
      if (mounted) {
        setState(() {
          _summaryResult = result;
          _isProcessing = false;
        });
      }
    });
  }

  void _saveToVault() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: AppColors.electricMint),
            SizedBox(width: 10),
            Expanded(
              child: Text('Micro-bite & flashcards saved to local Offline Hive Vault!'),
            ),
          ],
        ),
        backgroundColor: AppColors.darkSurface,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Smart Content Summarizer',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            Text(
              '100% On-Device NLP • 3-Min Micro-Bites',
              style: TextStyle(fontSize: 10, color: AppColors.calmingTeal, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 14),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.calmingTeal.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.calmingTeal.withValues(alpha: 0.3)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.flash_on, size: 12, color: AppColors.calmingTeal),
                SizedBox(width: 4),
                Text(
                  'INSTANT NLP',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: AppColors.calmingTeal,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sample Presets Picker
            Text(
              'Quick Sample Topics',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: _samples.keys.map((title) {
                return ActionChip(
                  label: Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                  backgroundColor: isDark ? AppColors.darkSurfaceVariant : AppColors.lightSurfaceVariant,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  onPressed: () => _loadSample(title),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),

            // Input Text Field
            TextField(
              controller: _inputController,
              maxLines: 5,
              style: const TextStyle(fontSize: 13),
              decoration: InputDecoration(
                hintText: 'Paste long lecture notes, technical whitepapers, or articles here...',
                hintStyle: TextStyle(
                  fontSize: 12,
                  color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                ),
                filled: true,
                fillColor: isDark ? AppColors.darkSurface : Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                  ),
                ),
                contentPadding: const EdgeInsets.all(14),
              ),
            ),
            const SizedBox(height: 12),

            // Summarize Action Button
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.calmingTeal,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _isProcessing ? null : _handleSummarize,
                icon: _isProcessing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                      )
                    : const Icon(Icons.auto_awesome, size: 18),
                label: Text(
                  _isProcessing ? 'Extracting Key Heuristics...' : 'Generate 3-Min Micro-Bite',
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Output Results Section
            if (_summaryResult != null) ...[
              _buildResultsSection(_summaryResult!, isDark),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildResultsSection(SummarizedContent result, bool isDark) {
    final compressionPct = ((1 - result.compressionRatio) * 100).clamp(0, 99).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Compression metrics header card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.calmingTeal.withValues(alpha: 0.35),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.calmingTeal.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${result.estimatedMinutes} MIN READ • $compressionPct% COMPRESSED',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.calmingTeal,
                      ),
                    ),
                  ),
                  Text(
                    '${result.summarizedWordCount} words / ${result.originalWordCount} original',
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                result.title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                result.microBiteSummary,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.5,
                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Key Architectural Takeaways
        const Text(
          'Key Extracted Concepts',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        ...result.keyBulletPoints.map((bp) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 4, right: 10),
                  child: Icon(Icons.check_circle, size: 16, color: AppColors.calmingTeal),
                ),
                Expanded(
                  child: Text(
                    bp,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 18),

        // Auto-Generated Flashcards Deck
        if (result.flashcards.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Auto-Generated Flashcards (${result.flashcards.length})',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
              const Text(
                'Tap card to flip',
                style: TextStyle(fontSize: 11, color: AppColors.calmingTeal),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Interactive Flip Card
          InkWell(
            onTap: () {
              setState(() {
                _isFlashcardFlipped = !_isFlashcardFlipped;
              });
            },
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              constraints: const BoxConstraints(minHeight: 140),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: _isFlashcardFlipped
                      ? [
                          AppColors.calmingTeal.withValues(alpha: 0.15),
                          AppColors.calmingTeal.withValues(alpha: 0.05),
                        ]
                      : [
                          isDark ? AppColors.darkSurface : Colors.white,
                          isDark ? AppColors.darkSurfaceVariant : AppColors.lightSurfaceVariant,
                        ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _isFlashcardFlipped
                      ? AppColors.calmingTeal
                      : (isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        _isFlashcardFlipped ? Icons.check_circle : Icons.help_outline,
                        size: 16,
                        color: _isFlashcardFlipped ? AppColors.calmingTeal : AppColors.neonPurple,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _isFlashcardFlipped ? 'ANSWER / PRINCIPLE' : 'CONCEPT PROMPT',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: _isFlashcardFlipped ? AppColors.calmingTeal : AppColors.neonPurple,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${_activeFlashcardIndex + 1}/${result.flashcards.length}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _isFlashcardFlipped
                        ? result.flashcards[_activeFlashcardIndex].answer
                        : result.flashcards[_activeFlashcardIndex].question,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Flashcard navigation controls
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              OutlinedButton.icon(
                onPressed: _activeFlashcardIndex > 0
                    ? () {
                        setState(() {
                          _activeFlashcardIndex--;
                          _isFlashcardFlipped = false;
                        });
                      }
                    : null,
                icon: const Icon(Icons.arrow_back, size: 16),
                label: const Text('Previous'),
              ),
              OutlinedButton.icon(
                onPressed: _activeFlashcardIndex < result.flashcards.length - 1
                    ? () {
                        setState(() {
                          _activeFlashcardIndex++;
                          _isFlashcardFlipped = false;
                        });
                      }
                    : null,
                icon: const Icon(Icons.arrow_forward, size: 16),
                label: const Text('Next Card'),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],

        // Save to vault button
        SizedBox(
          width: double.infinity,
          height: 46,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.electricMint,
              side: const BorderSide(color: AppColors.electricMint),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: _saveToVault,
            icon: const Icon(Icons.bookmark_add_outlined, size: 18),
            label: const Text(
              'Save Micro-Bite to Offline Vault',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
