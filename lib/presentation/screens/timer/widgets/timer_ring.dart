import 'package:flutter/material.dart';
import '../../../../../core/constants/app_colors.dart';

class TimerRing extends StatelessWidget {
  final double progress;
  final String timeText;
  final String labelText;
  final bool isRunning;
  final int penaltySeconds;

  const TimerRing({
    super.key,
    required this.progress,
    required this.timeText,
    required this.labelText,
    required this.isRunning,
    this.penaltySeconds = 0,
  });

  @override
  Widget build(BuildContext context) {
    final size = 260.0;
    final strokeWidth = 14.0;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background ring
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: 1.0,
              strokeWidth: strokeWidth,
              backgroundColor: Colors.transparent,
              color: AppColors.ringTrack,
            ),
          ),
          // Progress ring
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              strokeWidth: strokeWidth,
              backgroundColor: Colors.transparent,
              color: AppColors.primary,
              strokeCap: StrokeCap.round,
            ),
          ),
          // Glow effect when running
          if (isRunning)
            SizedBox(
              width: size,
              height: size,
              child: CircularProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                strokeWidth: strokeWidth + 4,
                backgroundColor: Colors.transparent,
                color: AppColors.primary.withValues(alpha: 0.15),
                strokeCap: StrokeCap.round,
              ),
            ),
          // Time text
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                timeText,
                style: const TextStyle(
                  fontSize: 52,
                  fontWeight: FontWeight.w300,
                  color: AppColors.textPrimary,
                  fontFamily: 'monospace',
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                labelText,
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary.withValues(alpha: 0.7),
                  letterSpacing: 1,
                ),
              ),
              if (penaltySeconds > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '-$penaltySeconds s penalty',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.danger,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
