import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class RewardSlider extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const RewardSlider({super.key, required this.value, required this.onChanged});

  static const _min = 10;
  static const _max = 500;
  static const _divisions = 49;

  String get _difficultyLabel {
    if (value <= 50) return 'Easy';
    if (value <= 150) return 'Medium';
    if (value <= 300) return 'Hard';
    return 'Epic';
  }

  Color get _difficultyColor {
    if (value <= 50) return AppColors.success;
    if (value <= 150) return AppColors.warning;
    if (value <= 300) return AppColors.danger;
    return AppColors.accentXP;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Set Reward',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'How much XP is this mission worth?',
          style: TextStyle(
            color: AppColors.textSecondary.withValues(alpha: 0.7),
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 32),
        Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primary.withValues(alpha: 0.15),
                  _difficultyColor.withValues(alpha: 0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: _difficultyColor.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _difficultyColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _difficultyLabel,
                    style: TextStyle(
                      color: _difficultyColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '+$value',
                  style: const TextStyle(
                    color: AppColors.accentXP,
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'XP',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: AppColors.accentXP,
            inactiveTrackColor: AppColors.ringTrack,
            thumbColor: AppColors.accentXP,
            overlayColor: AppColors.accentXP.withValues(alpha: 0.2),
            valueIndicatorColor: AppColors.accentXP,
            valueIndicatorTextStyle: const TextStyle(color: Colors.white),
          ),
          child: Slider(
            value: value.toDouble(),
            min: _min.toDouble(),
            max: _max.toDouble(),
            divisions: _divisions,
            label: '$value XP',
            onChanged: (v) => onChanged(v.round()),
          ),
        ),
        const SizedBox(height: 16),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: (value - _min) / (_max - _min),
            minHeight: 8,
            backgroundColor: AppColors.ringTrack,
            color: _difficultyColor,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '$_min XP',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
            Text(
              '$_max XP',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
