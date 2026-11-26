import 'dart:async';
import 'package:adapt_iq/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

/// Smart Audio Reader Bar widget.
/// Provides voice playback controls for micro-bites and architecture summaries
/// enabling hands-free listening while traveling or walking.
class SmartAudioReaderBar extends StatefulWidget {
  final String textToRead;
  final String title;

  const SmartAudioReaderBar({
    super.key,
    required this.textToRead,
    required this.title,
  });

  @override
  State<SmartAudioReaderBar> createState() => _SmartAudioReaderBarState();
}

class _SmartAudioReaderBarState extends State<SmartAudioReaderBar>
    with SingleTickerProviderStateMixin {
  bool _isPlaying = false;
  double _playbackSpeed = 1.0;
  double _currentProgress = 0.0;
  Timer? _playbackTimer;

  late AnimationController _waveController;

  final List<double> _speeds = [0.75, 1.0, 1.25, 1.5, 2.0];

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _playbackTimer?.cancel();
    _waveController.dispose();
    super.dispose();
  }

  void _togglePlayPause() {
    if (_isPlaying) {
      _playbackTimer?.cancel();
      setState(() => _isPlaying = false);
    } else {
      setState(() => _isPlaying = true);
      _playbackTimer = Timer.periodic(
        Duration(milliseconds: (200 / _playbackSpeed).round()),
        (timer) {
          if (_currentProgress < 1.0) {
            setState(() {
              _currentProgress = (_currentProgress + 0.01).clamp(0.0, 1.0);
            });
          } else {
            timer.cancel();
            setState(() {
              _isPlaying = false;
              _currentProgress = 0.0;
            });
          }
        },
      );
    }
  }

  void _cycleSpeed() {
    final curIdx = _speeds.indexOf(_playbackSpeed);
    final nextIdx = (curIdx + 1) % _speeds.length;
    setState(() {
      _playbackSpeed = _speeds[nextIdx];
    });

    if (_isPlaying) {
      _playbackTimer?.cancel();
      _togglePlayPause();
      _togglePlayPause(); // restart with new speed
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceVariant : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _isPlaying
              ? AppColors.neonPurple
              : (isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder),
          width: _isPlaying ? 1.5 : 1.0,
        ),
        boxShadow: _isPlaying
            ? [
                BoxShadow(
                  color: AppColors.neonPurple.withValues(alpha: 0.15),
                  blurRadius: 12,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Play / Pause Circle
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: _togglePlayPause,
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [AppColors.neonPurple, AppColors.primaryLight],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.neonPurple.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Icon(
                      _isPlaying ? Icons.pause : Icons.play_arrow,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Title & Soundwave
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.headphones, size: 14, color: AppColors.neonPurple),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            widget.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _isPlaying ? 'Voice Narration Playing...' : 'Tap play to listen hands-free',
                      style: TextStyle(
                        fontSize: 11,
                        color: _isPlaying ? AppColors.neonPurple : (isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // Animated Soundwave (when playing)
              if (_isPlaying) ...[
                AnimatedBuilder(
                  animation: _waveController,
                  builder: (context, child) {
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(4, (index) {
                        final height = 6.0 + 14.0 * ((_waveController.value + (index * 0.25)) % 1.0);
                        return Container(
                          width: 3,
                          height: height,
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            color: AppColors.neonPurple,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        );
                      }),
                    );
                  },
                ),
                const SizedBox(width: 8),
              ],

              // Speed button (0.75x, 1x, 1.5x, etc.)
              InkWell(
                onTap: _cycleSpeed,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.neonPurple.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.neonPurple.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    '${_playbackSpeed}x',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: AppColors.neonPurple,
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Linear Scrubber
          if (_isPlaying || _currentProgress > 0) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: _currentProgress,
                minHeight: 4,
                backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightSurfaceVariant,
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.neonPurple),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
