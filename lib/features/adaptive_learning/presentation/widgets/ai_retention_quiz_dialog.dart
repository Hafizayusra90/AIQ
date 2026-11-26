import 'package:adapt_iq/core/constants/app_colors.dart';
import 'package:adapt_iq/features/adaptive_learning/domain/entities/learning_module.dart';
import 'package:flutter/material.dart';

class QuizQuestion {
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const QuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });
}

class AiRetentionQuizDialog extends StatefulWidget {
  final LearningModule module;

  const AiRetentionQuizDialog({super.key, required this.module});

  static Future<void> show(BuildContext context, LearningModule module) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AiRetentionQuizDialog(module: module),
    );
  }

  @override
  State<AiRetentionQuizDialog> createState() => _AiRetentionQuizDialogState();
}

class _AiRetentionQuizDialogState extends State<AiRetentionQuizDialog> {
  late final List<QuizQuestion> _questions;
  int _currentIndex = 0;
  int? _selectedAnswerIndex;
  bool _hasSubmittedCurrent = false;
  int _correctCount = 0;
  bool _isQuizCompleted = false;

  @override
  void initState() {
    super.initState();
    _generateQuestions();
  }

  void _generateQuestions() {
    final title = widget.module.title;
    final topic = widget.module.topic;
    final bullets = widget.module.bulletPoints;

    _questions = [
      QuizQuestion(
        question: 'What is the primary architectural principle emphasized in "$title"?',
        options: [
          'High coupling with external third-party telemetry servers',
          'Strict separation of concerns with domain rules at the center',
          'Storing unencrypted user passwords in global cloud databases',
          'Relying entirely on continuous internet connectivity for basic functions',
        ],
        correctIndex: 1,
        explanation: 'Clean systems prioritize isolated domain business rules independent of external frameworks or disk drivers.',
      ),
      QuizQuestion(
        question: 'Under "$topic", what is the primary benefit of on-device persistence?',
        options: [
          'Zero-telemetry privacy, air-gapped security, and offline access',
          'Higher latency when reading from cloud datacenters',
          'Automatic sharing of personal data with third-party advertisers',
          'Increased battery drain from non-stop background upload workers',
        ],
        correctIndex: 0,
        explanation: 'Local-first architecture ensures 100% data ownership without external network leaks or latency bottlenecks.',
      ),
      QuizQuestion(
        question: bullets.isNotEmpty
            ? 'Key Takeaway: Which statement accurately reflects the curriculum?'
            : 'How does AdaptIQ calibrate study modules based on your state?',
        options: bullets.isNotEmpty
            ? [
                bullets.first,
                'All study intervals are fixed and completely ignore user energy levels',
                'Data is synchronized to unencrypted remote public servers',
                'Only 2-hour long modules are supported with zero micro-bites',
              ]
            : [
                'By analyzing self-reported mood, circadian time, and energy level score',
                'By scanning your biometric facial expressions with background camera',
                'By recording room audio using hardware microphone',
                'By tracking your GPS coordinates at all times',
              ],
        correctIndex: 0,
        explanation: bullets.isNotEmpty
            ? 'This is directly highlighted in the module synthesis.'
            : 'AdaptIQ adapts study length using self-reported cognitive energy without camera/biometric invasion.',
      ),
    ];
  }

  void _selectOption(int index) {
    if (_hasSubmittedCurrent) return;
    setState(() {
      _selectedAnswerIndex = index;
    });
  }

  void _submitAnswer() {
    if (_selectedAnswerIndex == null) return;

    final q = _questions[_currentIndex];
    final isCorrect = _selectedAnswerIndex == q.correctIndex;

    setState(() {
      _hasSubmittedCurrent = true;
      if (isCorrect) _correctCount++;
    });
  }

