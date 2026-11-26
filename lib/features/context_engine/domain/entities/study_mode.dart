import 'package:adapt_iq/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

/// Represents dynamically inferred study modes based on environmental context and user EQ.
enum StudyMode {
  deepFocus(
    label: 'Deep Focus Mode',
    shortDescription: 'Ideal for complex problem-solving & uninterrupted synthesis.',
    icon: Icons.psychology_outlined,
    primaryColor: AppColors.moodFocused,
    sessionLengthMinutes: 45,
  ),
  microBite(
    label: 'Micro-Bite Mode',
    shortDescription: 'Digestible 3-5 minute quick modules to reduce cognitive strain.',
    icon: Icons.bolt_outlined,
    primaryColor: AppColors.tertiary,
    sessionLengthMinutes: 5,
  ),
  spacedRepetition(
    label: 'Spaced Repetition',
    shortDescription: 'Active recall and card drills optimal for evening retention.',
    icon: Icons.replay_circle_filled_outlined,
    primaryColor: AppColors.moodCalm,
    sessionLengthMinutes: 15,
  ),
  offlineReview(
    label: 'Offline Vault Mode',
    shortDescription: '100% locally cached interactive modules without network demand.',
    icon: Icons.cloud_off_outlined,
    primaryColor: AppColors.offlineWarning,
    sessionLengthMinutes: 20,
  ),
  cramBurst(
    label: 'High-Yield Sprint',
    shortDescription: 'Prioritizing essential summaries and exam formulas.',
    icon: Icons.timer_outlined,
    primaryColor: AppColors.deadlineUrgent,
    sessionLengthMinutes: 25,
  );

  final String label;
  final String shortDescription;
  final IconData icon;
  final Color primaryColor;
  final int sessionLengthMinutes;

  const StudyMode({
    required this.label,
    required this.shortDescription,
    required this.icon,
    required this.primaryColor,
    required this.sessionLengthMinutes,
  });
}
