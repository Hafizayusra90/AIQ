import 'package:adapt_iq/core/constants/app_colors.dart';
import 'package:adapt_iq/core/utils/date_time_utils.dart';
import 'package:adapt_iq/features/context_engine/domain/entities/task_deadline.dart';
import 'package:adapt_iq/features/context_engine/presentation/providers/context_engine_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Screen 7: Task & Deadline Manager Screen (`deadline_manager_screen.dart`)
/// • Upcoming exams, tests, aur assignments ko manage karne ka page.
/// • Jab kisi task ki deadline 24 hours se kam bachi ho, toh yeh screen High-Yield Sprint mode
///   trigger kar ke instant cheat-sheets aur formulas feature karti hai (#FF4D4D).
class DeadlineManagerScreen extends StatefulWidget {
  const DeadlineManagerScreen({super.key});

  @override
  State<DeadlineManagerScreen> createState() => _DeadlineManagerScreenState();
}

class _DeadlineManagerScreenState extends State<DeadlineManagerScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final provider = context.watch<ContextEngineProvider>();
    final deadlines = provider.deadlines;
    final urgentTasks = deadlines.where((d) => !d.isCompleted && d.isDueWithin24Hours).toList();
    final hasUrgentSprint = urgentTasks.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Deadlines & Exam Sprints'),
        leading: Navigator.canPop(context)
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                onPressed: () => Navigator.of(context).pop(),
              )
            : null,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. High-Yield Sprint Mode Banner (Triggered when < 24 hours)
            if (hasUrgentSprint) ...[
              _buildHighYieldSprintActiveBanner(urgentTasks.first),
              const SizedBox(height: 18),
            ],

            // 2. High-Yield Cheat Sheets & Formulas Card
            _buildFormulaSprintAccessCard(isDark),
            const SizedBox(height: 20),

            // 3. Active Deadlines Section Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Academic Deadlines & Targets',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      '${deadlines.where((d) => !d.isCompleted).length} pending milestones',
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
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => _showAddDeadlineModal(context),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add Deadline'),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 4. Deadlines List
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
                    Icon(Icons.event_available, size: 40, color: AppColors.neonCyan),
                    SizedBox(height: 12),
                    Text(
                      'No deadlines currently tracked.',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Add an exam or assignment to trigger High-Yield sprints.',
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

  Widget _buildHighYieldSprintActiveBanner(TaskDeadline urgentDeadline) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.coralRed.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.coralRed, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: AppColors.coralRed,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.warning, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'HIGH-YIELD SPRINT MODE ACTIVE',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        color: AppColors.coralRed,
                        letterSpacing: 0.4,
                      ),
                    ),
                    Text(
                      'Target deadline is under 24 hours away',
                      style: TextStyle(fontSize: 11, color: AppColors.coralRed),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Target: "${urgentDeadline.title}" is due in ${DateTimeUtils.formatRemainingTime(urgentDeadline.dueDate)}. '
            'AdaptIQ has adjusted study recommendations to instant memory recall and formula cheat-sheets below.',
            style: const TextStyle(fontSize: 12, height: 1.35),
          ),
        ],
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
                      'Instant High-Yield Cheat Sheets & Formulas',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      'Tap to open instant revision sheets during sprint mode',
                      style: TextStyle(fontSize: 11, color: AppColors.primaryLight),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Shortcut chips
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildFormulaChip(
                label: '⚡ Latency Numbers',
                accentColor: AppColors.neonCyan,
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
                accentColor: AppColors.neonPurple,
                onTap: () => _showCheatSheetModal(
                  title: 'CAP Theorem & Distributed Consensus',
                  content: [
                    'Consistency: Every read receives the most recent write or an error.',
                    'Availability: Every non-failing node returns a reasonable response.',
                    'Partition Tolerance: The system continues to operate despite dropped messages.',
                    'Rule: In presence of Network Partition (P), choose Consistency (CP) or Availability (AP).',
                    'Raft Quorum: Q = (N / 2) + 1 nodes required to elect a leader.',
                    'Paxos Phase 1: Prepare/Promise -> Phase 2: Accept/Accepted.',
                  ],
                ),
              ),
              _buildFormulaChip(
                label: '📊 Big-O Complexity',
                accentColor: AppColors.amberGlow,
                onTap: () => _showCheatSheetModal(
                  title: 'Algorithm & Data Structure Time Complexities',
                  content: [
                    'Binary Search: O(log N) Time • O(1) Space',
                    'Merge Sort: O(N log N) Time • O(N) Space',
                    'Quick Sort: O(N log N) Average • O(N²) Worst',
                    'Hash Table Lookup: O(1) Average • O(N) Worst',
                    'Dijkstra Shortest Path: O((V + E) log V)',
                    'Dynamic Programming: O(N * Capacity) for Knapsack',
                  ],
                ),
              ),
              _buildFormulaChip(
                label: '🏛️ Clean Architecture',
                accentColor: AppColors.electricMint,
                onTap: () => _showCheatSheetModal(
                  title: 'Clean Architecture Dependency Inversion Rules',
                  content: [
                    'Dependency Rule: Source code dependencies must point inward only.',
                    'Domain Layer: Contains Entities & UseCases. Zero Flutter imports allowed.',
                    'Data Layer: Implements Domain repository interfaces via Hive/SQLite.',
                    'Presentation Layer: Widgets & BLoC/Providers observe UseCases.',
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFormulaChip({
    required String label,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: accentColor.withValues(alpha: 0.35)),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: accentColor,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDeadlineCard(BuildContext context, TaskDeadline item, bool isDark) {
    final isUrgent = item.isDueWithin24Hours && !item.isCompleted;
    final color = isUrgent
        ? AppColors.coralRed
        : (item.isCompleted ? AppColors.electricMint : AppColors.neonCyan);

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceVariant : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isUrgent ? AppColors.coralRed : (isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder),
          width: isUrgent ? 1.5 : 1.0,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Checkbox(
            value: item.isCompleted,
            activeColor: AppColors.electricMint,
            onChanged: (_) {
              context.read<ContextEngineProvider>().toggleDeadline(item);
            },
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          decoration: item.isCompleted ? TextDecoration.lineThrough : null,
                        ),
                      ),
                    ),
                    if (isUrgent)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.coralRed.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppColors.coralRed),
                        ),
                        child: const Text(
                          '< 24H SPRINT',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            color: AppColors.coralRed,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${item.subject} • Due ${DateTimeUtils.formatDate(item.dueDate)} (${DateTimeUtils.formatRemainingTime(item.dueDate)})',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, size: 20),
            color: Colors.grey,
            onPressed: () {
              context.read<ContextEngineProvider>().removeDeadline(item.id);
            },
          ),
        ],
      ),
    );
  }

  void _showCheatSheetModal({
    required String title,
    required List<String> content,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
          ),
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              ...content.map((line) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('• ', style: TextStyle(fontWeight: FontWeight.w800)),
                        Expanded(
                          child: Text(
                            line,
                            style: const TextStyle(fontSize: 13, height: 1.35),
                          ),
                        ),
                      ],
                    ),
                  )),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Close Cheat Sheet'),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAddDeadlineModal(BuildContext context) {
    final titleController = TextEditingController();
    final courseController = TextEditingController();
    final selectedDate = DateTime.now().add(const Duration(hours: 18));

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalCtx) {
        final isDark = Theme.of(modalCtx).brightness == Brightness.dark;
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(modalCtx).viewInsets.bottom,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Add New Milestone Target',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    labelText: 'Task Title',
                    hintText: 'e.g. Distributed Systems Midterm',
                    filled: true,
                    fillColor: isDark ? AppColors.darkSurfaceVariant : AppColors.lightSurfaceVariant,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: courseController,
                  decoration: InputDecoration(
                    labelText: 'Course / Topic',
                    hintText: 'e.g. CS-401 System Architecture',
                    filled: true,
                    fillColor: isDark ? AppColors.darkSurfaceVariant : AppColors.lightSurfaceVariant,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    final title = titleController.text.trim();
                    final course = courseController.text.trim();
                    if (title.isNotEmpty) {
                      context.read<ContextEngineProvider>().addNewDeadline(
                            title: title,
                            subject: course.isNotEmpty ? course : 'General Study',
                            dueDate: selectedDate,
                          );
                      Navigator.pop(modalCtx);
                    }
                  },
                  child: const Text('Save Deadline'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
