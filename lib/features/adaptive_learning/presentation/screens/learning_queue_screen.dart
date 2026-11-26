import 'package:adapt_iq/core/constants/app_colors.dart';
import 'package:adapt_iq/features/adaptive_learning/domain/entities/learning_module.dart';
import 'package:adapt_iq/features/adaptive_learning/presentation/providers/adaptive_learning_provider.dart';
import 'package:adapt_iq/features/adaptive_learning/presentation/widgets/adaptive_module_card.dart';
import 'package:adapt_iq/features/adaptive_learning/presentation/widgets/adaptive_recommendation_header.dart';
import 'package:adapt_iq/features/context_engine/presentation/providers/context_engine_provider.dart';
import 'package:adapt_iq/features/eq_reflection/presentation/providers/eq_reflection_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

enum QueueFilter { all, deepArchitecture, microBites, flashcards, completed }

class LearningQueueScreen extends StatefulWidget {
  const LearningQueueScreen({super.key});

  @override
  State<LearningQueueScreen> createState() => _LearningQueueScreenState();
}

class _LearningQueueScreenState extends State<LearningQueueScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  QueueFilter _selectedFilter = QueueFilter.all;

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
    super.build(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final learningProvider = context.watch<AdaptiveLearningProvider>();
    final profile = learningProvider.adaptationProfile;
    final allModules = learningProvider.recommendedModules;

    final filteredModules = allModules.where((m) {
      switch (_selectedFilter) {
        case QueueFilter.all:
          return true;
        case QueueFilter.deepArchitecture:
          return m.format == ContentFormat.deepArchitecture;
        case QueueFilter.microBites:
          return m.format == ContentFormat.microSummary;
        case QueueFilter.flashcards:
          return m.format == ContentFormat.flashcards;
        case QueueFilter.completed:
          return m.isCompleted;
      }
    }).toList();

    return RefreshIndicator(
      onRefresh: () async {
        _triggerAdaptiveSync();
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Dynamic Adaptation Profile Header
            if (profile != null) ...[
              AdaptiveRecommendationHeader(profile: profile),
              const SizedBox(height: 16),
            ],

            // Filter Chips Bar
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  _buildFilterChip('All Queue', QueueFilter.all),
                  const SizedBox(width: 8),
                  _buildFilterChip('Deep Focus (40m)', QueueFilter.deepArchitecture),
                  const SizedBox(width: 8),
                  _buildFilterChip('Micro-Bites (3m)', QueueFilter.microBites),
                  const SizedBox(width: 8),
                  _buildFilterChip('Recall Flashcards', QueueFilter.flashcards),
                  const SizedBox(width: 8),
                  _buildFilterChip('Completed', QueueFilter.completed),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Queue Title and Re-score action
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${filteredModules.length} Modules in Local Queue',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                TextButton.icon(
                  onPressed: _triggerAdaptiveSync,
                  icon: const Icon(Icons.tune, size: 16),
                  label: const Text('Re-Score'),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Modules
            if (learningProvider.isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (filteredModules.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurfaceVariant : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                  ),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.inbox_outlined, size: 40, color: AppColors.primaryLight),
                    const SizedBox(height: 12),
                    const Text(
                      'No modules match the selected filter.',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    TextButton(
                      onPressed: () => setState(() => _selectedFilter = QueueFilter.all),
                      child: const Text('Reset Filter'),
                    ),
                  ],
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filteredModules.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  return AdaptiveModuleCard(
                    module: filteredModules[index],
                    isTopPick: index == 0 && _selectedFilter == QueueFilter.all,
                  );
                },
              ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, QueueFilter filter) {
    final isSelected = _selectedFilter == filter;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) {
        setState(() => _selectedFilter = filter);
      },
    );
  }
}
