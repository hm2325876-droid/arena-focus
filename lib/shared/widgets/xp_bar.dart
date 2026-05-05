import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/xp_calculator.dart';

class XpBar extends StatelessWidget {
  final int totalXP;
  final int level;

  const XpBar({super.key, required this.totalXP, required this.level});

  @override
  Widget build(BuildContext context) {
    final progress = XpCalculator.progressToNextLevel(totalXP, level);
    final currentLevelXP = totalXP - XpCalculator.totalXpForLevel(level);
    final needed = XpCalculator.xpForNextLevel(level);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Level $level',
              style: const TextStyle(
                color: AppColors.primaryLight,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            Text(
              '$currentLevelXP / $needed XP',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            backgroundColor: AppColors.ringTrack,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }
}
