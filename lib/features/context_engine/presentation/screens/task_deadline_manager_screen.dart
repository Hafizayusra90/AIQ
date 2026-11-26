import 'package:adapt_iq/core/constants/app_colors.dart';
import 'package:adapt_iq/core/utils/date_time_utils.dart';
import 'package:adapt_iq/features/context_engine/domain/entities/task_deadline.dart';
import 'package:adapt_iq/features/context_engine/presentation/providers/context_engine_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class TaskDeadlineManagerScreen extends StatefulWidget {
  const TaskDeadlineManagerScreen({super.key});

  @override
  State<TaskDeadlineManagerScreen> createState() => _TaskDeadlineManagerScreenState();
}

class _TaskDeadlineManagerScreenState extends State<TaskDeadlineManagerScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final provider = context.watch<ContextEngineProvider>();
    final deadlines = provider.deadlines;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // High-Yield Formula Sprint Shortcuts
            _buildFormulaSprintAccessCard(isDark),
            const SizedBox(height: 20),

            // Active Milestones Header & Add Action
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Upcoming Academic Deadlines',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      '${deadlines.where((d) => !d.isCompleted).length} pending targets',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                      ),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    minimumSize: const Size(0, 38),
                  ),
                  onPressed: () => _showAddDeadlineModal(context),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add Deadline'),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Deadlines List
            if (deadlines.isEmpty)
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
                child: const Column(
                  children: [
                    Icon(Icons.event_available, size: 40, color: AppColors.primaryLight),
                    SizedBox(height: 12),
                    Text(
                      'No deadlines currently tracked.',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Add an exam or assignment to trigger adaptive sprints.',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: deadlines.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final item = deadlines[index];
                  return _buildDeadlineCard(context, item, isDark);
                },
              ),
            const SizedBox(height: 36),
          ],
        ),
      ),
    );
  }

  Widget _buildFormulaSprintAccessCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [
                  AppColors.primaryDark.withValues(alpha: 0.6),
                  AppColors.darkSurfaceVariant,
                ]
              : [
                  AppColors.primaryLight.withValues(alpha: 0.15),
                  Colors.white,
                ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.bolt, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'High-Yield Cheat Sheets & Formulas',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      'Quick formula access before tests & sprints',
                      style: TextStyle(fontSize: 11, color: AppColors.primaryLight),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Shortcut buttons
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildFormulaChip(
                label: '⚡ Latency Numbers',
                onTap: () => _showCheatSheetModal(
                  title: 'System Latency Numbers Every Dev Knows',
                  content: [
                    'L1 Cache Reference: 0.5 ns',
                    'Branch Mispredict: 5 ns',
                    'L2 Cache Reference: 7 ns',
                    'Mutex Lock/Unlock: 25 ns',
                    'Main Memory Reference: 100 ns',
                    'Compress 1KB with Snappy: 2,000 ns (2 µs)',
                    'Send 2KB over 1 Gbps Network: 20,000 ns (20 µs)',
                    'SSD Random Read: 16,000 ns (16 µs)',
                    'Round trip in same datacenter: 500,000 ns (0.5 ms)',
                    'Disk Seek (HDD): 10,000,000 ns (10 ms)',
                    'Packet California to Netherlands: 150,000,000 ns (150 ms)',
                  ],
                ),
              ),
              _buildFormulaChip(
                label: '📐 CAP & Consensus',
                onTap: () => _showCheatSheetModal(
                  title: 'CAP Theorem & Distributed Consensus Formulas',
                  content: [
                    'CAP Theorem: In network partition (P), choose Consistency (CP) or Availability (AP).',
                    'PACELC: If Partition: Availability vs Consistency; Else: Latency vs Consistency.',
                    'Raft Quorum: Q = floor(N / 2) + 1 nodes required for consensus.',
                    'Split-brain prevention requires odd numbers of cluster nodes (3, 5, 7).',
                    'Linearizability: Strict global real-time ordering of operations.',
                  ],
                ),
              ),
              _buildFormulaChip(
                label: '🏛️ Clean Architecture',
                onTap: () => _showCheatSheetModal(
                  title: 'Clean Architecture Principles & Dependency Rule',
                  content: [
                    'The Dependency Rule: Source code dependencies must point only inward toward domain policies.',
                    'Entities: Business entities with zero framework dependencies.',
                    'Use Cases: Application-specific orchestrations and rules.',
                    'Interface Adapters: Convert data between domain entities and databases/screens.',
                    'Frameworks & Drivers: UI, Hive database, devices, web (most volatile).',
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFormulaChip({required String label, required VoidCallback onTap}) {
    return ActionChip(
      label: Text(label),
      onPressed: onTap,
      backgroundColor: AppColors.primary.withValues(alpha: 0.12),
      side: const BorderSide(color: AppColors.primaryLight, width: 0.8),
    );
  }

  Widget _buildDeadlineCard(BuildContext context, TaskDeadline item, bool isDark) {
    final isUrgent = item.isDueWithin24Hours;
    final remainingText = DateTimeUtils.formatRemainingTime(item.dueDate);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceVariant : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUrgent && !item.isCompleted
              ? AppColors.deadlineUrgent.withValues(alpha: 0.8)
              : (isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder),
          width: isUrgent && !item.isCompleted ? 1.5 : 1.0,
        ),
      ),
      child: Row(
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
                    fontWeight: FontWeight.w700,
                    decoration: item.isCompleted ? TextDecoration.lineThrough : null,
                    color: item.isCompleted
                        ? (isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted)
                        : null,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Text(
                      item.subject,
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                      ),
                    ),
                    const Text(' • '),
                    Text(
                      remainingText,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: isUrgent ? FontWeight.w800 : FontWeight.w600,
                        color: isUrgent ? AppColors.deadlineUrgent : AppColors.primaryLight,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, size: 20, color: Colors.grey),
            tooltip: 'Remove',
            onPressed: () {
              context.read<ContextEngineProvider>().removeDeadline(item.id);
            },
          ),
        ],
      ),
    );
  }

  void _showCheatSheetModal({required String title, required List<String> content}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.menu_book, color: AppColors.primaryLight, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ...content.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('• ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Expanded(
                        child: Text(
                          item,
                          style: const TextStyle(fontSize: 13, height: 1.4, fontFamily: 'monospace'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Close Formula Sheet'),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAddDeadlineModal(BuildContext context) {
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
                    'Track Target Exam or Deadline',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Task or Exam Title',
                      hintText: 'e.g., Computer Networks Midterm',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: subjectController,
                    decoration: const InputDecoration(
                      labelText: 'Subject Domain',
                      hintText: 'e.g., Distributed Systems',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Due in: $hoursFromNow hours',
                    style: const TextStyle(fontWeight: FontWeight.w700),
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
                    child: const Text('Save Milestone Locally (Zero Cloud)'),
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
