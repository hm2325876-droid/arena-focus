import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class TargetSlider extends StatelessWidget {
  final String missionType;
  final int value;
  final ValueChanged<int> onChanged;

  const TargetSlider({
    super.key,
    required this.missionType,
    required this.value,
    required this.onChanged,
  });

  int get _min {
    switch (missionType) {
      case 'sessions':
        return 1;
      case 'minutes':
        return 5;
      default:
        return 1;
    }
  }

  int get _max {
    switch (missionType) {
      case 'sessions':
        return 20;
      case 'minutes':
        return 180;
      default:
        return 1;
    }
  }

  int get _divisions {
    switch (missionType) {
      case 'sessions':
        return 19;
      case 'minutes':
        return 35;
      default:
        return 1;
    }
  }

  String get _label {
    switch (missionType) {
      case 'sessions':
        return value == 1 ? 'session' : 'sessions';
      case 'minutes':
        return 'minutes';
      default:
        return '';
    }
  }

  String get _description {
    switch (missionType) {
      case 'sessions':
        return 'You need to complete $value $_label';
      case 'minutes':
        return 'You need to focus for $value $_label';
      case 'focusScore':
        return 'Achieve 100% focus score in a session';
      case 'earlyStart':
        return 'Start a session before 9 AM';
      default:
        return '';
    }
  }

  bool get _isQuantifiable =>
      missionType == 'sessions' || missionType == 'minutes';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Set Target',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'How hard should this mission be?',
          style: TextStyle(
            color: AppColors.textSecondary.withValues(alpha: 0.7),
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 32),
        if (_isQuantifiable) ...[
          Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                children: [
                  Text(
                    '$value',
                    style: const TextStyle(
                      color: AppColors.primaryLight,
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    _label,
                    style: const TextStyle(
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
              activeTrackColor: AppColors.primary,
              inactiveTrackColor: AppColors.ringTrack,
              thumbColor: AppColors.primary,
              overlayColor: AppColors.primary.withValues(alpha: 0.2),
              valueIndicatorColor: AppColors.primary,
              valueIndicatorTextStyle: const TextStyle(color: Colors.white),
            ),
            child: Slider(
              value: value.toDouble(),
              min: _min.toDouble(),
              max: _max.toDouble(),
              divisions: _divisions,
              label: '$value',
              onChanged: (v) => onChanged(v.round()),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$_min',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
              Text(
                '$_max',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ] else ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Center(
              child: Text(
                _description,
                style: const TextStyle(
                  color: AppColors.primaryLight,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
        const SizedBox(height: 24),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.info_outline,
                color: AppColors.primaryLight,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _description,
                  style: TextStyle(
                    color: AppColors.textSecondary.withValues(alpha: 0.8),
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
