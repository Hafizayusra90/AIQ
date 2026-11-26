import 'package:adapt_iq/core/constants/app_colors.dart';
import 'package:adapt_iq/features/analytics/domain/services/study_analytics_service.dart';
import 'package:adapt_iq/features/gamification/domain/services/badge_service.dart';
import 'package:flutter/material.dart';

/// Screen: Smart Study Streak & Analytics Engine (`analytics_streak_screen.dart`)
/// • 100% On-Device analytics engine tracking streaks, weekly study volume, and peak alertness windows.
/// • Unlocks local achievement badges without remote telemetry or cloud sync.
class AnalyticsStreakScreen extends StatefulWidget {
  const AnalyticsStreakScreen({super.key});

  @override
  State<AnalyticsStreakScreen> createState() => _AnalyticsStreakScreenState();
}

class _AnalyticsStreakScreenState extends State<AnalyticsStreakScreen> {
  final StudyAnalyticsService _analyticsService = const StudyAnalyticsService();
  final BadgeService _badgeService = BadgeService();
  late AnalyticsSummary _analyticsSummary;
  late List<AchievementBadge> _badges;

  @override
  void initState() {
    super.initState();
    _analyticsSummary = _analyticsService.computeAnalytics();
    _badges = _badgeService.getAllBadges();
  }

  String _formatWeekday(DateTime date) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[date.weekday - 1];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Study Streaks & Analytics',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            Text(
              '100% Offline • Zero Remote Telemetry',
              style: TextStyle(fontSize: 10, color: AppColors.amberGlow, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 14),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.amberGlow.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.amberGlow.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🔥', style: TextStyle(fontSize: 12)),
                const SizedBox(width: 4),
                Text(
                  '${_analyticsSummary.currentStreakDays} DAYS',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: AppColors.amberGlow,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Streak Flame Hero Card
            _buildStreakHeroCard(isDark),
            const SizedBox(height: 16),

            // 2. Circadian Peak Productivity Window Insight Card
            _buildPeakAlertnessCard(isDark),
            const SizedBox(height: 20),

            // 3. Weekly Study Volume Bar Chart (Last 7 Days)
            _buildWeeklyBarChart(isDark),
            const SizedBox(height: 24),

            // 4. Local Achievement Badges Showcase
            _buildBadgesSection(isDark),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildStreakHeroCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.amberGlow.withValues(alpha: 0.22),
            AppColors.coralRed.withValues(alpha: 0.12),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.amberGlow.withValues(alpha: 0.4)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.amberGlow.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Text('🔥', style: TextStyle(fontSize: 28)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_analyticsSummary.currentStreakDays}-Day Active Streak!',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Longest Streak: ${_analyticsSummary.longestStreakDays} days • Keep momentum going!',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('This Week', '${_analyticsSummary.totalMinutesThisWeek}m', isDark),
              _buildStatItem('Sessions', '${_analyticsSummary.totalSessionsThisWeek}', isDark),
              _buildStatItem('Consistency', '100%', isDark),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, bool isDark) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: AppColors.amberGlow,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildPeakAlertnessCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.neonCyan.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.wb_sunny_outlined, color: AppColors.neonCyan, size: 20),
              const SizedBox(width: 8),
              const Text(
                'Circadian Peak Alertness Window',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.neonCyan.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'SMART EQ',
                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: AppColors.neonCyan),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            _analyticsSummary.peakProductivityWindow,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.neonCyan,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _analyticsSummary.personalizedInsight,
            style: TextStyle(
              fontSize: 12.5,
              height: 1.4,
              color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyBarChart(bool isDark) {
    final maxMins = _analyticsSummary.weeklyHistory
        .map((m) => m.minutesStudied)
        .fold<int>(60, (max, v) => v > max ? v : max);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Weekly Study Volume',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
              Text(
                'Minutes / Day',
                style: TextStyle(fontSize: 11, color: AppColors.neonPurple, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 130,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: _analyticsSummary.weeklyHistory.map((metric) {
                final heightFactor = (metric.minutesStudied / maxMins).clamp(0.15, 1.0);
                final isToday = metric.date.day == DateTime.now().day;

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          '${metric.minutesStudied}m',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: isToday ? AppColors.neonPurple : (isDark ? Colors.white60 : Colors.black54),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          height: 85 * heightFactor,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: isToday
                                  ? [AppColors.neonPurple, AppColors.neonCyan]
                                  : [
                                      AppColors.neonPurple.withValues(alpha: 0.5),
                                      AppColors.neonPurple.withValues(alpha: 0.2),
                                    ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                            borderRadius: BorderRadius.circular(6),
                            border: isToday
                                ? Border.all(color: Colors.white, width: 1.2)
                                : null,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _formatWeekday(metric.date),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: isToday ? FontWeight.w900 : FontWeight.w600,
                            color: isToday ? AppColors.neonPurple : (isDark ? Colors.white60 : Colors.black54),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadgesSection(bool isDark) {
    final unlockedCount = _badges.where((b) => b.isUnlocked).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Local Achievement Badges',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.electricMint.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$unlockedCount / ${_badges.length} Unlocked',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppColors.electricMint,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _badges.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final badge = _badges[index];
            return Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: badge.isUnlocked
                      ? AppColors.amberGlow.withValues(alpha: 0.4)
                      : (isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: badge.isUnlocked
                          ? AppColors.amberGlow.withValues(alpha: 0.15)
                          : (isDark ? AppColors.darkSurfaceVariant : AppColors.lightSurfaceVariant),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      badge.iconEmoji,
                      style: TextStyle(
                        fontSize: 22,
                        color: badge.isUnlocked ? null : Colors.grey,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              badge.title,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: badge.isUnlocked
                                    ? (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary)
                                    : (isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted),
                              ),
                            ),
                            if (badge.isUnlocked) ...[
                              const SizedBox(width: 6),
                              const Icon(Icons.check_circle, size: 14, color: AppColors.electricMint),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          badge.description,
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
