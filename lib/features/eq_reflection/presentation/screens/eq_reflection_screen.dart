import 'package:adapt_iq/core/constants/app_colors.dart';
import 'package:adapt_iq/core/utils/date_time_utils.dart';
import 'package:adapt_iq/features/adaptive_learning/presentation/providers/adaptive_learning_provider.dart';
import 'package:adapt_iq/features/context_engine/presentation/providers/context_engine_provider.dart';
import 'package:adapt_iq/features/eq_reflection/domain/entities/cognitive_energy_level.dart';
import 'package:adapt_iq/features/eq_reflection/domain/entities/emotional_state.dart';
import 'package:adapt_iq/features/eq_reflection/presentation/providers/eq_reflection_provider.dart';
import 'package:adapt_iq/features/eq_reflection/presentation/screens/deep_check_in_screen.dart';
import 'package:adapt_iq/features/eq_reflection/presentation/widgets/camera_free_privacy_badge.dart';
import 'package:adapt_iq/features/eq_reflection/presentation/widgets/energy_slider_widget.dart';
import 'package:adapt_iq/features/eq_reflection/presentation/widgets/mood_selector_bar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class EqReflectionScreen extends StatefulWidget {
  const EqReflectionScreen({super.key});

  @override
  State<EqReflectionScreen> createState() => _EqReflectionScreenState();
}

class _EqReflectionScreenState extends State<EqReflectionScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  EmotionalState _selectedMood = EmotionalState.calm;
  int _energyLevel = 6;
  int _stressLevel = 2;
  final Set<String> _selectedTags = {'Deep Work'};
  final TextEditingController _noteController = TextEditingController();

  final List<String> _availableTags = [
    'Deep Work',
    'Exam Soon',
    'Coffee Boost',
    'Sleep Deprived',
    'Post Workout',
    'Distracted',
    'Flow State',
  ];

  @override
  void initState() {
    super.initState();
    final latest = context.read<EqReflectionProvider>().latestReflection;
    if (latest != null) {
      _selectedMood = latest.emotionalState;
      _energyLevel = latest.energyLevel;
      _stressLevel = latest.stressLevel;
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submitReflection() async {
    final note = _noteController.text.trim();
    await context.read<EqReflectionProvider>().recordCheckIn(
          emotionalState: _selectedMood,
          energyLevel: _energyLevel,
          stressLevel: _stressLevel,
          tags: _selectedTags.toList(),
          note: note.isEmpty ? null : note,
        );

    // Sync adaptive curriculum with the new EQ state
    if (mounted) {
      final contextState = context.read<ContextEngineProvider>().contextState;
      final latestEq = context.read<EqReflectionProvider>().latestReflection;
      if (contextState != null) {
        context.read<AdaptiveLearningProvider>().adaptCurriculum(
              contextState: contextState,
              eqEntry: latestEq,
            );
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text('Logged ${_selectedMood.label} (Energy: $_energyLevel/10) to local Hive box.'),
            ],
          ),
          backgroundColor: AppColors.privacyShield,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final eqProvider = context.watch<EqReflectionProvider>();
    final history = eqProvider.history;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Privacy Shield Banner
          const CameraFreePrivacyBadge(),
          const SizedBox(height: 16),

          // Check-in Form Card
          Container(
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
                      'Log Your Emotional State',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                    ),
                    TextButton.icon(
                      onPressed: () => DeepCheckInScreen.navigate(context),
                      icon: const Icon(Icons.fullscreen, size: 16),
                      label: const Text('Detailed View'),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'AdaptIQ calibrates your study duration and difficulty based on your self-report.',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                  ),
                ),
                const SizedBox(height: 16),

                // Mood selector
                const Text(
                  'Current Mood',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                MoodSelectorBar(
                  selectedState: _selectedMood,
                  onSelect: (mood) => setState(() => _selectedMood = mood),
                ),
                const SizedBox(height: 18),

                // Energy level slider
                EnergySliderWidget(
                  energyLevel: _energyLevel,
                  onChanged: (val) => setState(() => _energyLevel = val),
                ),
                const SizedBox(height: 18),

                // Stress level
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Perceived Stress Level (1-5)',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      'Level $_stressLevel',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                Slider(
                  value: _stressLevel.toDouble(),
                  min: 1,
                  max: 5,
                  divisions: 4,
                  activeColor: AppColors.moodAnxious,
                  onChanged: (val) => setState(() => _stressLevel = val.round()),
                ),
                const SizedBox(height: 14),

                // Tags
                const Text(
                  'Contextual Tags (Optional)',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _availableTags.map((tag) {
                    final isSelected = _selectedTags.contains(tag);
                    return FilterChip(
                      label: Text(tag),
                      selected: isSelected,
                      selectedColor: AppColors.primary.withValues(alpha: 0.15),
                      checkmarkColor: AppColors.primary,
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedTags.add(tag);
                          } else {
                            _selectedTags.remove(tag);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),

                // Note
                TextField(
                  controller: _noteController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: 'Add an optional note (stored encrypted locally in Hive)...',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                ),
                const SizedBox(height: 18),

                // Submit button
                ElevatedButton(
                  onPressed: _submitReflection,
                  child: const Text('Save Reflection (Zero-Cloud)'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // History Section Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Reflection Log',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              Text(
                '${history.length} logged',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // History List
          if (history.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurfaceVariant : Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Center(
                child: Text('No previous entries found in local storage.'),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: history.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final entry = history[index];
                final energyInfo = CognitiveEnergyLevel(entry.energyLevel);

                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurfaceVariant : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(entry.emotionalState.emoji, style: const TextStyle(fontSize: 24)),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.emotionalState.label,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: entry.emotionalState.color,
                                ),
                              ),
                              Text(
                                DateTimeUtils.formatDateTime(entry.timestamp),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: energyInfo.indicatorColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Energy: ${entry.energyLevel}/10',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: energyInfo.indicatorColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (entry.personalNote != null && entry.personalNote!.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(
                          '"${entry.personalNote}"',
                          style: TextStyle(
                            fontStyle: FontStyle.italic,
                            fontSize: 13,
                            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                          ),
                        ),
                      ],
                      if (entry.tags.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 6,
                          children: entry.tags.map((tag) {
                            return Chip(
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              label: Text('#$tag', style: const TextStyle(fontSize: 11)),
                            );
                          }).toList(),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
