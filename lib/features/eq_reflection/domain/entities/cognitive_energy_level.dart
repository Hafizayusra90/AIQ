import 'package:flutter/material.dart';

/// Semantic tiers for the 1-10 self-reported energy level.
class CognitiveEnergyLevel {
  final int value; // 1 to 10

  const CognitiveEnergyLevel(this.value) : assert(value >= 1 && value <= 10);

  String get label {
    if (value <= 3) return 'Low Battery / High Fatigue';
    if (value <= 6) return 'Balanced / Steady State';
    if (value <= 8) return 'High Focus / Active Alert';
    return 'Peak Hyperfocus';
  }

  Color get indicatorColor {
    if (value <= 3) return const Color(0xFFEF4444); // Red/Coral
    if (value <= 6) return const Color(0xFFF59E0B); // Amber
    if (value <= 8) return const Color(0xFF3B82F6); // Blue
    return const Color(0xFF10B981); // Emerald
  }

  String get guidanceText {
    if (value <= 3) {
      return 'Light 3-minute micro-bites suggested. Avoid long multi-concept synthesis right now.';
    } else if (value <= 6) {
      return 'Comfortable pace. Ideal for quizzes, flashcards, and structured problem walkthroughs.';
    } else {
      return 'Prime cognitive window. Dive into complex architectural designs and difficult concepts.';
    }
  }
}
