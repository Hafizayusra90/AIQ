import 'package:adapt_iq/core/constants/app_colors.dart';
import 'package:adapt_iq/features/adaptive_learning/domain/entities/learning_module.dart';
import 'package:adapt_iq/features/adaptive_learning/presentation/providers/adaptive_learning_provider.dart';
import 'package:adapt_iq/features/adaptive_learning/presentation/screens/learning_module_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ModuleDetailSheet extends StatefulWidget {
  final LearningModule module;

  const ModuleDetailSheet({super.key, required this.module});

  static Future<void> show(BuildContext context, LearningModule module) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ModuleDetailSheet(module: module),
    );
  }

  @override
  State<ModuleDetailSheet> createState() => _ModuleDetailSheetState();
}

class _ModuleDetailSheetState extends State<ModuleDetailSheet> {
  late double _currentProgress;

  @override
  void initState() {
    super.initState();
    _currentProgress = widget.module.progress;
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
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    widget.module.topic.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: AppColors.secondary,
                    ),
                  ),
                ),
                const Spacer(),
                const Icon(Icons.offline_pin, size: 16, color: AppColors.privacyShield),
                const SizedBox(width: 4),
                const Text(
                  '100% Offline Cached',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.privacyShield,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              widget.module.title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.timer_outlined, size: 16, color: AppColors.primaryLight),
                const SizedBox(width: 6),
                Text(
                  '${widget.module.estimatedMinutes} mins session',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 14),
                const Icon(Icons.signal_cellular_alt, size: 16, color: AppColors.tertiary),
                const SizedBox(width: 6),
                Text(
                  widget.module.difficulty.label,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 16),
            const Text(
              'Overview & Synthesis',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              widget.module.summary,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 16),
            if (widget.module.bulletPoints.isNotEmpty) ...[
              const Text(
                'Key Architectural Takeaways',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              ...widget.module.bulletPoints.map(
                (point) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('• ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Expanded(
                        child: Text(
                          point,
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.3,
                            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                LearningModuleDetailScreen.navigate(context, widget.module);
              },
              icon: const Icon(Icons.menu_book, size: 18),
              label: const Text('Open Immersive Reading & Flashcards'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(44),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),
            // Progress slider
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Local Module Progress',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                Text(
                  '${(_currentProgress * 100).toInt()}%',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryLight,
                  ),
                ),
              ],
            ),
            Slider(
              value: _currentProgress,
              min: 0.0,
              max: 1.0,
              divisions: 10,
              onChanged: (val) {
                setState(() => _currentProgress = val);
              },
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                context.read<AdaptiveLearningProvider>().updateProgress(
                      widget.module.id,
                      _currentProgress == 0.0 ? 1.0 : _currentProgress,
                    );
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Module progress saved locally in Hive.'),
                    backgroundColor: AppColors.privacyShield,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: Text(
                _currentProgress >= 1.0
                    ? 'Completed Module'
                    : 'Save & Mark as Done',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
