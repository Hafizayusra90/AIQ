import 'package:adapt_iq/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

class CameraFreePrivacyBadge extends StatelessWidget {
  final bool compact;

  const CameraFreePrivacyBadge({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.privacyShield.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.privacyShield.withValues(alpha: 0.3)),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.videocam_off_outlined, size: 14, color: AppColors.privacyShield),
            SizedBox(width: 5),
            Text(
              'Camera-Free & Zero Biometrics',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.privacyShield,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.privacyShield.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.privacyShield.withValues(alpha: 0.25)),
      ),
      child: const Row(
        children: [
          Icon(Icons.security, size: 20, color: AppColors.privacyShield),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '100% On-Device & Zero Surveillance',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.privacyShield,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Your state is self-reported. No webcam, face tracking, or voice biometrics are ever utilized.',
                  style: TextStyle(fontSize: 11, height: 1.3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
