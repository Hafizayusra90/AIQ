import 'dart:math' as math;
import 'package:adapt_iq/core/constants/app_colors.dart';
import 'package:adapt_iq/core/utils/date_time_utils.dart';
import 'package:flutter/material.dart';

/// Circadian Analog & Digital Clock Widget
/// Renders the signature AdaptIQ gear-mechanism analog clock with glowing
/// circadian arcs, hour ticks, moving hands, and digital time display badge.
class CircadianAnalogClock extends StatefulWidget {
  final double size;

  const CircadianAnalogClock({super.key, this.size = 210});

  @override
  State<CircadianAnalogClock> createState() => _CircadianAnalogClockState();
}

class _CircadianAnalogClockState extends State<CircadianAnalogClock>
    with SingleTickerProviderStateMixin {
  late AnimationController _gearAnimController;

  @override
  void initState() {
    super.initState();
    _gearAnimController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 40),
    )..repeat();
  }

  @override
  void dispose() {
    _gearAnimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final timeStr = DateTimeUtils.formatTime(now);

    return Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        color: const Color(0xFF131926),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF243247), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Top right settings gear icon
          Positioned(
            top: 2,
            right: 2,
            child: Icon(
              Icons.settings_outlined,
              size: 16,
              color: AppColors.darkTextMuted.withValues(alpha: 0.5),
            ),
          ),

          // Analog clock dial with gears and hands
          AnimatedBuilder(
            animation: _gearAnimController,
            builder: (context, _) {
              return CustomPaint(
                size: Size(widget.size - 24, widget.size - 24),
                painter: _CircadianClockPainter(
                  currentTime: now,
                  gearRotation: _gearAnimController.value * 2 * math.pi,
                ),
              );
            },
          ),

          // Digital time capsule pill at bottom center of dial
          Positioned(
            bottom: 22,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFF0F1724).withValues(alpha: 0.95),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF00F0FF).withValues(alpha: 0.4)),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00F0FF).withValues(alpha: 0.15),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Text(
                timeStr,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CircadianClockPainter extends CustomPainter {
  final DateTime currentTime;
  final double gearRotation;

  _CircadianClockPainter({
    required this.currentTime,
    required this.gearRotation,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // 1. Clock face background
    final facePaint = Paint()
      ..color = const Color(0xFF0C1320)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius - 4, facePaint);

    // 2. Outer Circadian Arc Glow (Cyan and Purple)
    final arcRect = Rect.fromCircle(center: center, radius: radius - 6);
    final arcPaintCyan = Paint()
      ..color = const Color(0xFF00F0FF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    final arcPaintPurple = Paint()
      ..color = const Color(0xFFA855F7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    // Top and side circadian arcs
    canvas.drawArc(arcRect, -math.pi * 0.7, math.pi * 0.8, false, arcPaintCyan);
    canvas.drawArc(arcRect, math.pi * 0.3, math.pi * 0.7, false, arcPaintPurple);

    // 3. Inner mechanical gears illustration
    final gearCenter = center + const Offset(0, -6);
    _drawGear(canvas, gearCenter, radius * 0.38, gearRotation, const Color(0xFF1E2D44));
    _drawGear(canvas, gearCenter + const Offset(-18, 14), radius * 0.24, -gearRotation * 1.5, const Color(0xFF2B3E5C));

    // 4. Hour numbers (12, 1, 2, ..., 11)
    const textStyle = TextStyle(
      color: Color(0xFF8E9BAE),
      fontSize: 10,
      fontWeight: FontWeight.w700,
    );

    for (int i = 1; i <= 12; i++) {
      final angle = (i * 30 - 90) * (math.pi / 180);
      final textOffset = Offset(
        center.dx + (radius - 18) * math.cos(angle),
        center.dy + (radius - 18) * math.sin(angle),
      );

      final textSpan = TextSpan(text: '$i', style: textStyle);
      final textPainter = TextPainter(
        text: textSpan,
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        textOffset - Offset(textPainter.width / 2, textPainter.height / 2),
      );
    }

    // 5. Clock Hands (Hours & Minutes)
    final hour = currentTime.hour % 12;
    final minute = currentTime.minute;
    final second = currentTime.second;

    final hourAngle = ((hour + minute / 60.0) * 30 - 90) * (math.pi / 180);
    final minuteAngle = ((minute + second / 60.0) * 6 - 90) * (math.pi / 180);

    // Hour Hand (Cyan glow)
    final hourHandPaint = Paint()
      ..color = const Color(0xFF00F0FF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;
    final hourEnd = center + Offset((radius * 0.42) * math.cos(hourAngle), (radius * 0.42) * math.sin(hourAngle));
    canvas.drawLine(center, hourEnd, hourHandPaint);

    // Minute Hand (White/Cyan)
    final minuteHandPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    final minuteEnd = center + Offset((radius * 0.65) * math.cos(minuteAngle), (radius * 0.65) * math.sin(minuteAngle));
    canvas.drawLine(center, minuteEnd, minuteHandPaint);

    // Center pivot dot
    final centerDotPaint = Paint()..color = const Color(0xFF00F0FF);
    canvas.drawCircle(center, 4, centerDotPaint);
  }

  void _drawGear(Canvas canvas, Offset center, double radius, double rotation, Color color) {
    final gearPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);

    // Outer gear body
    canvas.drawCircle(Offset.zero, radius, gearPaint);

    // Gear teeth
    const numTeeth = 8;
    for (int i = 0; i < numTeeth; i++) {
      final angle = (i * 360 / numTeeth) * (math.pi / 180);
      final toothRect = Rect.fromCenter(
        center: Offset(radius * math.cos(angle), radius * math.sin(angle)),
        width: radius * 0.28,
        height: radius * 0.28,
      );
      canvas.drawRect(toothRect, gearPaint);
    }

    // Center hole
    final holePaint = Paint()
      ..color = const Color(0xFF0C1320)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset.zero, radius * 0.35, holePaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CircadianClockPainter oldDelegate) {
    return oldDelegate.currentTime != currentTime || oldDelegate.gearRotation != gearRotation;
  }
}
