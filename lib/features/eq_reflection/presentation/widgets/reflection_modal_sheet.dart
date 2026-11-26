import 'package:adapt_iq/core/constants/app_colors.dart';
import 'package:adapt_iq/features/eq_reflection/domain/entities/emotional_state.dart';
import 'package:adapt_iq/features/eq_reflection/presentation/providers/eq_reflection_provider.dart';
import 'package:adapt_iq/features/eq_reflection/presentation/widgets/camera_free_privacy_badge.dart';
import 'package:adapt_iq/features/eq_reflection/presentation/widgets/energy_slider_widget.dart';
import 'package:adapt_iq/features/eq_reflection/presentation/widgets/mood_selector_bar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ReflectionModalSheet extends StatefulWidget {
  const ReflectionModalSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const ReflectionModalSheet(),
    );
  }

  @override
  State<ReflectionModalSheet> createState() => _ReflectionModalSheetState();
}

class _ReflectionModalSheetState extends State<ReflectionModalSheet> {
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(
        top: 16,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Title & Privacy Indicator
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'EQ Mind Check-In',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                CameraFreePrivacyBadge(compact: true),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'How are you feeling right now? AdaptIQ tailors your session difficulty & format.',
              style: TextStyle(
                fontSize: 13,
                color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
              ),
            ),
            const SizedBox(height: 18),

            // Mood Selector
            const Text(
              'Select Current Emotional State',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            MoodSelectorBar(
              selectedState: _selectedMood,
              onSelect: (mood) => setState(() => _selectedMood = mood),
            ),
            const SizedBox(height: 20),

            // Energy Slider
            EnergySliderWidget(
              energyLevel: _energyLevel,
              onChanged: (val) => setState(() => _energyLevel = val),
            ),
            const SizedBox(height: 20),

            // Stress Level (1 to 5)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Perceived Stress Level (1-5)',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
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

            // Context Tags
            const Text(
              'Contextual Tags (Optional)',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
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
            const SizedBox(height: 18),

            // Personal note field
            TextField(
              controller: _noteController,
              maxLines: 2,
              decoration: InputDecoration(
                hintText: 'Add an optional note (stored encrypted locally)...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
            ),
            const SizedBox(height: 22),

            // Submit Button
            ElevatedButton(
              onPressed: () async {
                await context.read<EqReflectionProvider>().recordCheckIn(
                      emotionalState: _selectedMood,
                      energyLevel: _energyLevel,
                      stressLevel: _stressLevel,
                      tags: _selectedTags.toList(),
                      note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
                    );
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          const Icon(Icons.check_circle, color: Colors.white, size: 20),
                          const SizedBox(width: 8),
                          Text('Logged ${_selectedMood.label} locally. Curriculum adapted!'),
                        ],
                      ),
                      backgroundColor: AppColors.privacyShield,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
              child: const Text('Save Reflection (Zero-Cloud)'),
            ),
          ],
        ),
      ),
    );
  }
}
