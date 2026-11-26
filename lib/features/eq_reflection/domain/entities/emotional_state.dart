import 'package:adapt_iq/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

/// Privacy-first, self-reported emotional states without camera biometrics.
enum EmotionalState {
  energized(
    label: 'Energized',
    emoji: '⚡',
    subtitle: 'High drive & enthusiasm',
    color: AppColors.moodEnergized,
    suggestedDurationMins: 45,
  ),
  calm(
    label: 'Calm & Centered',
    emoji: '🧘',
    subtitle: 'Steady and relaxed focus',
    color: AppColors.moodCalm,
    suggestedDurationMins: 30,
  ),
  focused(
    label: 'Deep Flow',
    emoji: '🎯',
    subtitle: 'Immersed in deep thinking',
    color: AppColors.moodFocused,
    suggestedDurationMins: 50,
  ),
  overwhelmed(
    label: 'Overwhelmed',
    emoji: '🌪️',
    subtitle: 'High cognitive pressure',
    color: AppColors.moodOverwhelmed,
    suggestedDurationMins: 5,
  ),
  fatigued(
    label: 'Fatigued',
    emoji: '🔋',
    subtitle: 'Low battery & drained',
    color: AppColors.moodFatigued,
    suggestedDurationMins: 5,
  ),
  anxious(
    label: 'Anxious / Stressed',
    emoji: '😰',
    subtitle: 'Deadline tension or unease',
    color: AppColors.moodAnxious,
    suggestedDurationMins: 10,
  );

  final String label;
  final String emoji;
  final String subtitle;
  final Color color;
  final int suggestedDurationMins;

  const EmotionalState({
    required this.label,
    required this.emoji,
    required this.subtitle,
    required this.color,
    required this.suggestedDurationMins,
  });
}
