import 'package:adapt_iq/features/context_engine/domain/entities/study_mode.dart';
import 'package:flutter/material.dart';

class StudyModeChip extends StatelessWidget {
  final StudyMode mode;
  final bool isSelected;
  final VoidCallback? onTap;

  const StudyModeChip({
    super.key,
    required this.mode,
    this.isSelected = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: mode.primaryColor.withValues(alpha: isSelected ? 0.12 : 0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: mode.primaryColor.withValues(alpha: isSelected ? 0.8 : 0.2),
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(mode.icon, size: 16, color: mode.primaryColor),
              const SizedBox(width: 8),
              Text(
                mode.label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: mode.primaryColor,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: mode.primaryColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${mode.sessionLengthMinutes}m',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: mode.primaryColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
