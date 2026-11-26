import 'dart:async';
import 'dart:math' as math;
import 'package:adapt_iq/core/constants/app_colors.dart';
import 'package:adapt_iq/features/adaptive_learning/domain/entities/learning_module.dart';
import 'package:adapt_iq/features/adaptive_learning/presentation/providers/adaptive_learning_provider.dart';
import 'package:adapt_iq/features/adaptive_learning/presentation/widgets/clean_architecture_diagram_widget.dart';
import 'package:adapt_iq/features/adaptive_learning/presentation/widgets/post_module_reflection_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

enum ModuleStudyViewMode { microByte, deepDive }

/// Full-page dedicated reading, interactive code, and flashcard interface for adapted modules.
class LearningModuleDetailScreen extends StatefulWidget {
  final LearningModule module;

  const LearningModuleDetailScreen({super.key, required this.module});

  static Future<void> navigate(BuildContext context, LearningModule module) {
    return Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => LearningModuleDetailScreen(module: module),
      ),
    );
  }

  @override
  State<LearningModuleDetailScreen> createState() => _LearningModuleDetailScreenState();
}

class _LearningModuleDetailScreenState extends State<LearningModuleDetailScreen>
    with SingleTickerProviderStateMixin {
  late double _progress;
  late int _remainingSeconds;
  Timer? _timer;
  bool _isTimerRunning = false;
  ModuleStudyViewMode _currentViewMode = ModuleStudyViewMode.microByte;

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

    // Default to deepDive if format is deepArchitecture
    if (widget.module.format == ContentFormat.deepArchitecture) {
      _currentViewMode = ModuleStudyViewMode.deepDive;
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

  void _onComplete() {
    context.read<AdaptiveLearningProvider>().updateProgress(widget.module.id, 1.0);
    setState(() => _progress = 1.0);

    // Trigger post-module reflection check
    PostModuleReflectionDialog.show(context, widget.module.title);
  }

  String _formatTimerTime(int totalSeconds) {
    final mins = totalSeconds ~/ 60;
    final secs = totalSeconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  String _getModuleCodeSnippet() {
    return '''// Pure Domain Entity (Uncle Bob Clean Architecture)
import 'package:equatable/equatable.dart';

class StudySession extends Equatable {
  final String id;
  final String topic;
  final Duration duration;
  final bool isOfflineEncrypted;

  const StudySession({
    required this.id,
    required this.topic,
    required this.duration,
    this.isOfflineEncrypted = true,
  });

  @override
  List<Object?> get props => [id, topic, duration, isOfflineEncrypted];
}''';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.module.topic),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.privacyShield.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.privacyShield.withValues(alpha: 0.3)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.offline_pin, size: 14, color: AppColors.privacyShield),
                SizedBox(width: 4),
                Text(
                  '100% Offline Vault',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.privacyShield,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Format & Difficulty Row
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    widget.module.format.label.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryLight,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.tertiary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    widget.module.difficulty.label,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: AppColors.tertiary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Module Title
            Text(
              widget.module.title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 16),

            // Study Session Countdown Timer Bar
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurfaceVariant : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _isTimerRunning ? Icons.timer : Icons.timer_outlined,
                      color: AppColors.primaryLight,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Target Session Window',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                      Text(
                        _formatTimerTime(_remainingSeconds),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isTimerRunning ? AppColors.deadlineUrgent : AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      minimumSize: const Size(0, 38),
                    ),
                    onPressed: _toggleTimer,
                    icon: Icon(_isTimerRunning ? Icons.pause : Icons.play_arrow, size: 18),
                    label: Text(_isTimerRunning ? 'Pause' : 'Start Timer'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // View Mode Selector Segment (Micro-Byte vs Architecture Deep Dive)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurfaceVariant : AppColors.lightSurfaceVariant,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _buildModeTab(
                      label: 'Micro-Byte View',
                      icon: Icons.bolt,
                      mode: ModuleStudyViewMode.microByte,
                      isDark: isDark,
                    ),
                  ),
                  Expanded(
                    child: _buildModeTab(
                      label: 'Architecture Deep Dive',
                      icon: Icons.architecture,
                      mode: ModuleStudyViewMode.deepDive,
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // DYNAMIC CONTENT BASED ON VIEW MODE
            if (_currentViewMode == ModuleStudyViewMode.microByte) ...[
              // MICRO-BYTE VIEW: Flashcards, code snippet, theory cards
              _buildMicroByteSection(isDark),
            ] else ...[
              // ARCHITECTURE DEEP DIVE VIEW: Diagram, full text, trade-offs
              _buildDeepDiveSection(isDark),
            ],

            const SizedBox(height: 24),

            // Local Progress & Completion Bar
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurfaceVariant : Colors.white,
                borderRadius: BorderRadius.circular(16),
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
                        'Module Mastery Level',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '${(_progress * 100).toInt()}%',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: _progress >= 1.0 ? AppColors.privacyShield : AppColors.primaryLight,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Slider(
                    value: _progress,
                    min: 0.0,
                    max: 1.0,
                    divisions: 10,
                    onChanged: (val) {
                      setState(() => _progress = val);
                      context.read<AdaptiveLearningProvider>().updateProgress(widget.module.id, val);
                    },
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _progress >= 1.0 ? AppColors.privacyShield : AppColors.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: _onComplete,
                    icon: const Icon(Icons.check_circle_outline, size: 20),
                    label: Text(
                      _progress >= 1.0
                          ? 'Module Completed (Recalibrate Mood)'
                          : 'Mark as Complete (100%)',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildModeTab({
    required String label,
    required IconData icon,
    required ModuleStudyViewMode mode,
    required bool isDark,
  }) {
    final isSelected = _currentViewMode == mode;
    return GestureDetector(
      onTap: () => setState(() => _currentViewMode = mode),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? AppColors.darkSurface : Colors.white)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
                    blurRadius: 4,
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? AppColors.primaryLight : Colors.grey,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected
                    ? (isDark ? Colors.white : AppColors.primaryDark)
                    : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMicroByteSection(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Spaced Recall Flashcard
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Spaced Recall Flashcard',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            TextButton.icon(
              onPressed: _flipCard,
              icon: const Icon(Icons.flip, size: 16),
              label: const Text('Tap to Flip'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _buildAnimatedFlashcard(isDark),

        if (widget.module.bulletPoints.length > 1) ...[
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios, size: 16),
                onPressed: _currentCardIndex > 0
                    ? () {
                        if (_isCardFlipped) _flipCard();
                        setState(() => _currentCardIndex--);
                      }
                    : null,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'Card ${_currentCardIndex + 1} of ${widget.module.bulletPoints.length}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.arrow_forward_ios, size: 16),
                onPressed: _currentCardIndex < widget.module.bulletPoints.length - 1
                    ? () {
                        if (_isCardFlipped) _flipCard();
                        setState(() => _currentCardIndex++);
                      }
                    : null,
              ),
            ],
          ),
        ],
        const SizedBox(height: 20),

        // Short Code Snippet
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Micro Code Implementation',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            IconButton(
              icon: const Icon(Icons.copy, size: 16, color: AppColors.primaryLight),
              tooltip: 'Copy Code',
              onPressed: () {
                Clipboard.setData(ClipboardData(text: _getModuleCodeSnippet()));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Code snippet copied to clipboard!'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkBackground : const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
            ),
          ),
          child: Text(
            _getModuleCodeSnippet(),
            style: const TextStyle(
              fontSize: 12,
              fontFamily: 'monospace',
              color: Color(0xFFE2E8F0),
              height: 1.45,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDeepDiveSection(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Architectural Diagram
        const CleanArchitectureDiagramWidget(),
        const SizedBox(height: 20),

        // Architectural Synthesis
        const Text(
          'Architectural Synthesis & Design Principles',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurfaceVariant : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
            ),
          ),
          child: Text(
            widget.module.summary,
            style: TextStyle(
              fontSize: 14,
              height: 1.6,
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Key Architectural Takeaways Checklist
        if (widget.module.bulletPoints.isNotEmpty) ...[
          const Text(
            'Core Architectural Pillars',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          ...widget.module.bulletPoints.asMap().entries.map((entry) {
            final index = entry.key;
            final point = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.lightSurfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryLight,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        point,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ],
    );
  }

  Widget _buildAnimatedFlashcard(bool isDark) {
    final points = widget.module.bulletPoints;
    final prompt = points.isNotEmpty ? points[_currentCardIndex % points.length] : widget.module.title;
    final answer = widget.module.summary;

    return GestureDetector(
      onTap: _flipCard,
      child: AnimatedBuilder(
        animation: _flipAnimation,
        builder: (context, child) {
          final angle = _flipAnimation.value * math.pi;
          final isUnder = _flipAnimation.value > 0.5;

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
                gradient: LinearGradient(
                  colors: isUnder
                      ? [
                          AppColors.privacyShieldDark.withValues(alpha: 0.6),
                          AppColors.darkSurfaceVariant,
                        ]
                      : [
                          AppColors.primaryDark.withValues(alpha: 0.5),
                          AppColors.darkSurfaceVariant,
                        ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isUnder ? AppColors.privacyShield : AppColors.primary,
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: isUnder
                  // Back of card (Answer / Synthesis)
                  ? Transform(
                      transform: Matrix4.identity()..rotateY(math.pi),
                      alignment: Alignment.center,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppColors.privacyShield,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'SYNTHESIS REVEALED',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              const Icon(Icons.touch_app, size: 14, color: AppColors.privacyShield),
                              const SizedBox(width: 4),
                              const Text('Tap to hide', style: TextStyle(fontSize: 11)),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Text(
                            answer,
                            style: const TextStyle(
                              fontSize: 14,
                              height: 1.4,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    )
                  // Front of card (Question / Prompt)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'ACTIVE RECALL CARD ${_currentCardIndex + 1}/${points.isEmpty ? 1 : points.length}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const Spacer(),
                            const Icon(Icons.touch_app, size: 14, color: AppColors.primaryLight),
                            const SizedBox(width: 4),
                            const Text('Tap to reveal', style: TextStyle(fontSize: 11)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          prompt,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Test your mental model, then tap to verify against architecture principles.',
                          style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic),
                        ),
                      ],
                    ),
            ),
          );
        },
      ),
    );
  }
}
