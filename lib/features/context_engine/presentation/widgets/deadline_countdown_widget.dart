import 'package:adapt_iq/core/constants/app_colors.dart';
import 'package:adapt_iq/core/utils/date_time_utils.dart';
import 'package:adapt_iq/features/context_engine/domain/entities/task_deadline.dart';
import 'package:adapt_iq/features/context_engine/presentation/providers/context_engine_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DeadlineCountdownWidget extends StatelessWidget {
  const DeadlineCountdownWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ContextEngineProvider>();
    final deadlines = provider.deadlines;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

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
              const Row(
                children: [
                  Icon(Icons.alarm, size: 20, color: AppColors.deadlineUrgent),
                  SizedBox(width: 8),
                  Text(
                    'Active Deadlines & Targets',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.add_circle_outline, color: AppColors.primary),
                tooltip: 'Add Target Deadline',
                onPressed: () => _showAddDeadlineDialog(context),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (deadlines.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: Text(
                  'No upcoming deadlines. Great time for deep learning!',
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                  ),
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: deadlines.length,
              separatorBuilder: (_, __) => const Divider(height: 16, thickness: 0.6),
              itemBuilder: (context, index) {
                final item = deadlines[index];
                return _buildDeadlineTile(context, item, isDark);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildDeadlineTile(BuildContext context, TaskDeadline item, bool isDark) {
    final isUrgent = item.isDueWithin24Hours;
    final remainingText = DateTimeUtils.formatRemainingTime(item.dueDate);

    return Row(
      children: [
        Checkbox(
          value: item.isCompleted,
          activeColor: AppColors.primary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
          onChanged: (_) {
            context.read<ContextEngineProvider>().toggleDeadline(item);
          },
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  decoration: item.isCompleted ? TextDecoration.lineThrough : null,
                  color: item.isCompleted
                      ? (isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted)
                      : null,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Text(
                    item.subject,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                    ),
                  ),
                  const Text(' • '),
                  Text(
                    remainingText,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isUrgent ? FontWeight.w700 : FontWeight.w500,
                      color: isUrgent ? AppColors.deadlineUrgent : AppColors.primaryLight,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (isUrgent && !item.isCompleted)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.deadlineUrgent.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Text(
              'URGENT',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: AppColors.deadlineUrgent,
              ),
            ),
          ),
      ],
    );
  }

  void _showAddDeadlineDialog(BuildContext context) {
    final titleController = TextEditingController();
    final subjectController = TextEditingController();
    int hoursFromNow = 24;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
                left: 20,
                right: 20,
                top: 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Add Milestone or Exam Deadline',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Task or Exam Title',
                      hintText: 'e.g., Kubernetes Core Concepts Exam',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: subjectController,
                    decoration: const InputDecoration(
                      labelText: 'Subject or Domain',
                      hintText: 'e.g., Cloud Infrastructure',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Due in: $hoursFromNow hours',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Slider(
                    value: hoursFromNow.toDouble(),
                    min: 4,
                    max: 168,
                    divisions: 41,
                    onChanged: (val) => setState(() => hoursFromNow = val.round()),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      if (titleController.text.trim().isEmpty) return;
                      final dueDate = DateTime.now().add(Duration(hours: hoursFromNow));
                      context.read<ContextEngineProvider>().addNewDeadline(
                            title: titleController.text.trim(),
                            subject: subjectController.text.trim().isEmpty
                                ? 'General'
                                : subjectController.text.trim(),
                            dueDate: dueDate,
                            priority: hoursFromNow <= 24
                                ? DeadlinePriority.urgent
                                : DeadlinePriority.moderate,
                          );
                      Navigator.pop(ctx);
                    },
                    child: const Text('Track Locally (Zero Cloud)'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
