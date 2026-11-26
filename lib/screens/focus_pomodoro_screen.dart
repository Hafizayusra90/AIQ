import 'dart:async';
import 'package:adapt_iq/core/constants/app_colors.dart';
import 'package:adapt_iq/features/eq_reflection/presentation/providers/eq_reflection_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Screen: Circadian-Adaptive Focus Pomodoro (`focus_pomodoro_screen.dart`)
/// • Automatically sets 15m, 25m, or 45m focus sessions adapted to user's cognitive energy level.
/// • Low Energy (1-4): 15-Minute Micro Sprint.
/// • Moderate Energy (5-7): 25-Minute Standard Flow.
/// • High Energy (8-10): 45-Minute Deep Architecture Focus.
class FocusPomodoroScreen extends StatefulWidget {
  const FocusPomodoroScreen({super.key});

  @override
  State<FocusPomodoroScreen> createState() => _FocusPomodoroScreenState();
}

class _FocusPomodoroScreenState extends State<FocusPomodoroScreen>
    with SingleTickerProviderStateMixin {
  late int _sessionMinutes;
  late int _remainingSeconds;
  Timer? _timer;
  bool _isRunning = false;
  bool _isBreakMode = false;
  int _completedSessions = 0;

  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    // Initial default: 25 mins
    _sessionMinutes = 25;
    _remainingSeconds = _sessionMinutes * 60;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _adaptToEnergy();
    });
  }

  void _adaptToEnergy() {
    final eq = context.read<EqReflectionProvider>().latestReflection;
    if (eq != null) {
      int recommendedMins = 25;
      if (eq.energyLevel <= 4) {
        recommendedMins = 15;
      } else if (eq.energyLevel >= 8) {
        recommendedMins = 45;
      }
      _setPreset(recommendedMins, isBreak: false);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  void _setPreset(int minutes, {required bool isBreak}) {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _isBreakMode = isBreak;
      _sessionMinutes = minutes;
      _remainingSeconds = minutes * 60;
    });
  }

  void _toggleTimer() {
    if (_isRunning) {
      _timer?.cancel();
      setState(() => _isRunning = false);
    } else {
      setState(() => _isRunning = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_remainingSeconds > 0) {
          setState(() => _remainingSeconds--);
        } else {
          timer.cancel();
          setState(() {
            _isRunning = false;
            if (!_isBreakMode) {
              _completedSessions++;
            }
          });
          _showSessionCompleteDialog();
        }
      });
    }
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _remainingSeconds = _sessionMinutes * 60;
    });
  }

  void _showSessionCompleteDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Text(_isBreakMode ? '☕' : '🎯', style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 10),
              Text(_isBreakMode ? 'Break Finished!' : 'Session Complete!'),
            ],
          ),
          content: Text(
            _isBreakMode
                ? 'Your break is over. Ready to dive back into deep architecture study?'
                : 'Outstanding focus! You just completed a $_sessionMinutes-minute focus sprint. Take a 5-minute restorative breath.',
            style: const TextStyle(fontSize: 13, height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                _setPreset(5, isBreak: true);
              },
              child: const Text('Start 5m Break'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.neonPurple,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.of(ctx).pop();
                _resetTimer();
              },
              child: const Text('New Session'),
            ),
          ],
        );
      },
    );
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
    final eq = context.watch<EqReflectionProvider>().latestReflection;
    final energy = eq?.energyLevel ?? 5;

    final progress = 1.0 - (_remainingSeconds / (_sessionMinutes * 60)).clamp(0.0, 1.0);
    final accentColor = _isBreakMode
        ? AppColors.calmingTeal
        : (energy <= 4
            ? AppColors.calmingTeal
            : (energy >= 8 ? AppColors.neonCyan : AppColors.neonPurple));

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Circadian Focus Timer',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            Text(
              'Energy-Adaptive Pomodoro Pacing',
              style: TextStyle(fontSize: 10, color: AppColors.neonPurple, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 14),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.neonPurple.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.neonPurple.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle, size: 12, color: AppColors.neonPurple),
                const SizedBox(width: 4),
                Text(
                  '$_completedSessions SESSIONS',
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: AppColors.neonPurple,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Column(
          children: [
            // Cognitive energy recommendation banner
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: accentColor.withValues(alpha: 0.35)),
              ),
              child: Row(
                children: [
                  Icon(Icons.bolt, color: accentColor, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Energy Score $energy/10: '
                      '${energy <= 4 ? "Recommended 15m Micro Sprint" : (energy >= 8 ? "Recommended 45m Deep Architecture Sprint" : "Recommended 25m Standard Focus")}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: accentColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Interval Preset Selectors
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                _buildPresetChip('15m Micro', 15, isBreak: false, isDark: isDark),
                _buildPresetChip('25m Focus', 25, isBreak: false, isDark: isDark),
                _buildPresetChip('45m Deep', 45, isBreak: false, isDark: isDark),
                _buildPresetChip('5m Break', 5, isBreak: true, isDark: isDark),
                _buildPresetChip('15m Long Break', 15, isBreak: true, isDark: isDark),
              ],
            ),
            const SizedBox(height: 36),

            // Circular Countdown Timer with Animated Pulsing Glow
            AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                final pulseScale = _isRunning ? 1.0 + (_pulseController.value * 0.03) : 1.0;
                return Transform.scale(
                  scale: pulseScale,
                  child: Container(
                    width: 250,
                    height: 250,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: accentColor.withValues(alpha: _isRunning ? 0.25 : 0.08),
                          blurRadius: _isRunning ? 32 : 12,
                          spreadRadius: _isRunning ? 4 : 0,
                        ),
                      ],
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 240,
                          height: 240,
                          child: CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 10,
                            backgroundColor: accentColor.withValues(alpha: 0.15),
                            valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                          ),
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _formatTime(_remainingSeconds),
                              style: const TextStyle(
                                fontSize: 44,
                                fontWeight: FontWeight.w900,
                                fontFamily: 'monospace',
                                letterSpacing: -1,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _isBreakMode ? 'RESTORATIVE BREAK' : 'ACTIVE FOCUS FLOW',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: accentColor,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 40),

            // Primary Timer Controls: Play/Pause and Reset
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton.filled(
                  iconSize: 24,
                  style: IconButton.styleFrom(
                    backgroundColor: isDark ? AppColors.darkSurfaceVariant : AppColors.lightSurfaceVariant,
                    foregroundColor: isDark ? Colors.white : Colors.black87,
                    padding: const EdgeInsets.all(16),
                  ),
                  icon: const Icon(Icons.refresh_rounded),
                  tooltip: 'Reset Timer',
                  onPressed: _resetTimer,
                ),
                const SizedBox(width: 24),
                IconButton.filled(
                  iconSize: 36,
                  style: IconButton.styleFrom(
                    backgroundColor: accentColor,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.all(20),
                    shadowColor: accentColor.withValues(alpha: 0.4),
                    elevation: 6,
                  ),
                  icon: Icon(_isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded),
                  tooltip: _isRunning ? 'Pause' : 'Start Focus',
                  onPressed: _toggleTimer,
                ),
              ],
            ),
            const SizedBox(height: 28),

            // Quote / Mindset Tip
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.tips_and_updates_outlined, color: AppColors.amberGlow, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _isBreakMode
                          ? 'Look at distant objects, hydrate, and relax your eyes away from code screens.'
                          : 'Zero distractions: notifications are silenced locally. Immerse in the current module.',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPresetChip(String label, int minutes, {required bool isBreak, required bool isDark}) {
    final isSelected = _sessionMinutes == minutes && _isBreakMode == isBreak;
    final color = isBreak ? AppColors.calmingTeal : AppColors.neonPurple;

    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
          color: isSelected ? Colors.black : (isDark ? Colors.white70 : Colors.black87),
        ),
      ),
      selected: isSelected,
      selectedColor: color,
      backgroundColor: isDark ? AppColors.darkSurfaceVariant : AppColors.lightSurfaceVariant,
      side: BorderSide(
        color: isSelected ? color : (isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onSelected: (_) => _setPreset(minutes, isBreak: isBreak),
    );
  }
}
