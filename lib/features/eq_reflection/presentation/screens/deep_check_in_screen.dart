import 'package:adapt_iq/core/constants/app_colors.dart';
import 'package:adapt_iq/features/adaptive_learning/presentation/providers/adaptive_learning_provider.dart';
import 'package:adapt_iq/features/context_engine/presentation/providers/context_engine_provider.dart';
import 'package:adapt_iq/features/eq_reflection/domain/entities/emotional_state.dart';
import 'package:adapt_iq/features/eq_reflection/presentation/providers/eq_reflection_provider.dart';
import 'package:adapt_iq/features/eq_reflection/presentation/widgets/camera_free_privacy_badge.dart';
import 'package:adapt_iq/features/eq_reflection/presentation/widgets/energy_slider_widget.dart';
import 'package:adapt_iq/features/eq_reflection/presentation/widgets/mood_selector_bar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DeepCheckInScreen extends StatefulWidget {
  const DeepCheckInScreen({super.key});

  static Future<void> navigate(BuildContext context) {
    return Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => const DeepCheckInScreen(),
      ),
    );
  }

  @override
  State<DeepCheckInScreen> createState() => _DeepCheckInScreenState();
}

class _DeepCheckInScreenState extends State<DeepCheckInScreen> {
  EmotionalState _selectedMood = EmotionalState.calm;
  int _energyLevel = 6;
  int _stressLevel = 2;
  int _cognitiveFatigue = 2; // 1 to 5
  int _focusClarity = 4; // 1 to 5
  final Set<String> _selectedTags = {'Deep Work'};
  final TextEditingController _qualitativeNotesController = TextEditingController();

  final List<String> _availableTags = [
    'Deep Work',
    'Exam Soon',
    'Coffee Boost',
    'Sleep Deprived',
    'Post Workout',
    'Distracted',
    'Flow State',
    'Reading Sprint',
    'System Design',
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
    _qualitativeNotesController.dispose();
    super.dispose();
  }

  Future<void> _submitDeepCheckIn() async {
    final note = _qualitativeNotesController.text.trim();
    final fullNote = [
      if (note.isNotEmpty) note,
      'Fatigue: $_cognitiveFatigue/5 | Clarity: $_focusClarity/5',
    ].join(' • ');

    await context.read<EqReflectionProvider>().recordCheckIn(
          emotionalState: _selectedMood,
          energyLevel: _energyLevel,
          stressLevel: _stressLevel,
          tags: _selectedTags.toList(),
          note: fullNote,
        );

    if (mounted) {
      final contextState = context.read<ContextEngineProvider>().contextState;
      final latestEq = context.read<EqReflectionProvider>().latestReflection;
      if (contextState != null) {
        context.read<AdaptiveLearningProvider>().adaptCurriculum(
              contextState: contextState,
              eqEntry: latestEq,
            );
      }

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Text('Deep calibration saved locally. Learning queue adapted!'),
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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Deep Mind & EQ Calibration'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: CameraFreePrivacyBadge(compact: true),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ethical privacy guarantee callout
            const CameraFreePrivacyBadge(),
            const SizedBox(height: 20),

            // Step 1: Mood Selection
            _buildSectionHeader('1. Core Emotional State', 'Select how your mind feels right now'),
            const SizedBox(height: 10),
            MoodSelectorBar(
              selectedState: _selectedMood,
              onSelect: (mood) => setState(() => _selectedMood = mood),
            ),
            const SizedBox(height: 24),

            // Step 2: Cognitive Energy Battery (1 to 10)
            _buildSectionHeader('2. Cognitive Energy Reservoir', 'Your biological battery and alertness'),
            const SizedBox(height: 10),
            EnergySliderWidget(
              energyLevel: _energyLevel,
              onChanged: (val) => setState(() => _energyLevel = val),
            ),
            const SizedBox(height: 24),

            // Step 3: Multi-metric Sliders (Stress, Mental Fatigue, Focus Clarity)
            _buildSectionHeader('3. Cognitive Load Calibration', 'Fine-grained subjective mental workload'),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurfaceVariant : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                ),
              ),
              child: Column(
                children: [
                  // Stress slider
                  _buildMetricSlider(
                    title: 'Perceived Stress & Pressure',
                    subtitle: 'External deadline tension or anxiety',
                    value: _stressLevel,
                    min: 1,
                    max: 5,
                    activeColor: AppColors.moodAnxious,
                    onChanged: (val) => setState(() => _stressLevel = val),
                  ),
                  const Divider(height: 24),

                  // Cognitive Fatigue
                  _buildMetricSlider(
                    title: 'Mental Fatigue & Cognitive Strain',
                    subtitle: 'Mental resistance to absorbing new complex theorems',
                    value: _cognitiveFatigue,
                    min: 1,
                    max: 5,
                    activeColor: AppColors.moodFatigued,
                    onChanged: (val) => setState(() => _cognitiveFatigue = val),
                  ),
                  const Divider(height: 24),

                  // Focus Clarity
                  _buildMetricSlider(
                    title: 'Focus Clarity & Flow Zone',
                    subtitle: 'Ability to stay uninterrupted on deep architecture',
                    value: _focusClarity,
                    min: 1,
                    max: 5,
                    activeColor: AppColors.primary,
                    onChanged: (val) => setState(() => _focusClarity = val),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Step 4: Contextual Environment Triggers / Tags
            _buildSectionHeader('4. Environmental Catalysts', 'Tags that explain your current state'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _availableTags.map((tag) {
                final isSelected = _selectedTags.contains(tag);
                return FilterChip(
                  label: Text(tag),
                  selected: isSelected,
                  selectedColor: AppColors.primary.withValues(alpha: 0.18),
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
            const SizedBox(height: 24),

            // Step 5: Qualitative Notes
            _buildSectionHeader('5. Qualitative Self-Reflection', 'Optional personal thoughts (local encrypted only)'),
            const SizedBox(height: 10),
            TextField(
              controller: _qualitativeNotesController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'e.g., Finished two chapters of distributed consensus; feeling steady momentum but starting to feel slight eye strain.',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                contentPadding: const EdgeInsets.all(14),
              ),
            ),
            const SizedBox(height: 28),

            // Submit Button
            ElevatedButton.icon(
              onPressed: _submitDeepCheckIn,
              icon: const Icon(Icons.check_circle_outline, size: 20),
              label: Text('Save Deep Calibration & Adapt Learning (${_selectedMood.label})'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(54),
                backgroundColor: _selectedMood.color,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, String subtitle) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 12,
            color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildMetricSlider({
    required String title,
    required String subtitle,
    required int value,
    required int min,
    required int max,
    required Color activeColor,
    required ValueChanged<int> onChanged,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                  ),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: activeColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: activeColor.withValues(alpha: 0.3)),
              ),
              child: Text(
                '$value / $max',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: activeColor,
                ),
              ),
            ),
          ],
        ),
        Slider(
          value: value.toDouble(),
          min: min.toDouble(),
          max: max.toDouble(),
          divisions: max - min,
          activeColor: activeColor,
          onChanged: (val) => onChanged(val.round()),
        ),
      ],
    );
  }
}
