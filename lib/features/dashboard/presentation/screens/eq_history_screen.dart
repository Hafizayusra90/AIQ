import 'package:adapt_iq/core/constants/app_colors.dart';
import 'package:adapt_iq/core/utils/date_time_utils.dart';
import 'package:adapt_iq/features/eq_reflection/domain/entities/cognitive_energy_level.dart';
import 'package:adapt_iq/features/eq_reflection/presentation/providers/eq_reflection_provider.dart';
import 'package:adapt_iq/features/eq_reflection/presentation/widgets/reflection_modal_sheet.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class EqHistoryScreen extends StatelessWidget {
  const EqHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EqReflectionProvider>();
    final history = provider.history;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reflection & EQ History'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'New Check-In',
            onPressed: () => ReflectionModalSheet.show(context),
          ),
        ],
      ),
      body: history.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('🧘', style: TextStyle(fontSize: 48)),
                  const SizedBox(height: 16),
                  const Text(
                    'No check-ins logged yet.',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () => ReflectionModalSheet.show(context),
                    child: const Text('Do First Check-In'),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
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
    );
  }
}
