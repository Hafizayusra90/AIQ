import 'package:adapt_iq/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

class CleanArchitectureDiagramWidget extends StatefulWidget {
  const CleanArchitectureDiagramWidget({super.key});

  @override
  State<CleanArchitectureDiagramWidget> createState() =>
      _CleanArchitectureDiagramWidgetState();
}

class _CleanArchitectureDiagramWidgetState
    extends State<CleanArchitectureDiagramWidget> {
  int _selectedLayerIndex = 1; // Default to Domain Layer

  final List<({String title, String subtitle, String details, Color color})>
      _layers = [
    (
      title: '1. Presentation Layer (Outer)',
      subtitle: 'Flutter UI, Widgets & ChangeNotifier Providers',
      details:
          'Contains UI components, modal sheets, and view models. Observes use cases via unidirectional data flow.',
      color: AppColors.primary,
    ),
    (
      title: '2. Domain Layer (Core)',
      subtitle: 'Pure Entities, Business Rules & Use Cases',
      details:
          'Completely independent of Flutter, UI, or disk drivers. Encapsulates business logic rules (DetermineStudyModeUseCase).',
      color: AppColors.privacyShield,
    ),
    (
      title: '3. Data Layer (Infrastructure)',
      subtitle: 'Hive Local Storage, Models & Repositories',
      details:
          'Implements Domain repository contracts. Encapsulates zero-cloud Hive boxes and binary TypeAdapters.',
      color: AppColors.secondary,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final active = _layers[_selectedLayerIndex];

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceVariant : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
        ),
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.account_tree_outlined, size: 20, color: AppColors.primaryLight),
                  SizedBox(width: 8),
                  Text(
                    'Interactive Architectural Diagram',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'TAP TO INSPECT',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    color: AppColors.primaryLight,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Visual concentric ring layers
          Column(
            children: _layers.asMap().entries.map((entry) {
              final index = entry.key;
              final layer = entry.value;
              final isSelected = _selectedLayerIndex == index;

              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(() => _selectedLayerIndex = index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? layer.color.withValues(alpha: 0.18)
                            : (isDark ? AppColors.darkSurface : AppColors.lightSurfaceVariant),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? layer.color
                              : (isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder),
                          width: isSelected ? 1.8 : 1.0,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: layer.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  layer.title,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                    color: isSelected ? layer.color : null,
                                  ),
                                ),
                                Text(
                                  layer.subtitle,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            isSelected ? Icons.check_circle : Icons.chevron_right,
                            size: 18,
                            color: isSelected ? layer.color : Colors.grey,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),

          // Active layer detail box
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: active.color.withValues(alpha: 0.4),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.info_outline, size: 16, color: active.color),
                    const SizedBox(width: 6),
                    Text(
                      'Layer Contract & Boundary',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: active.color,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  active.details,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
