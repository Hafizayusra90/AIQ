import 'package:adapt_iq/core/constants/app_colors.dart';
import 'package:adapt_iq/features/adaptive_learning/presentation/providers/adaptive_learning_provider.dart';
import 'package:adapt_iq/features/context_engine/presentation/providers/context_engine_provider.dart';
import 'package:adapt_iq/features/eq_reflection/domain/entities/emotional_state.dart';
import 'package:adapt_iq/features/eq_reflection/presentation/providers/eq_reflection_provider.dart';
import 'package:adapt_iq/features/eq_reflection/presentation/widgets/energy_slider_widget.dart';
import 'package:adapt_iq/features/eq_reflection/presentation/widgets/mood_selector_bar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PostModuleReflectionDialog extends StatefulWidget {
  final String moduleTitle;

  const PostModuleReflectionDialog({super.key, required this.moduleTitle});

  static Future<void> show(BuildContext context, String moduleTitle) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => PostModuleReflectionDialog(moduleTitle: moduleTitle),
    );
  }

  @override
  State<PostModuleReflectionDialog> createState() => _PostModuleReflectionDialogState();
}

class _PostModuleReflectionDialogState extends State<PostModuleReflectionDialog> {
  EmotionalState _selectedMood = EmotionalState.energized;
  int _energyLevel = 7;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: AppColors.privacyShieldLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.celebration, color: AppColors.privacyShield, size: 20),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Module Completed!',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            widget.moduleTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 380,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Post-Study Reflection Check',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'How is your mental battery and mood after finishing this session?',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                ),
              ),
              const SizedBox(height: 14),

              // Mood selector
              MoodSelectorBar(
                selectedState: _selectedMood,
                onSelect: (mood) => setState(() => _selectedMood = mood),
              ),
              const SizedBox(height: 16),

              // Energy slider
              EnergySliderWidget(
                energyLevel: _energyLevel,
                onChanged: (val) => setState(() => _energyLevel = val),
              ),
            ],
          ),
        ),
      ),
      actions: [
        ElevatedButton(
          onPressed: () async {
            // Save post-module calibration to local Hive storage
            await context.read<EqReflectionProvider>().recordCheckIn(
                  emotionalState: _selectedMood,
                  energyLevel: _energyLevel,
                  tags: ['Post-Module Completion'],
                  note: 'Completed "${widget.moduleTitle}"',
                );

            if (context.mounted) {
              final contextState = context.read<ContextEngineProvider>().contextState;
              final latestEq = context.read<EqReflectionProvider>().latestReflection;
              if (contextState != null) {
                context.read<AdaptiveLearningProvider>().adaptCurriculum(
                      contextState: contextState,
                      eqEntry: latestEq,
                    );
              }
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Return to Queue / Dashboard
            }
          },
          child: const Text('Save Reflection & Return'),
        ),
      ],
    );
  }
}