  void _nextQuestion() {
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedAnswerIndex = null;
        _hasSubmittedCurrent = false;
      });
    } else {
      setState(() {
        _isQuizCompleted = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      contentPadding: const EdgeInsets.all(22),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: _isQuizCompleted
            ? _buildCompletionSummary(isDark)
            : _buildQuestionCard(isDark),
      ),
    );
  }

  Widget _buildQuestionCard(bool isDark) {
    final q = _questions[_currentIndex];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.neonPurple.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'AI Retention Quiz: ${_currentIndex + 1}/${_questions.length}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppColors.neonPurple,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Question Title
        Text(
          q.question,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, height: 1.35),
        ),
        const SizedBox(height: 16),

        // Options List
        ...List.generate(q.options.length, (optIdx) {
          final optText = q.options[optIdx];
          final isSelected = _selectedAnswerIndex == optIdx;
          final isCorrect = optIdx == q.correctIndex;

          Color borderColor = isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder;
          Color bgColor = isDark ? AppColors.darkSurfaceVariant : AppColors.lightSurfaceVariant;

          if (_hasSubmittedCurrent) {
            if (isCorrect) {
              borderColor = AppColors.electricMint;
              bgColor = AppColors.electricMint.withValues(alpha: 0.15);
            } else if (isSelected && !isCorrect) {
              borderColor = AppColors.coralRed;
              bgColor = AppColors.coralRed.withValues(alpha: 0.15);
            }
          } else if (isSelected) {
            borderColor = AppColors.neonCyan;
            bgColor = AppColors.neonCyan.withValues(alpha: 0.12);
          }

          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => _selectOption(optIdx),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: borderColor, width: isSelected ? 1.5 : 1),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      String.fromCharCode(65 + optIdx), // A, B, C, D
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        color: _hasSubmittedCurrent && isCorrect
                            ? AppColors.electricMint
                            : (_hasSubmittedCurrent && isSelected
                                ? AppColors.coralRed
                                : (isSelected ? AppColors.neonCyan : null)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        optText,
                        style: const TextStyle(fontSize: 13, height: 1.3),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),

        // Explanation text after submit
        if (_hasSubmittedCurrent) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.electricMint.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.electricMint.withValues(alpha: 0.25)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline, size: 16, color: AppColors.electricMint),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    q.explanation,
                    style: const TextStyle(fontSize: 12, height: 1.35),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 18),

        // Action Button (Verify Answer or Next Question)
        if (!_hasSubmittedCurrent)
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.neonCyan,
              foregroundColor: Colors.black,
            ),
            onPressed: _selectedAnswerIndex == null ? null : _submitAnswer,
            child: const Text('Check Answer', style: TextStyle(fontWeight: FontWeight.w800)),
          )
        else
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.electricMint,
              foregroundColor: Colors.black,
            ),
            onPressed: _nextQuestion,
            child: Text(
              _currentIndex < _questions.length - 1 ? 'Next Question →' : 'View Final Score',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
      ],
    );
  }

  Widget _buildCompletionSummary(bool isDark) {
    final percentage = ((_correctCount / _questions.length) * 100).round();
    final passed = percentage >= 66;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: passed
                ? AppColors.electricMint.withValues(alpha: 0.15)
                : AppColors.amberGlow.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(
            passed ? Icons.emoji_events : Icons.refresh,
            size: 48,
            color: passed ? AppColors.electricMint : AppColors.amberGlow,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          passed ? 'Knowledge Retained!' : 'Review Recommended',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 6),
        Text(
          'You answered $_correctCount of ${_questions.length} questions correctly ($percentage% score)',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
          ),
        ),
        const SizedBox(height: 20),

        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: passed ? AppColors.electricMint : AppColors.primary,
            foregroundColor: passed ? Colors.black : Colors.white,
            minimumSize: const Size.fromHeight(48),
          ),
          onPressed: () => Navigator.pop(context),
          child: const Text('Complete & Save Mastery', style: TextStyle(fontWeight: FontWeight.w800)),
        ),
      ],
    );
  }
}
