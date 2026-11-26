import 'package:adapt_iq/features/eq_reflection/domain/entities/cognitive_energy_level.dart';
import 'package:flutter/material.dart';

class EnergySliderWidget extends StatelessWidget {
  final int energyLevel;
  final ValueChanged<int> onChanged;

  const EnergySliderWidget({
    super.key,
    required this.energyLevel,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final info = CognitiveEnergyLevel(energyLevel);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Icons.bolt, size: 20, color: info.indicatorColor),
                const SizedBox(width: 6),
                const Text(
                  'Cognitive Energy Level',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: info.indicatorColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: info.indicatorColor.withValues(alpha: 0.4)),
              ),
              child: Text(
                '$energyLevel / 10',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: info.indicatorColor,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          info.label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: info.indicatorColor,
          ),
        ),
        const SizedBox(height: 8),
        SliderTheme(
          data: theme.sliderTheme.copyWith(
            activeTrackColor: info.indicatorColor,
            thumbColor: info.indicatorColor,
            overlayColor: info.indicatorColor.withValues(alpha: 0.15),
          ),
          child: Slider(
            value: energyLevel.toDouble(),
            min: 1,
            max: 10,
            divisions: 9,
            onChanged: (val) => onChanged(val.round()),
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            info.guidanceText,
            style: const TextStyle(fontSize: 12, height: 1.3),
          ),
        ),
      ],
    );
  }
}
