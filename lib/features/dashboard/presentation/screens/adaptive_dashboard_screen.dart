import 'package:adapt_iq/core/constants/app_colors.dart';
import 'package:adapt_iq/core/constants/app_constants.dart';
import 'package:adapt_iq/core/storage/local_storage_interface.dart';
import 'package:adapt_iq/features/adaptive_learning/presentation/providers/adaptive_learning_provider.dart';
import 'package:adapt_iq/features/adaptive_learning/presentation/widgets/adaptive_module_card.dart';
import 'package:adapt_iq/features/adaptive_learning/presentation/widgets/adaptive_recommendation_header.dart';
import 'package:adapt_iq/features/context_engine/presentation/providers/context_engine_provider.dart';
import 'package:adapt_iq/features/context_engine/presentation/widgets/context_banner_card.dart';
import 'package:adapt_iq/features/context_engine/presentation/widgets/deadline_countdown_widget.dart';
import 'package:adapt_iq/features/dashboard/presentation/screens/eq_history_screen.dart';
import 'package:adapt_iq/features/privacy_audit/presentation/screens/privacy_audit_screen.dart';
import 'package:adapt_iq/features/eq_reflection/domain/entities/emotional_state.dart';
import 'package:adapt_iq/features/eq_reflection/domain/entities/eq_reflection_entry.dart';
import 'package:adapt_iq/features/eq_reflection/presentation/providers/eq_reflection_provider.dart';
import 'package:adapt_iq/features/eq_reflection/presentation/widgets/camera_free_privacy_badge.dart';
import 'package:adapt_iq/features/eq_reflection/presentation/widgets/reflection_modal_sheet.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AdaptiveDashboardScreen extends StatefulWidget {
  final ILocalStorageService storageService;
  final VoidCallback onToggleTheme;
  final bool isDarkMode;

  const AdaptiveDashboardScreen({
    super.key,
    required this.storageService,
    required this.onToggleTheme,
    required this.isDarkMode,
  });

  @override
  State<AdaptiveDashboardScreen> createState() => _AdaptiveDashboardScreenState();
}

class _AdaptiveDashboardScreenState extends State<AdaptiveDashboardScreen> {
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

  @override
  Widget build(BuildContext context) {
    final contextProvider = context.watch<ContextEngineProvider>();
    final eqProvider = context.watch<EqReflectionProvider>();
    final learningProvider = context.watch<AdaptiveLearningProvider>();

    final contextState = contextProvider.contextState;
    final latestEq = eqProvider.latestReflection;
    final profile = learningProvider.adaptationProfile;
    final modules = learningProvider.recommendedModules;

    // Listen to changes to keep curriculum adapted
    if (contextState != null && profile == null && !learningProvider.isLoading) {
      _triggerAdaptiveSync();
    }

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              AppConstants.appName,
              style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: -0.5),
            ),
            Text(
              AppConstants.appSubtitle,
              style: TextStyle(
                fontSize: 11,
                color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(widget.isDarkMode ? Icons.light_mode : Icons.dark_mode_outlined),
            tooltip: 'Toggle Theme',
            onPressed: widget.onToggleTheme,
          ),
          IconButton(
            icon: const Icon(Icons.history_rounded),
            tooltip: 'EQ History',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const EqHistoryScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.shield_outlined, color: AppColors.privacyShield),
            tooltip: 'Privacy Audit',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => PrivacyAuditScreen(storageService: widget.storageService),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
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
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Privacy-First Statement Banner
              const CameraFreePrivacyBadge(),
              const SizedBox(height: 16),

              // 2. Context Engine Banner (Time, Connectivity, Deadlines)
              if (contextState != null)
                ContextBannerCard(
                  contextState: contextState,
                  onRefresh: () => contextProvider.refreshContext(),
                ),
              const SizedBox(height: 16),

              // 3. EQ Status & Quick Check-in Card
              _buildEqStatusCard(latestEq, isDark),
              const SizedBox(height: 18),

              // 4. Adaptive Curriculum Header & Recommendations
              if (profile != null) ...[
                AdaptiveRecommendationHeader(profile: profile),
                const SizedBox(height: 16),
              ],

              // Section Title for Adapted Modules
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Adapted Learning Queue',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  TextButton.icon(
                    onPressed: () => _triggerAdaptiveSync(),
                    icon: const Icon(Icons.refresh, size: 16),
                    label: const Text('Re-score'),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Modules List
              if (learningProvider.isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (modules.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurfaceVariant : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(
                    child: Text('No matching modules found in local vault.'),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: modules.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    return AdaptiveModuleCard(
                      module: modules[index],
                      isTopPick: index == 0,
                    );
                  },
                ),

              const SizedBox(height: 20),

              // 5. Active Deadlines Countdown
              const DeadlineCountdownWidget(),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.mood),
        label: const Text('EQ Check-In'),
        onPressed: () async {
          await ReflectionModalSheet.show(context);
          _triggerAdaptiveSync();
        },
      ),
    );
  }

  Widget _buildEqStatusCard(EqReflectionEntry? latestEq, bool isDark) {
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
              const Text(
                'Self-Reported Emotional State',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              TextButton(
                onPressed: () async {
                  await ReflectionModalSheet.show(context);
                  _triggerAdaptiveSync();
                },
                child: const Text('Deep Check-In'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (latestEq != null) ...[
            Row(
              children: [
                Text(latestEq.emotionalState.emoji, style: const TextStyle(fontSize: 32)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        latestEq.emotionalState.label,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: latestEq.emotionalState.color,
                        ),
                      ),
                      Text(
                        'Energy Battery: ${latestEq.energyLevel}/10 • Stress Level: ${latestEq.stressLevel}/5',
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
          ] else ...[
            const Text(
              'No calibration recorded for this session. Tap below to log how you feel.',
              style: TextStyle(fontSize: 13),
            ),
          ],
          const SizedBox(height: 14),

          // Quick 1-tap mood selector
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: EmotionalState.values.map((state) {
                final isSelected = latestEq?.emotionalState == state;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ActionChip(
                    avatar: Text(state.emoji),
                    label: Text(state.label),
                    backgroundColor: isSelected
                        ? state.color.withValues(alpha: 0.2)
                        : (isDark ? AppColors.darkSurface : AppColors.lightSurfaceVariant),
                    side: BorderSide(
                      color: isSelected ? state.color : Colors.transparent,
                      width: 1.5,
                    ),
                    onPressed: () async {
                      await context.read<EqReflectionProvider>().recordCheckIn(
                            emotionalState: state,
                            energyLevel: state == EmotionalState.energized
                                ? 8
                                : state == EmotionalState.fatigued
                                    ? 2
                                    : 5,
                          );
                      _triggerAdaptiveSync();
                    },
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
