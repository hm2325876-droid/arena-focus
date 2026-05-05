import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/enums/session_state.dart';

class ControlButtons extends StatelessWidget {
  final SessionState sessionState;
  final VoidCallback onStart;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onStop;

  const ControlButtons({
    super.key,
    required this.sessionState,
    required this.onStart,
    required this.onPause,
    required this.onResume,
    required this.onStop,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (sessionState == SessionState.idle) ...[
          _buildButton(
            icon: Icons.play_arrow_rounded,
            label: 'Start Focus',
            onTap: () {
              HapticFeedback.mediumImpact();
              onStart();
            },
            isPrimary: true,
          ),
        ],
        if (sessionState == SessionState.running) ...[
          _buildButton(
            icon: Icons.stop_rounded,
            label: 'Stop',
            onTap: () {
              HapticFeedback.mediumImpact();
              onStop();
            },
            isPrimary: false,
          ),
          const SizedBox(width: 24),
          _buildButton(
            icon: Icons.pause_rounded,
            label: 'Pause',
            onTap: () {
              HapticFeedback.mediumImpact();
              onPause();
            },
            isPrimary: true,
          ),
        ],
        if (sessionState == SessionState.paused) ...[
          _buildButton(
            icon: Icons.stop_rounded,
            label: 'Stop',
            onTap: () {
              HapticFeedback.mediumImpact();
              onStop();
            },
            isPrimary: false,
          ),
          const SizedBox(width: 24),
          _buildButton(
            icon: Icons.play_arrow_rounded,
            label: 'Resume',
            onTap: () {
              HapticFeedback.mediumImpact();
              onResume();
            },
            isPrimary: true,
          ),
        ],
        if (sessionState == SessionState.completed) ...[
          _buildButton(
            icon: Icons.check_rounded,
            label: 'Done!',
            onTap: () {
              HapticFeedback.mediumImpact();
              onStart();
            },
            isPrimary: true,
          ),
        ],
      ],
    );
  }

  Widget _buildButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required bool isPrimary,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        decoration: BoxDecoration(
          color: isPrimary ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isPrimary ? AppColors.primary : AppColors.cardBorder,
            width: 1,
          ),
          boxShadow: isPrimary
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 22),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
