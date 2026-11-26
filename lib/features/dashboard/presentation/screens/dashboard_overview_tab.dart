import 'package:adapt_iq/core/constants/app_colors.dart';
import 'package:adapt_iq/core/navigation/app_navigation_provider.dart';
import 'package:adapt_iq/core/utils/date_time_utils.dart';
import 'package:adapt_iq/features/adaptive_learning/domain/entities/learning_module.dart';
import 'package:adapt_iq/features/adaptive_learning/presentation/providers/adaptive_learning_provider.dart';
import 'package:adapt_iq/features/adaptive_learning/presentation/widgets/recommended_modules_carousel.dart';
import 'package:adapt_iq/features/context_engine/domain/entities/context_state.dart';
import 'package:adapt_iq/features/context_engine/domain/entities/task_deadline.dart';
import 'package:adapt_iq/features/context_engine/presentation/providers/context_engine_provider.dart';
import 'package:adapt_iq/features/context_engine/presentation/widgets/context_banner_card.dart';
import 'package:adapt_iq/features/context_engine/presentation/widgets/deadline_countdown_widget.dart';
import 'package:adapt_iq/features/auth/domain/entities/user_profile.dart';
import 'package:adapt_iq/features/auth/presentation/providers/auth_provider.dart';
import 'package:adapt_iq/features/dashboard/presentation/widgets/audio_waveform_player.dart';
import 'package:adapt_iq/features/dashboard/presentation/widgets/circadian_analog_clock.dart';
import 'package:adapt_iq/features/dashboard/presentation/widgets/circadian_concentric_rings.dart';
import 'package:adapt_iq/features/eq_reflection/domain/entities/emotional_state.dart';
import 'package:adapt_iq/features/eq_reflection/domain/entities/eq_reflection_entry.dart';
import 'package:adapt_iq/features/eq_reflection/presentation/providers/eq_reflection_provider.dart';
import 'package:adapt_iq/features/eq_reflection/presentation/screens/deep_check_in_screen.dart';
import 'package:adapt_iq/screens/ai_assistant_screen.dart';
import 'package:adapt_iq/screens/analytics_streak_screen.dart';
import 'package:adapt_iq/screens/focus_pomodoro_screen.dart';
import 'package:adapt_iq/screens/smart_summarizer_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DashboardOverviewTab extends StatefulWidget {
  const DashboardOverviewTab({super.key});

  @override
  State<DashboardOverviewTab> createState() => _DashboardOverviewTabState();
}

