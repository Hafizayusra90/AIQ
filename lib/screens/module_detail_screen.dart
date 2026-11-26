import 'dart:async';
import 'dart:math' as math;
import 'package:adapt_iq/core/constants/app_colors.dart';
import 'package:adapt_iq/features/adaptive_learning/domain/entities/learning_module.dart';
import 'package:adapt_iq/features/adaptive_learning/domain/services/sm2_spaced_repetition_service.dart';
import 'package:adapt_iq/features/adaptive_learning/presentation/providers/adaptive_learning_provider.dart';
import 'package:adapt_iq/features/adaptive_learning/presentation/widgets/ai_retention_quiz_dialog.dart';
import 'package:adapt_iq/features/adaptive_learning/presentation/widgets/clean_architecture_diagram_widget.dart';
import 'package:adapt_iq/features/adaptive_learning/presentation/widgets/post_module_reflection_dialog.dart';
import 'package:adapt_iq/features/adaptive_learning/presentation/widgets/smart_audio_reader_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

enum ModuleViewMode { lowEnergyMicro, highEnergyDeep }

/// Screen 5: Interactive Learning & Module Screen (`module_detail_screen.dart`)
/// • Actual padhai aur execution page.
/// • Low energy par: Bite-sized interactive flashcards aur quick code snippets.
/// • High energy par: Detailed architecture theory, diagrams, aur code editor view.
/// • Padhai khatam hone par reflection input.
class ModuleDetailScreen extends StatefulWidget {
  final LearningModule module;

  const ModuleDetailScreen({super.key, required this.module});

  static Future<void> navigate(BuildContext context, LearningModule module) {
    return Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ModuleDetailScreen(module: module),
      ),
    );
  }

  @override
  State<ModuleDetailScreen> createState() => _ModuleDetailScreenState();
}

