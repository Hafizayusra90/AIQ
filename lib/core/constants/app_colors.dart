import 'package:flutter/material.dart';

/// Semantic and design system color palette for AdaptIQ.
class AppColors {
  AppColors._();

  // Primary brand palette (Modern Deep Indigo)
  static const Color primary = Color(0xFF4F46E5);
  static const Color primaryLight = Color(0xFF818CF8);
  static const Color primaryDark = Color(0xFF3730A3);

  // Secondary focus accent (Teal / Cyan)
  static const Color secondary = Color(0xFF0D9488);
  static const Color secondaryLight = Color(0xFF2DD4BF);
  static const Color secondaryDark = Color(0xFF115E59);

  // Tertiary energy accent (Warm Amber)
  static const Color tertiary = Color(0xFFF59E0B);
  static const Color tertiaryLight = Color(0xFFFBBF24);

  // Privacy & Local-first guarantee badge
  static const Color privacyShield = Color(0xFF059669);
  static const Color privacyShieldLight = Color(0xFFD1FAE5);
  static const Color privacyShieldDark = Color(0xFF064E3B);

  // EQ / Emotional state categorical colors
  static const Color moodEnergized = Color(0xFF10B981); // Emerald
  static const Color moodCalm = Color(0xFF0284C7);      // Sky Blue
  static const Color moodFocused = Color(0xFF8B5CF6);   // Deep Violet
  static const Color moodOverwhelmed = Color(0xFFF43F5E); // Rose/Coral
  static const Color moodFatigued = Color(0xFFD97706);  // Amber
  static const Color moodAnxious = Color(0xFFEA580C);   // Warm Orange

  // Light theme neutrals
  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFF1F5F9);
  static const Color lightCardBorder = Color(0xFFE2E8F0);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF475569);
  static const Color lightTextMuted = Color(0xFF94A3B8);

  // Dark theme neutrals (OLED-friendly dark slate)
  static const Color darkBackground = Color(0xFF090D16);
  static const Color darkSurface = Color(0xFF111827);
  static const Color darkSurfaceVariant = Color(0xFF1E293B);
  static const Color darkCardBorder = Color(0xFF334155);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFFCBD5E1);
  static const Color darkTextMuted = Color(0xFF64748B);

  // State indicators
  static const Color onlineSuccess = Color(0xFF22C55E);
  static const Color offlineWarning = Color(0xFFF97316);
  static const Color deadlineUrgent = Color(0xFFEF4444);

  // ---------------------------------------------------------------------------
  // 🎨 Dark Theme Color Palette Guide (Cyber / Neon Production Palette)
  // ---------------------------------------------------------------------------

  /// Morning Focus Window / High Energy
  /// Hex: #00F0FF (Neon Cyan / Cyber Blue)
  /// Purpose: Sharpened focus, high alertness, deep architecture, high-energy modules.
  static const Color neonCyan = Color(0xFF00F0FF);
  static const Color morningFocus = Color(0xFF00F0FF);

  /// Midday Momentum / Coding
  /// Hex: #A855F7 (Neon Electric Purple)
  /// Purpose: Creative problem-solving & coding/interactive sets vibrance.
  static const Color neonPurple = Color(0xFFA855F7);
  static const Color middayMomentum = Color(0xFFA855F7);

  /// Evening Synthesis / Spaced Repetition
  /// Hex: #F59E0B (Amber Glow / Warm Gold)
  /// Purpose: Revision & memory recall without visual fatigue.
  static const Color amberGlow = Color(0xFFF59E0B);
  static const Color eveningSynthesis = Color(0xFFF59E0B);

  /// Night Micro-Review / Low Energy
  /// Hex: #10B981 (Calming Teal / Muted Emerald)
  /// Purpose: Relaxed reading, low cognitive load (3-min micro-bites), soothing night mode.
  static const Color calmingTeal = Color(0xFF10B981);
  static const Color nightReview = Color(0xFF10B981);

  /// Privacy & Security (PrivacyAuditScreen)
  /// Hex: #00FF87 (Electric Mint Green)
  /// Purpose: Security, zero-data leak, and 100% local compliance badge.
  static const Color electricMint = Color(0xFF00FF87);
  static const Color privacySecurity = Color(0xFF00FF87);

  /// High-Yield Sprint / Urgent Deadlines
  /// Hex: #FF4D4D (High-Contrast Coral Red / Crimson)
  /// Purpose: Immediate attention, high priority, and urgency (<24h deadline).
  static const Color coralRed = Color(0xFFFF4D4D);
  static const Color sprintUrgent = Color(0xFFFF4D4D);
}