class _DashboardOverviewTabState extends State<DashboardOverviewTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _triggerAdaptiveSync();
    });
  }

  void _triggerAdaptiveSync() {
    final contextState = context.read<ContextEngineProvider>().contextState;
    final latestEq = context.read<EqReflectionProvider>().latestReflection;

    if (contextState != null) {
      context.read<AdaptiveLearningProvider>().adaptCurriculum(
            contextState: contextState,
            eqEntry: latestEq,
          );
    }
  }

  Color _getCircadianAccentColor(TimeOfDayPeriod? period) {
    if (period == null) return AppColors.neonCyan;
    switch (period) {
      case TimeOfDayPeriod.morningFocus:
        return AppColors.neonCyan;
      case TimeOfDayPeriod.middayMomentum:
        return AppColors.neonPurple;
      case TimeOfDayPeriod.eveningReview:
        return AppColors.amberGlow;
      case TimeOfDayPeriod.nightRestorative:
        return AppColors.calmingTeal;
    }
  }

  String _getCircadianGreeting(String name) {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) {
      return 'Good morning, $name';
    } else if (hour >= 12 && hour < 17) {
      return 'Good afternoon, $name';
    } else if (hour >= 17 && hour < 22) {
      return 'Good evening, $name';
    } else {
      return 'Late hours focus, $name';
    }
  }

  String _getEnergyDescriptor(int energy) {
    if (energy >= 7) return 'High Focus / Active Alert';
    if (energy >= 4) return 'Balanced Focus / Steady Pace';
    return 'Low Energy / Restorative Mode';
  }

  String _getEnergyTip(int energy) {
    if (energy >= 7) {
      return '💡 Tip: Ideal for tackling challenging algorithms and complex syntax right now.';
    } else if (energy >= 4) {
      return '💡 Tip: Steady momentum window. Great for consistent spaced repetition and exercises.';
    } else {
      return '💡 Tip: Low energy detected. 3-minute micro-bites and audio review recommended.';
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUser;

    final contextProvider = context.watch<ContextEngineProvider>();
    final eqProvider = context.watch<EqReflectionProvider>();
    final learningProvider = context.watch<AdaptiveLearningProvider>();

    final contextState = contextProvider.contextState;
    final periodColor = _getCircadianAccentColor(contextState?.timePeriod);
    final latestEq = eqProvider.latestReflection;
    final modules = learningProvider.recommendedModules;
    final nearestDeadline = contextState?.nearestDeadline;
    final isUrgentDeadline = nearestDeadline?.isDueWithin24Hours ?? false;

    final currentMood = latestEq?.emotionalState ?? EmotionalState.focused;
    final currentEnergy = latestEq?.energyLevel ?? 7;

    return RefreshIndicator(
      onRefresh: () async {
        await contextProvider.refreshContext();
        await eqProvider.refreshReflectionData();
        _triggerAdaptiveSync();
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 900;

          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: isWide
                ? _buildWideTwoColumnLayout(
                    user: user,
                    contextState: contextState,
                    periodColor: periodColor,
                    isDark: isDark,
                    isUrgentDeadline: isUrgentDeadline,
                    nearestDeadline: nearestDeadline,
                    latestEq: latestEq,
                    currentMood: currentMood,
                    currentEnergy: currentEnergy,
                    learningProvider: learningProvider,
                    modules: modules,
                    contextProvider: contextProvider,
                  )
                : _buildStackedMobileLayout(
                    user: user,
                    contextState: contextState,
                    periodColor: periodColor,
                    isDark: isDark,
                    isUrgentDeadline: isUrgentDeadline,
                    nearestDeadline: nearestDeadline,
                    latestEq: latestEq,
                    currentMood: currentMood,
                    currentEnergy: currentEnergy,
                    learningProvider: learningProvider,
                    modules: modules,
                    contextProvider: contextProvider,
                  ),
          );
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 🖥️ WIDE 2-COLUMN CYBER DASHBOARD LAYOUT (Image 1 Style)
  // ---------------------------------------------------------------------------
  Widget _buildWideTwoColumnLayout({
    required UserProfile? user,
    required ContextState? contextState,
    required Color periodColor,
    required bool isDark,
    required bool isUrgentDeadline,
    required TaskDeadline? nearestDeadline,
    required EqReflectionEntry? latestEq,
    required EmotionalState currentMood,
    required int currentEnergy,
    required AdaptiveLearningProvider learningProvider,
    required List<LearningModule> modules,
    required ContextEngineProvider contextProvider,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left Column (flex: 7)
        Expanded(
          flex: 7,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Personalized Greeting Card
              _buildGreetingCard(user, isDark),
              const SizedBox(height: 14),

              // 2. Urgent Sprint Alert Banner
              if (isUrgentDeadline && nearestDeadline != null) ...[
                _buildUrgentDeadlineBanner(nearestDeadline, isDark),
                const SizedBox(height: 14),
              ] else ...[
                _buildDefaultUrgentSprintCard(isDark),
                const SizedBox(height: 14),
              ],

              // 3. 100% Zero-Surveillance Privacy Shield Card
              _buildPrivacyShieldCard(isDark),
              const SizedBox(height: 16),

              // 4. Quick Mood & Energy Input (Interactive Chips & Slider)
              _buildQuickMoodAndEnergyCard(currentMood, currentEnergy, isDark),
              const SizedBox(height: 16),

              // 5. Phase 2 Quick-Launch Suite
              _buildInteractiveQuickActions(isDark),
              const SizedBox(height: 20),

              // 6. Recommended Modules Carousel
              _buildRecommendedModulesSection(learningProvider, modules),
              const SizedBox(height: 24),

              // 7. Deadlines Tracker
              const DeadlineCountdownWidget(),
              const SizedBox(height: 36),
            ],
          ),
        ),

        const SizedBox(width: 20),

        // Right Column (flex: 5)
        Expanded(
          flex: 5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Row: Analog Clock + High-Yield Alerts Card
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CircadianAnalogClock(size: 195),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _buildHighYieldAlertsCard(isDark, nearestDeadline),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Night Micro-Review Card with Concentric Activity Rings & Audio Waveform Player
              _buildNightMicroReviewCard(currentEnergy, isDark),
              const SizedBox(height: 16),

              // Context Engine Banner
              if (contextState != null) ...[
                ContextBannerCard(
                  contextState: contextState,
                  onRefresh: () => contextProvider.refreshContext(),
                ),
                const SizedBox(height: 16),
              ],
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 📱 STACKED MOBILE LAYOUT
  // ---------------------------------------------------------------------------
  Widget _buildStackedMobileLayout({
    required UserProfile? user,
    required ContextState? contextState,
    required Color periodColor,
    required bool isDark,
    required bool isUrgentDeadline,
    required TaskDeadline? nearestDeadline,
    required EqReflectionEntry? latestEq,
    required EmotionalState currentMood,
    required int currentEnergy,
    required AdaptiveLearningProvider learningProvider,
    required List<LearningModule> modules,
    required ContextEngineProvider contextProvider,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Personalized Greeting Card
        _buildGreetingCard(user, isDark),
        const SizedBox(height: 14),

        // 2. Clock & Alerts Card Row (or stacked on very small screens)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CircadianAnalogClock(size: 170),
            const SizedBox(width: 12),
            Expanded(
              child: _buildHighYieldAlertsCard(isDark, nearestDeadline),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // 3. Urgent Sprint Alert Banner
        if (isUrgentDeadline && nearestDeadline != null) ...[
          _buildUrgentDeadlineBanner(nearestDeadline, isDark),
          const SizedBox(height: 14),
        ] else ...[
          _buildDefaultUrgentSprintCard(isDark),
          const SizedBox(height: 14),
        ],

        // 4. Night Micro-Review Card with Concentric Rings & Audio Waveform Player
        _buildNightMicroReviewCard(currentEnergy, isDark),
        const SizedBox(height: 16),

        // 5. Quick Mood & Energy Input
        _buildQuickMoodAndEnergyCard(currentMood, currentEnergy, isDark),
        const SizedBox(height: 16),

        // 6. Phase 2 Quick-Launch Suite
        _buildInteractiveQuickActions(isDark),
        const SizedBox(height: 16),

        // 7. 100% Zero-Surveillance Privacy Shield Card
        _buildPrivacyShieldCard(isDark),
        const SizedBox(height: 16),

        // 8. Context Engine Banner
        if (contextState != null) ...[
          ContextBannerCard(
            contextState: contextState,
            onRefresh: () => contextProvider.refreshContext(),
          ),
          const SizedBox(height: 16),
        ],

        // 9. Recommended Modules Carousel
        _buildRecommendedModulesSection(learningProvider, modules),
        const SizedBox(height: 24),

        // 10. Deadlines Tracker
        const DeadlineCountdownWidget(),
        const SizedBox(height: 36),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 1. GREETING CARD
  // ---------------------------------------------------------------------------
  Widget _buildGreetingCard(UserProfile? user, bool isDark) {
    final displayName = (user?.fullName.isNotEmpty == true) ? user!.fullName : 'faiza';
    final now = DateTime.now();
    final timeStr = DateTimeUtils.formatTime(now);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF131926),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF243247), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getCircadianGreeting(displayName),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.4,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                const Text(
                  'Night Micro-Review',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
          ),
          // Time badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFF0F1724),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.amberGlow.withValues(alpha: 0.4)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.wb_sunny_outlined, size: 13, color: AppColors.amberGlow),
                const SizedBox(width: 5),
                Text(
                  timeStr,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppColors.amberGlow,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 2. URGENT SPRINT ALERT CARDS
  // ---------------------------------------------------------------------------
  Widget _buildDefaultUrgentSprintCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.coralRed.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.coralRed.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.coralRed.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.notifications_active, color: AppColors.coralRed, size: 20),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'HIGH-YIELD SPRINT ACTIVATED',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: AppColors.coralRed,
                    letterSpacing: 0.5,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Final Exam prep (2h remaining)',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white),
                ),
              ],
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.coralRed,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: const Size(0, 36),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              context.read<AppNavigationProvider>().navigateToTab(AppTab.learningQueue);
            },
            child: const Text('Sprint Now', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  Widget _buildUrgentDeadlineBanner(TaskDeadline deadline, bool isDark) {
    final remaining = DateTimeUtils.formatRemainingTime(deadline.dueDate);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.coralRed.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.coralRed.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.coralRed.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.notification_important, color: AppColors.coralRed, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'HIGH-YIELD SPRINT ACTIVATED',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: AppColors.coralRed,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${deadline.title} ($remaining)',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white),
                ),
              ],
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.coralRed,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: const Size(0, 36),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              context.read<AppNavigationProvider>().navigateToTab(AppTab.learningQueue);
            },
            child: const Text('Sprint Now', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 3. ZERO-SURVEILLANCE PRIVACY SHIELD CARD
  // ---------------------------------------------------------------------------
  Widget _buildPrivacyShieldCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.privacyShield.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.privacyShield.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.privacyShield.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.verified_user_rounded, color: AppColors.electricMint, size: 20),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '100% On-Device & Zero Surveillance',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.electricMint,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'All models running locally via Hive Vault & local embeddings',
                  style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8), height: 1.3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 4. QUICK MOOD & ENERGY INPUT CARD
  // ---------------------------------------------------------------------------
  Widget _buildQuickMoodAndEnergyCard(
    EmotionalState currentMood,
    int currentEnergy,
    bool isDark,
  ) {
    final moods = [
      (state: EmotionalState.energized, label: 'Energized', icon: '⚡'),
      (state: EmotionalState.calm, label: 'Calm', icon: '🧘'),
      (state: EmotionalState.focused, label: 'Deep Flow', icon: '🎯'),
      (state: EmotionalState.overwhelmed, label: 'Overwhelmed', icon: '🏆'),
    ];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF131926),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF243247), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Quick Mood & Energy Input',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Adjust in real-time to adapt curriculum delivery',
                    style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                  ),
                ],
              ),
              InkWell(
                onTap: () => DeepCheckInScreen.navigate(context),
                borderRadius: BorderRadius.circular(8),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Deep Check-In',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.neonPurple,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(Icons.arrow_forward_rounded, size: 14, color: AppColors.neonPurple),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 4 Mood Chips Row
          Row(
            children: moods.map((m) {
              final isSelected = currentMood == m.state;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () async {
                        await context.read<EqReflectionProvider>().recordCheckIn(
                              emotionalState: m.state,
                              energyLevel: currentEnergy,
                            );
                        _triggerAdaptiveSync();
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.neonPurple.withValues(alpha: 0.18)
                              : const Color(0xFF0F1724),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.neonPurple
                                : const Color(0xFF243247),
                            width: isSelected ? 1.5 : 1.0,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: AppColors.neonPurple.withValues(alpha: 0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        child: Column(
                          children: [
                            Text(m.icon, style: const TextStyle(fontSize: 16)),
                            const SizedBox(height: 4),
                            Text(
                              m.label,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                color: isSelected ? Colors.white : const Color(0xFF94A3B8),
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),

          // Energy Level Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.bolt_rounded, size: 18, color: AppColors.neonCyan),
                  const SizedBox(width: 6),
                  const Text(
                    'Energy Level',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.neonCyan.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.neonCyan.withValues(alpha: 0.4)),
                    ),
                    child: Text(
                      '$currentEnergy / 10',
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.neonCyan,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                _getEnergyDescriptor(currentEnergy),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF94A3B8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Interactive Energy Slider
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppColors.neonCyan,
              inactiveTrackColor: const Color(0xFF243247),
              thumbColor: AppColors.neonCyan,
              overlayColor: AppColors.neonCyan.withValues(alpha: 0.2),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 9),
              trackHeight: 4,
            ),
            child: Slider(
              value: currentEnergy.toDouble(),
              min: 1,
              max: 10,
              divisions: 9,
              onChanged: (val) async {
                await context.read<EqReflectionProvider>().recordCheckIn(
                      emotionalState: currentMood,
                      energyLevel: val.round(),
                    );
                _triggerAdaptiveSync();
              },
            ),
          ),
          const SizedBox(height: 4),

          // Dynamic Tip Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF0F1724),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF1E293B)),
            ),
            child: Text(
              _getEnergyTip(currentEnergy),
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF94A3B8),
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 5. PHASE 2 QUICK-LAUNCH SUITE
  // ---------------------------------------------------------------------------
  Widget _buildInteractiveQuickActions(bool isDark) {
    final actions = [
      (
        icon: Icons.smart_toy_outlined,
        color: AppColors.neonPurple,
        title: 'Local AI',
        subtitle: 'Offline RAG',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => const AiAssistantScreen()),
        ),
      ),
      (
        icon: Icons.timer_outlined,
        color: AppColors.neonCyan,
        title: 'Focus Timer',
        subtitle: 'Pomodoro',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => const FocusPomodoroScreen()),
        ),
      ),
      (
        icon: Icons.insights_rounded,
        color: AppColors.amberGlow,
        title: 'Streaks',
        subtitle: 'Analytics',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => const AnalyticsStreakScreen()),
        ),
      ),
      (
        icon: Icons.auto_awesome_outlined,
        color: AppColors.calmingTeal,
        title: 'Summarize',
        subtitle: '3-Min Bites',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => const SmartSummarizerScreen()),
        ),
      ),
    ];

    return Row(
      children: actions.map((act) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: act.onTap,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF131926),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: act.color.withValues(alpha: 0.35),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: act.color.withValues(alpha: 0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: act.color.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(act.icon, color: act.color, size: 20),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        act.title,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        act.subtitle,
                        style: const TextStyle(
                          fontSize: 10,
                          color: Color(0xFF94A3B8),
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // ---------------------------------------------------------------------------
  // 6. RECOMMENDED MODULES SECTION
  // ---------------------------------------------------------------------------
  Widget _buildRecommendedModulesSection(
    AdaptiveLearningProvider learningProvider,
    List<LearningModule> modules,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Adapted Recommendations',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Curated to match current mood and circadian load',
                  style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                ),
              ],
            ),
            TextButton(
              onPressed: () {
                context.read<AppNavigationProvider>().navigateToTab(AppTab.learningQueue);
              },
              child: const Text('View Queue →', style: TextStyle(color: AppColors.neonPurple)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (learningProvider.isLoading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(28),
              child: CircularProgressIndicator(),
            ),
          )
        else
          RecommendedModulesCarousel(modules: modules),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 7. HIGH-YIELD ALERTS CARD (Top Right Image 1 Style)
  // ---------------------------------------------------------------------------
  Widget _buildHighYieldAlertsCard(bool isDark, TaskDeadline? nearestDeadline) {
    final now = DateTime.now();
    final timeStr = DateTimeUtils.formatTime(now);

    return Container(
      height: 195,
      padding: const EdgeInsets.all(14),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Top Time Pill
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F1724),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.amberGlow.withValues(alpha: 0.4)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.wb_sunny_outlined, size: 12, color: AppColors.amberGlow),
                    const SizedBox(width: 4),
                    Text(
                      timeStr,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: AppColors.amberGlow,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.info_outline_rounded, size: 15, color: Color(0xFF64748B)),
            ],
          ),

          // Title
          const Text(
            'High-Yield Sprint',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),

          // Red Warning Box
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.coralRed.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.coralRed.withValues(alpha: 0.4)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.warning_amber_rounded, size: 13, color: AppColors.coralRed),
                SizedBox(width: 4),
                Flexible(
                  child: Text(
                    'RISK ALERT Micro-data left',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: AppColors.coralRed,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),

          // Sprint Now Action Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.coralRed,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                minimumSize: const Size(0, 32),
              ),
              onPressed: () {
                context.read<AppNavigationProvider>().navigateToTab(AppTab.learningQueue);
              },
              child: const Text('Sprint Now', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
            ),
          ),

          // Footer Minutes Pill
          const Row(
            children: [
              Icon(Icons.groups_outlined, size: 13, color: Color(0xFF94A3B8)),
              SizedBox(width: 5),
              Text(
                '130 Minutes',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF94A3B8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 8. NIGHT MICRO-REVIEW CARD (With Concentric Rings & Waveform Player)
  // ---------------------------------------------------------------------------
  Widget _buildNightMicroReviewCard(int currentEnergy, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(18),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Night Micro-Review',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Low cognitive load • Passive audio recall mode',
                    style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.electricMint.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.electricMint.withValues(alpha: 0.4)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(radius: 3, backgroundColor: AppColors.electricMint),
                    SizedBox(width: 5),
                    Text(
                      'ONLINE',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: AppColors.electricMint,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Rings + AI Context Recommendation Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Concentric Activity Rings
              CircadianConcentricRings(
                size: 110,
                energyProgress: (currentEnergy / 10.0).clamp(0.1, 1.0),
                completionProgress: 0.70,
                retentionProgress: 0.92,
              ),
              const SizedBox(width: 16),

              // Recommendation & Sprint badge
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'AI Context Recommendation:',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppColors.neonCyan,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Late hours detected. Optimal for light recall and audio micro-bites instead of heavy synthesis.',
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFFCBD5E1),
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.neonPurple.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.neonPurple.withValues(alpha: 0.4)),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.timer_outlined, size: 12, color: AppColors.neonPurple),
                          SizedBox(width: 4),
                          Text(
                            'High-Yield Sprint 25m',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: AppColors.neonPurple,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Audio Waveform Equalizer Player
          const AudioWaveformPlayer(),
        ],
      ),
    );
  }
}
