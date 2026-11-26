import 'package:adapt_iq/core/constants/app_colors.dart';
import 'package:adapt_iq/core/constants/app_constants.dart';
import 'package:adapt_iq/core/di/injection_container.dart';
import 'package:adapt_iq/core/utils/date_time_utils.dart';
import 'package:adapt_iq/features/adaptive_learning/presentation/providers/adaptive_learning_provider.dart';
import 'package:adapt_iq/features/adaptive_learning/presentation/widgets/recommended_modules_carousel.dart';
import 'package:adapt_iq/features/auth/presentation/providers/auth_provider.dart';
import 'package:adapt_iq/features/context_engine/domain/entities/context_state.dart';
import 'package:adapt_iq/features/context_engine/domain/entities/task_deadline.dart';
import 'package:adapt_iq/features/context_engine/presentation/providers/context_engine_provider.dart';
import 'package:adapt_iq/features/context_engine/presentation/widgets/context_banner_card.dart';
import 'package:adapt_iq/features/context_engine/presentation/widgets/deadline_countdown_widget.dart';
import 'package:adapt_iq/features/eq_reflection/domain/entities/emotional_state.dart';
import 'package:adapt_iq/features/eq_reflection/domain/entities/eq_reflection_entry.dart';
import 'package:adapt_iq/features/eq_reflection/presentation/providers/eq_reflection_provider.dart';
import 'package:adapt_iq/features/eq_reflection/presentation/screens/deep_check_in_screen.dart';
import 'package:adapt_iq/features/eq_reflection/presentation/widgets/camera_free_privacy_badge.dart';
import 'package:adapt_iq/features/eq_reflection/presentation/widgets/energy_slider_widget.dart';
import 'package:adapt_iq/features/eq_reflection/presentation/widgets/mood_selector_bar.dart';
import 'package:adapt_iq/screens/ai_assistant_screen.dart';
import 'package:adapt_iq/screens/analytics_streak_screen.dart';
import 'package:adapt_iq/screens/deadline_manager_screen.dart';
import 'package:adapt_iq/screens/focus_pomodoro_screen.dart';
import 'package:adapt_iq/screens/home_screen.dart';
import 'package:adapt_iq/screens/module_detail_screen.dart';
import 'package:adapt_iq/screens/privacy_audit_screen.dart';
import 'package:adapt_iq/screens/smart_summarizer_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Screen 4: Dashboard Page (Main Hub) (`dashboard_screen.dart`)
/// • Login/Signup ke baad aane wala main central learning hub.
/// • Context Header: Waqt ke hisaab se automatic greeting (e.g. Morning Focus Window).
/// • Mood & Energy Selector: MoodSelectorBar aur EnergySliderWidget (1–10 score).
/// • Recommended Modules: Mood & Energy score ke mutabiq dynamic 3-min micro-bites vs 45-min deep architecture cards.
/// • Offline Banner: Disconnected hone par Offline Vault Mode dikhana.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentNavIndex = 0;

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

  Color _getCircadianAccentColor(TimeOfDayPeriod period) {
    switch (period) {
      case TimeOfDayPeriod.morningFocus:
        return AppColors.neonCyan; // #00F0FF
      case TimeOfDayPeriod.middayMomentum:
        return AppColors.neonPurple; // #A855F7
      case TimeOfDayPeriod.eveningReview:
        return AppColors.amberGlow; // #F59E0B
      case TimeOfDayPeriod.nightRestorative:
        return AppColors.calmingTeal; // #10B981
    }
  }

  String _getCircadianGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) {
      return 'Good morning, Architect';
    } else if (hour >= 12 && hour < 17) {
      return 'Good afternoon, Architect';
    } else if (hour >= 17 && hour < 22) {
      return 'Good evening, Architect';
    } else {
      return 'Late hours review, Architect';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final contextProvider = context.watch<ContextEngineProvider>();
    final eqProvider = context.watch<EqReflectionProvider>();
    final learningProvider = context.watch<AdaptiveLearningProvider>();
    final authProvider = context.watch<AuthProvider>();

    final contextState = contextProvider.contextState;
    final latestEq = eqProvider.latestReflection;
    final modules = learningProvider.recommendedModules;
    final nearestDeadline = contextState?.nearestDeadline;
    final isUrgentDeadline = nearestDeadline?.isDueWithin24Hours ?? false;

    // Determine current period accent color
    final periodColor = contextState != null
        ? _getCircadianAccentColor(contextState.timePeriod)
        : AppColors.neonCyan;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 18,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: periodColor.withValues(alpha: 0.15),
              ),
              child: Icon(Icons.psychology, color: periodColor, size: 20),
            ),
            const SizedBox(width: 8),
            Text(
              AppConstants.appName,
              style: TextStyle(
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: periodColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: periodColor.withValues(alpha: 0.4)),
              ),
              child: Text(
                'MAIN HUB',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: periodColor,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
        actions: [
          // Live Network Status Indicator
          _buildNetworkBadge(contextProvider.isOnline),
          const SizedBox(width: 8),

          // Privacy Audit Screen Quick Access
          IconButton(
            icon: const Icon(Icons.shield_outlined, color: AppColors.electricMint),
            tooltip: 'Privacy & Storage Audit',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => PrivacyAuditScreen(
                    storageService: ServiceLocator.instance.storageService,
                  ),
                ),
              );
            },
          ),

          // Logout Action
          IconButton(
            icon: const Icon(Icons.logout_outlined, size: 20),
            tooltip: 'Logout',
            onPressed: () async {
              await authProvider.logout();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute<void>(
                    builder: (_) => const HomeScreen(),
                  ),
                  (route) => false,
                );
              }
            },
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await contextProvider.refreshContext();
          await eqProvider.refreshReflectionData();
          _triggerAdaptiveSync();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Context Header: Dynamic Greeting & Circadian Window
              _buildContextHeader(contextState, periodColor, isDark),
              const SizedBox(height: 12),

              // 2. Phase 2 Quick Action Tools (AI Assistant, Pomodoro, Streaks, Summarizer)
              _buildQuickActionCards(isDark),
              const SizedBox(height: 14),

              // 3. Offline Banner (Offline Vault Mode)
              if (contextState != null && !contextState.isOnline) ...[
                _buildOfflineVaultBanner(),
                const SizedBox(height: 14),
              ],

              // 3. Urgent High-Yield Sprint Banner (under 24 hours deadline)
              if (isUrgentDeadline && nearestDeadline != null) ...[
                _buildUrgentDeadlineBanner(nearestDeadline, isDark),
                const SizedBox(height: 14),
              ],

              // 4. Zero-Biometric Privacy Shield Notice
              const CameraFreePrivacyBadge(),
              const SizedBox(height: 16),

              // 5. Circadian Context Engine Banner
              if (contextState != null) ...[
                ContextBannerCard(
                  contextState: contextState,
                  onRefresh: () => contextProvider.refreshContext(),
                ),
                const SizedBox(height: 16),
              ],

              // 6. Mood & Energy Selector (MoodSelectorBar + EnergySliderWidget)
              _buildInlineCalibrationCard(context, latestEq, isDark),
              const SizedBox(height: 20),

              // 7. Recommended Modules Header & Dynamic Carousel
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Adapted Learning Modules',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                      ),
                      Text(
                        latestEq != null && latestEq.energyLevel <= 4
                            ? 'Low Energy: 3-min micro-bites prioritized'
                            : 'High Energy: 45-min deep architecture active',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: latestEq != null && latestEq.energyLevel <= 4
                              ? AppColors.calmingTeal
                              : AppColors.neonCyan,
                        ),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => const DeadlineManagerScreen(),
                        ),
                      );
                    },
                    child: const Text('Deadlines →'),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Dynamic Carousel of Modules
              if (learningProvider.isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(28),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (modules.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurfaceVariant : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(
                    child: Text('No adapted modules for this context window.'),
                  ),
                )
              else
                RecommendedModulesCarousel(
                  modules: modules,
                ),

              const SizedBox(height: 24),

              // 8. Upcoming Deadlines Tracker & Formula Sprint Access
              const DeadlineCountdownWidget(),
              const SizedBox(height: 36),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          border: Border(
            top: BorderSide(
              color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
              width: 1.0,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _currentNavIndex,
          onDestinationSelected: (index) {
            setState(() => _currentNavIndex = index);
            if (index == 1) {
              // Interactive Learning first module or queue
              if (modules.isNotEmpty) {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => ModuleDetailScreen(module: modules.first),
                  ),
                );
              }
            } else if (index == 2) {
              // Task & Deadline Manager
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const DeadlineManagerScreen(),
                ),
              );
            } else if (index == 3) {
              // Privacy & Audit Screen
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => PrivacyAuditScreen(
                    storageService: ServiceLocator.instance.storageService,
                  ),
                ),
              );
            }
          },
          elevation: 0,
          backgroundColor: Colors.transparent,
          indicatorColor: periodColor.withValues(alpha: 0.2),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'Hub',
            ),
            NavigationDestination(
              icon: Icon(Icons.auto_stories_outlined),
              selectedIcon: Icon(Icons.auto_stories),
              label: 'Learning',
            ),
            NavigationDestination(
              icon: Icon(Icons.timer_outlined),
              selectedIcon: Icon(Icons.timer),
              label: 'Deadlines',
            ),
            NavigationDestination(
              icon: Icon(Icons.shield_outlined),
              selectedIcon: Icon(Icons.shield),
              label: 'Privacy',
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: periodColor,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.mood),
        label: const Text(
          'Deep Check-In',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        onPressed: () => DeepCheckInScreen.navigate(context),
      ),
    );
  }

  Widget _buildNetworkBadge(bool isOnline) {
    final color = isOnline ? AppColors.onlineSuccess : AppColors.offlineWarning;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            isOnline ? 'Online' : 'Offline Mode',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContextHeader(
    ContextState? contextState,
    Color periodColor,
    bool isDark,
  ) {
    final title = contextState?.timePeriod.title ?? 'Morning Focus Window';
    final subtitle = contextState?.timePeriod.subtitle ??
        'Curriculum calibrated to circadian rhythm';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceVariant : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: periodColor.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getCircadianGreeting(),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                  ),
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const AnalyticsStreakScreen(),
                  ),
                ),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.amberGlow.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.amberGlow.withValues(alpha: 0.4)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('🔥', style: TextStyle(fontSize: 12)),
                      SizedBox(width: 4),
                      Text(
                        '5d Streak',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppColors.amberGlow,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: periodColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: periodColor.withValues(alpha: 0.4)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.wb_sunny_outlined, size: 13, color: periodColor),
                    const SizedBox(width: 5),
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: periodColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionCards(bool isDark) {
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
        subtitle: 'Energy Flow',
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
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: InkWell(
              onTap: act.onTap,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurfaceVariant : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: act.color.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: act.color.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(act.icon, color: act.color, size: 18),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      act.title,
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      act.subtitle,
                      style: TextStyle(
                        fontSize: 9,
                        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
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
        );
      }).toList(),
    );
  }

  Widget _buildOfflineVaultBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.offlineWarning.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.offlineWarning.withValues(alpha: 0.4)),
      ),
      child: const Row(
        children: [
          Icon(Icons.wifi_off, color: AppColors.offlineWarning, size: 20),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Offline Vault Mode Active',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.offlineWarning,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Zero internet detected. Serving cached modules entirely from local Hive storage.',
                  style: TextStyle(fontSize: 11, height: 1.3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUrgentDeadlineBanner(TaskDeadline deadline, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.coralRed.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.coralRed.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.alarm, color: AppColors.coralRed, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'HIGH-YIELD SPRINT TRIGGERED (<24h Deadline)',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: AppColors.coralRed,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${deadline.title} is due in ${DateTimeUtils.formatRemainingTime(deadline.dueDate)}. Switching curriculum to instant formula cheat-sheets.',
                  style: const TextStyle(fontSize: 11, height: 1.3),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.coralRed,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: const Size(0, 34),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const DeadlineManagerScreen(),
                ),
              );
            },
            child: const Text('Sprint Now', style: TextStyle(fontSize: 11)),
          ),
        ],
      ),
    );
  }

  Widget _buildInlineCalibrationCard(
    BuildContext context,
    EqReflectionEntry? latestEq,
    bool isDark,
  ) {
    final currentMood = latestEq?.emotionalState ?? EmotionalState.calm;
    final currentEnergy = latestEq?.energyLevel ?? 6;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceVariant : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
        ),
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
                    'Mood & Energy Selector',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    'Calibrate in real-time to adapt study intensity',
                    style: TextStyle(fontSize: 11, color: AppColors.primaryLight),
                  ),
                ],
              ),
              TextButton.icon(
                onPressed: () => DeepCheckInScreen.navigate(context),
                icon: const Icon(Icons.tune, size: 15),
                label: const Text('Deep Check-In'),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Mood Selector Bar
          MoodSelectorBar(
            selectedState: currentMood,
            onSelect: (mood) async {
              await context.read<EqReflectionProvider>().recordCheckIn(
                    emotionalState: mood,
                    energyLevel: currentEnergy,
                  );
              _triggerAdaptiveSync();
            },
          ),
          const SizedBox(height: 16),

          // Energy Slider Widget (1-10)
          EnergySliderWidget(
            energyLevel: currentEnergy,
            onChanged: (val) async {
              await context.read<EqReflectionProvider>().recordCheckIn(
                    emotionalState: currentMood,
                    energyLevel: val,
                  );
              _triggerAdaptiveSync();
            },
          ),
        ],
      ),
    );
  }
}
