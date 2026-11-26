import 'dart:math' as math;
import 'package:adapt_iq/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

/// Renders the 3 signature concentric activity rings of AdaptIQ:
/// 1. Outer Ring (Cyan): Cognitive Alertness / Energy Level
/// 2. Middle Ring (Purple): Module Completion Flow
/// 3. Inner Ring (Teal): Spaced Repetition Retention Rate
class CircadianConcentricRings extends StatelessWidget {
  final double size;
  final double energyProgress;
  final double completionProgress;
  final double retentionProgress;

  const CircadianConcentricRings({
    super.key,
    this.size = 110,
    this.energyProgress = 0.75,
    this.completionProgress = 0.60,
    this.retentionProgress = 0.85,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ConcentricRingsPainter(
          energyProgress: energyProgress,
          completionProgress: completionProgress,
          retentionProgress: retentionProgress,
        ),
      ),
    );
  }
}

class _ConcentricRingsPainter extends CustomPainter {
  final double energyProgress;
  final double completionProgress;
  final double retentionProgress;

  _ConcentricRingsPainter({
    required this.energyProgress,
    required this.completionProgress,
    required this.retentionProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width / 2;

    const strokeWidth = 6.0;
    const gap = 4.0;

    // Ring 1: Outer Cyan
    _drawRing(
      canvas: canvas,
      center: center,
      radius: maxRadius - (strokeWidth / 2),
      progress: energyProgress,
      strokeWidth: strokeWidth,
      color: AppColors.neonCyan,
      bgColor: AppColors.neonCyan.withValues(alpha: 0.15),
    );

    // Ring 2: Middle Purple
    _drawRing(
      canvas: canvas,
      center: center,
      radius: maxRadius - (strokeWidth / 2) - strokeWidth - gap,
      progress: completionProgress,
      strokeWidth: strokeWidth,
      color: AppColors.neonPurple,
      bgColor: AppColors.neonPurple.withValues(alpha: 0.15),
    );

    // Ring 3: Inner Teal
    _drawRing(
      canvas: canvas,
      center: center,
      radius: maxRadius - (strokeWidth / 2) - (strokeWidth * 2) - (gap * 2),
      progress: retentionProgress,
      strokeWidth: strokeWidth,
      color: AppColors.calmingTeal,
      bgColor: AppColors.calmingTeal.withValues(alpha: 0.15),
    );
  }

  void _drawRing({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required double progress,
    required double strokeWidth,
    required Color color,
    required Color bgColor,
  }) {
    final bgPaint = Paint()
      ..color = bgColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, bgPaint);

    final fgPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final sweepAngle = (progress.clamp(0.0, 1.0)) * 2 * math.pi;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawArc(rect, -math.pi / 2, sweepAngle, false, fgPaint);
  }

  @override
  bool shouldRepaint(covariant _ConcentricRingsPainter oldDelegate) {
    return oldDelegate.energyProgress != energyProgress ||
        oldDelegate.completionProgress != completionProgress ||
        oldDelegate.retentionProgress != retentionProgress;
  }
}
