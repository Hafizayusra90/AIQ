import 'dart:async';
import 'dart:math' as math;
import 'package:adapt_iq/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

/// Interactive audio waveform player for the Night Micro-Review and audio summaries.
/// Features a play/pause toggle, animated soundwave equalizer bars, and elapsed timer.
class AudioWaveformPlayer extends StatefulWidget {
  final String title;
  final int totalSeconds;

  const AudioWaveformPlayer({
    super.key,
    this.title = 'Circadian Micro-Bite Audio Synthesis',
    this.totalSeconds = 200, // 03:20
  });

  @override
  State<AudioWaveformPlayer> createState() => _AudioWaveformPlayerState();
}

class _AudioWaveformPlayerState extends State<AudioWaveformPlayer>
    with SingleTickerProviderStateMixin {
  bool _isPlaying = false;
  int _elapsedSeconds = 0;
  Timer? _playbackTimer;
  late AnimationController _animController;

  // Preset waveform amplitudes for realistic aesthetic
  final List<double> _barAmplitudes = [
    0.3, 0.5, 0.8, 0.4, 0.9, 0.6, 0.7, 1.0, 0.8, 0.5,
    0.9, 0.7, 0.4, 0.8, 0.6, 0.9, 0.5, 0.7, 0.4, 0.6,
    0.8, 0.5, 0.3, 0.6,
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _playbackTimer?.cancel();
    _animController.dispose();
    super.dispose();
  }

  void _togglePlayPause() {
    setState(() {
      _isPlaying = !_isPlaying;
      if (_isPlaying) {
        _playbackTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
          if (!mounted) return;
          setState(() {
            if (_elapsedSeconds < widget.totalSeconds) {
              _elapsedSeconds++;
            } else {
              _elapsedSeconds = 0;
              _isPlaying = false;
              _playbackTimer?.cancel();
            }
          });
        });
      } else {
        _playbackTimer?.cancel();
      }
    });
  }

  String _formatDuration(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final timeStr = _formatDuration(_elapsedSeconds);
    final totalStr = _formatDuration(widget.totalSeconds);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF0C101A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _isPlaying
              ? AppColors.neonPurple.withValues(alpha: 0.6)
              : const Color(0xFF1E293B),
          width: 1.2,
        ),
        boxShadow: _isPlaying
            ? [
                BoxShadow(
                  color: AppColors.neonPurple.withValues(alpha: 0.25),
                  blurRadius: 14,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          // Play / Pause Circular Button
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _togglePlayPause,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.neonPurple, Color(0xFF7C3AED)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.neonPurple.withValues(alpha: 0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Waveform Equalizer Bars
          Expanded(
            child: AnimatedBuilder(
              animation: _animController,
              builder: (context, _) {
                final animVal = _animController.value;
                return SizedBox(
                  height: 32,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: List.generate(_barAmplitudes.length, (i) {
                      final base = _barAmplitudes[i];
                      final dynamicFactor = _isPlaying
                          ? (0.4 + 0.6 * math.sin(animVal * math.pi * 2 + i * 0.4).abs())
                          : 0.35;
                      final barHeight = (base * dynamicFactor * 26).clamp(4.0, 28.0);

                      final isPurple = i % 2 == 0;
                      final barColor = _isPlaying
                          ? (isPurple ? AppColors.neonPurple : AppColors.neonCyan)
                          : const Color(0xFF334155);

                      return Container(
                        width: 3.0,
                        height: barHeight,
                        decoration: BoxDecoration(
                          color: barColor,
                          borderRadius: BorderRadius.circular(2),
                          boxShadow: _isPlaying
                              ? [
                                  BoxShadow(
                                    color: barColor.withValues(alpha: 0.5),
                                    blurRadius: 4,
                                  ),
                                ]
                              : null,
                        ),
                      );
                    }),
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 12),

          // Digital Timer Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF131926),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFF243247)),
            ),
            child: Text(
              _isPlaying ? '$timeStr / $totalStr' : timeStr,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.neonCyan,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