class _ModuleDetailScreenState extends State<ModuleDetailScreen>
    with SingleTickerProviderStateMixin {
  late double _progress;
  late int _remainingSeconds;
  Timer? _timer;
  bool _isTimerRunning = false;
  ModuleViewMode _viewMode = ModuleViewMode.lowEnergyMicro;

  // Flashcard flip animation
  late AnimationController _flipController;
  late Animation<double> _flipAnimation;
  bool _isCardFlipped = false;
  int _currentCardIndex = 0;

  @override
  void initState() {
    super.initState();
    _progress = widget.module.progress;
    _remainingSeconds = widget.module.estimatedMinutes * 60;

    if (widget.module.format == ContentFormat.deepArchitecture) {
      _viewMode = ModuleViewMode.highEnergyDeep;
    }

    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _flipAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _flipController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _flipController.dispose();
    super.dispose();
  }

  void _toggleTimer() {
    if (_isTimerRunning) {
      _timer?.cancel();
      setState(() => _isTimerRunning = false);
    } else {
      setState(() => _isTimerRunning = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_remainingSeconds > 0) {
          setState(() => _remainingSeconds--);
        } else {
          timer.cancel();
          setState(() => _isTimerRunning = false);
          _onComplete();
        }
      });
    }
  }

  void _flipCard() {
    if (_isCardFlipped) {
      _flipController.reverse();
    } else {
      _flipController.forward();
    }
    setState(() => _isCardFlipped = !_isCardFlipped);
  }

  void _nextCard(int totalCards) {
    if (_isCardFlipped) {
      _flipController.reverse();
      _isCardFlipped = false;
    }
    setState(() {
      _currentCardIndex = (_currentCardIndex + 1) % totalCards;
    });
  }

  void _prevCard(int totalCards) {
    if (_isCardFlipped) {
      _flipController.reverse();
      _isCardFlipped = false;
    }
    setState(() {
      _currentCardIndex = (_currentCardIndex - 1 + totalCards) % totalCards;
    });
  }

  final Sm2SpacedRepetitionService _sm2Service = const Sm2SpacedRepetitionService();

  void _rateRecall(int rating, int totalCards) {
    final state = Sm2ItemState(
      itemId: '${widget.module.id}_card_$_currentCardIndex',
      repetition: 1,
      easeFactor: 2.5,
      intervalDays: 1,
      lastReviewedAt: DateTime.now(),
      nextReviewDate: DateTime.now().add(const Duration(days: 1)),
    );

    final nextState = _sm2Service.calculateNextReview(
      currentState: state,
      qualityRating: rating,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.psychology, color: AppColors.neonPurple, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'SM-2 Pacing: next review in ${nextState.intervalDays}d (EF: ${nextState.easeFactor.toStringAsFixed(2)})',
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );

    _nextCard(totalCards);
  }

  void _onComplete() {
    setState(() => _progress = 1.0);
    context
        .read<AdaptiveLearningProvider>()
        .updateProgress(widget.module.id, 1.0);

    PostModuleReflectionDialog.show(context, widget.module.title);
  }

  String _formatTime(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final isDeep = _viewMode == ModuleViewMode.highEnergyDeep;
    final themeAccentColor = isDeep ? AppColors.neonCyan : AppColors.calmingTeal;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.module.title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            Text(
              widget.module.topic,
              style: TextStyle(
                fontSize: 11,
                color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
              ),
            ),
          ],
        ),
        actions: [
          // Timer Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: themeAccentColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: themeAccentColor.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _isTimerRunning ? Icons.timer : Icons.timer_outlined,
                  size: 14,
                  color: themeAccentColor,
                ),
                const SizedBox(width: 4),
                Text(
                  _formatTime(_remainingSeconds),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'monospace',
                    color: themeAccentColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          IconButton(
            icon: Icon(
              _isTimerRunning ? Icons.pause_circle : Icons.play_circle_outline,
              color: themeAccentColor,
            ),
            tooltip: _isTimerRunning ? 'Pause Session' : 'Start Focus Timer',
            onPressed: _toggleTimer,
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Column(
        children: [
          // Linear Progress Indicator
          LinearProgressIndicator(
            value: _progress,
            backgroundColor: themeAccentColor.withValues(alpha: 0.1),
            valueColor: AlwaysStoppedAnimation<Color>(themeAccentColor),
            minHeight: 3,
          ),

          // Energy Mode Toggle Tabs
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Container(
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurfaceVariant : AppColors.lightSurfaceVariant,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                ),
              ),
              padding: const EdgeInsets.all(4),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => setState(() => _viewMode = ModuleViewMode.lowEnergyMicro),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: !isDeep ? AppColors.calmingTeal : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.bolt,
                              size: 16,
                              color: !isDeep ? Colors.black : Colors.grey,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Low Energy (Flashcards)',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: !isDeep ? Colors.black : (isDark ? Colors.white70 : Colors.black87),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => setState(() => _viewMode = ModuleViewMode.highEnergyDeep),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: isDeep ? AppColors.neonCyan : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.architecture,
                              size: 16,
                              color: isDeep ? Colors.black : Colors.grey,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'High Energy (Deep Architecture)',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: isDeep ? Colors.black : (isDark ? Colors.white70 : Colors.black87),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Hands-Free Smart Audio Reader Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
            child: SmartAudioReaderBar(
              title: widget.module.title,
              textToRead: '${widget.module.title}. ${widget.module.summary}. '
                  '${widget.module.bulletPoints.join(". ")}',
            ),
          ),
          const SizedBox(height: 6),

          // Main Interactive Body
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!isDeep)
                    _buildLowEnergyView(isDark)
                  else
                    _buildHighEnergyView(isDark),
                  const SizedBox(height: 36),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          border: Border(
            top: BorderSide(
              color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
            ),
          ),
        ),
        child: SafeArea(
          child: Row(
            children: [
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.neonPurple,
                  side: const BorderSide(color: AppColors.neonPurple),
                  minimumSize: const Size(0, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => AiRetentionQuizDialog.show(context, widget.module),
                icon: const Icon(Icons.quiz_outlined, size: 18),
                label: const Text('AI Quiz', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: themeAccentColor,
                    foregroundColor: Colors.black,
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _onComplete,
                  icon: const Icon(Icons.check_circle_outline, size: 20),
                  label: const Text(
                    'Mark Finished & Reflect',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Low Energy View: Interactive Flashcards & Quick Code Snippets
  // ---------------------------------------------------------------------------
  Widget _buildLowEnergyView(bool isDark) {
    final flashcards = widget.module.bulletPoints.isNotEmpty
        ? widget.module.bulletPoints.map((point) {
            final parts = point.contains(':') ? point.split(':') : [widget.module.title, point];
            return (
              question: parts[0].trim(),
              answer: parts.length > 1 ? parts.sublist(1).join(':').trim() : point,
            );
          }).toList()
        : [
            (question: widget.module.title, answer: widget.module.summary),
          ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Mode Header Badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.calmingTeal.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.calmingTeal.withValues(alpha: 0.3)),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.spa_outlined, size: 16, color: AppColors.calmingTeal),
              SizedBox(width: 8),
              Text(
                'Low Cognitive Load Mode • 3-Min Micro-Bites',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.calmingTeal,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Flip Flashcard Widget
        if (flashcards.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Flashcard ${_currentCardIndex + 1} of ${flashcards.length}',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
              const Text(
                'Tap card to flip',
                style: TextStyle(fontSize: 11, color: AppColors.calmingTeal),
              ),
            ],
          ),
          const SizedBox(height: 8),

          GestureDetector(
            onTap: _flipCard,
            child: AnimatedBuilder(
              animation: _flipAnimation,
              builder: (context, child) {
                final angle = _flipAnimation.value * math.pi;
                final isUnder = angle > (math.pi / 2);

                return Transform(
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.001)
                    ..rotateY(angle),
                  alignment: Alignment.center,
                  child: Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(minHeight: 180),
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurfaceVariant : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.calmingTeal.withValues(alpha: 0.4),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.calmingTeal.withValues(alpha: 0.08),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!isUnder) ...[
                          const Row(
                            children: [
                              Icon(Icons.help_outline, color: AppColors.calmingTeal, size: 20),
                              SizedBox(width: 8),
                              Text(
                                'QUESTION / CONCEPT',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.calmingTeal,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            flashcards[_currentCardIndex].question,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                          ),
                        ] else ...[
                          Transform(
                            transform: Matrix4.identity()..rotateY(math.pi),
                            alignment: Alignment.center,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Icon(Icons.check_circle_outline, color: AppColors.electricMint, size: 20),
                                    SizedBox(width: 8),
                                    Text(
                                      'ANSWER / KEY INSIGHT',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.electricMint,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  flashcards[_currentCardIndex].answer,
                                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, height: 1.4),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),

          // SM-2 Spaced Repetition Recall Buttons
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurfaceVariant : AppColors.lightSurfaceVariant,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'SM-2 Spaced Repetition',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      'Rate recall strength',
                      style: TextStyle(
                        fontSize: 10,
                        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.coralRed,
                          side: const BorderSide(color: AppColors.coralRed),
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          visualDensity: VisualDensity.compact,
                        ),
                        onPressed: () => _rateRecall(2, flashcards.length),
                        child: const Text('Hard (1-2)', style: TextStyle(fontSize: 11)),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.amberGlow,
                          side: const BorderSide(color: AppColors.amberGlow),
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          visualDensity: VisualDensity.compact,
                        ),
                        onPressed: () => _rateRecall(4, flashcards.length),
                        child: const Text('Good (3-4)', style: TextStyle(fontSize: 11)),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.electricMint,
                          side: const BorderSide(color: AppColors.electricMint),
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          visualDensity: VisualDensity.compact,
                        ),
                        onPressed: () => _rateRecall(5, flashcards.length),
                        child: const Text('Easy (5)', style: TextStyle(fontSize: 11)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Card Nav buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              OutlinedButton.icon(
                onPressed: () => _prevCard(flashcards.length),
                icon: const Icon(Icons.arrow_back, size: 16),
                label: const Text('Previous'),
              ),
              OutlinedButton.icon(
                onPressed: () => _nextCard(flashcards.length),
                icon: const Icon(Icons.arrow_forward, size: 16),
                label: const Text('Next Card'),
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],

        // Quick Code Snippet
        _buildCodeSnippetSection(
          title: 'Quick Implementation Snippet',
          code: '''// Example: Clean Architecture UseCase Contract
abstract class UseCase<T, Params> {
  Future<Result<T>> call(Params params);
}''',
          isDark: isDark,
          accentColor: AppColors.neonPurple,
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // High Energy View: Detailed Architecture Theory, Diagrams & Code Playground
  // ---------------------------------------------------------------------------
  Widget _buildHighEnergyView(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Mode Header Badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.neonCyan.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.neonCyan.withValues(alpha: 0.3)),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.flash_on, size: 16, color: AppColors.neonCyan),
              SizedBox(width: 8),
              Text(
                'High Alertness Mode • 45-Min Deep Architecture Theory',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.neonCyan,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Theoretical Deep-Dive Text
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurfaceVariant : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.module.title,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 10),
              Text(
                widget.module.summary,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Interactive Clean Architecture Diagram Widget
        const CleanArchitectureDiagramWidget(),
        const SizedBox(height: 20),

        // Full Code Editor & Implementation View
        _buildCodeSnippetSection(
          title: 'Production Architecture Code View',
          code: '''class DetermineStudyModeUseCase implements UseCase<StudyMode, ContextParams> {
  final IContextRepository _repository;

  DetermineStudyModeUseCase(this._repository);

  @override
  Future<Result<StudyMode>> call(ContextParams params) async {
    // Under 24h deadline triggers High-Yield Formula Sprint
    if (params.nearestDeadline?.isDueWithin24Hours ?? false) {
      return const Success(StudyMode.urgentSprint);
    }
    return const Success(StudyMode.deepFocus);
  }
}''',
          isDark: isDark,
          accentColor: AppColors.neonCyan,
        ),
      ],
    );
  }

  Widget _buildCodeSnippetSection({
    required String title,
    required String code,
    required bool isDark,
    required Color accentColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0D1117), // Deep GitHub code dark
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accentColor.withValues(alpha: 0.3)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(color: Color(0xFFFF5F56), shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(color: Color(0xFFFFBD2E), shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(color: Color(0xFF27C93F), shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: accentColor,
                    ),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.copy, size: 16, color: Colors.white70),
                tooltip: 'Copy Code',
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: code));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Code snippet copied to clipboard!'),
                      behavior: SnackBarBehavior.floating,
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
            ],
          ),
          const Divider(color: Colors.white12, height: 12),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Text(
              code,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                height: 1.45,
                color: Color(0xFFE6EDF3),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
