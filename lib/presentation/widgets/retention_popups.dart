import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_button.dart';

class LoginRewardPopup extends StatefulWidget {
  final int streak;
  final int xp;
  final VoidCallback onDismiss;

  const LoginRewardPopup({
    super.key,
    required this.streak,
    required this.xp,
    required this.onDismiss,
  });

  @override
  State<LoginRewardPopup> createState() => _LoginRewardPopupState();
}

class _LoginRewardPopupState extends State<LoginRewardPopup>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _scale = CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rewards = [20, 30, 50, 75, 100, 150, 200];

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.background.withValues(alpha: 0.92),
        body: Center(
          child: ScaleTransition(
            scale: _scale,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 72, height: 72,
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.warning.withValues(alpha: 0.4), width: 2),
                    ),
                    child: const Icon(Icons.card_giftcard, color: AppColors.warning, size: 36),
                  ),
                  const SizedBox(height: 16),
                  Text('Day ${widget.streak} Reward!',
                      style: AppTextStyles.headlineMd.copyWith(color: AppColors.warning)),
                  const SizedBox(height: 8),
                  Text('You earned',
                      style: AppTextStyles.bodyMd.copyWith(color: AppColors.onSurfaceVariant)),
                  const SizedBox(height: 4),
                  Text('+${widget.xp} XP',
                      style: AppTextStyles.display.copyWith(color: AppColors.accentXP, fontSize: 48)),
                  const SizedBox(height: 24),

                  // 7-day calendar strip
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(7, (i) {
                        final day = i + 1;
                        final isClaimed = day < widget.streak;
                        final isToday = day == widget.streak;
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 36, height: 36,
                              decoration: BoxDecoration(
                                color: isClaimed
                                    ? AppColors.primary.withValues(alpha: 0.3)
                                    : isToday
                                        ? AppColors.warning
                                        : AppColors.surfaceContainerHigh,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: isClaimed
                                    ? const Icon(Icons.check, color: AppColors.primary, size: 18)
                                    : isToday
                                        ? const Icon(Icons.star, color: Colors.black, size: 18)
                                        : Text('$day',
                                            style: AppTextStyles.labelSm.copyWith(
                                                color: AppColors.outline)),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text('${rewards[i]}', style: AppTextStyles.labelXs.copyWith(
                                color: isToday ? AppColors.warning : AppColors.outline, fontSize: 9)),
                          ],
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 24),
                  AppButton(
                    label: 'Claim Reward',
                    height: 56,
                    onPressed: () {
                      HapticFeedback.heavyImpact();
                      widget.onDismiss();
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ComebackPopup extends StatefulWidget {
  final int xp;
  final VoidCallback onDismiss;

  const ComebackPopup({super.key, required this.xp, required this.onDismiss});

  @override
  State<ComebackPopup> createState() => _ComebackPopupState();
}

class _ComebackPopupState extends State<ComebackPopup>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _scale = CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.background.withValues(alpha: 0.92),
        body: Center(
          child: ScaleTransition(
            scale: _scale,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🔥', style: TextStyle(fontSize: 64)),
                  const SizedBox(height: 16),
                  Text('Welcome Back!',
                      style: AppTextStyles.headlineMd.copyWith(color: AppColors.warning)),
                  const SizedBox(height: 8),
                  Text('We saved your streak. Here\'s a comeback bonus:',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyMd.copyWith(color: AppColors.onSurfaceVariant)),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.accentXP.withValues(alpha: 0.15), AppColors.primary.withValues(alpha: 0.08)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                    ),
                    child: Column(
                      children: [
                        Text('+${widget.xp} XP', style: AppTextStyles.display.copyWith(
                            color: AppColors.accentXP, fontSize: 40)),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.warning.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text('2x XP Boost — 24h',
                              style: AppTextStyles.labelSm.copyWith(color: AppColors.warning)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  AppButton(
                    label: 'Let\'s Go!',
                    height: 56,
                    onPressed: () {
                      HapticFeedback.heavyImpact();
                      widget.onDismiss();
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
