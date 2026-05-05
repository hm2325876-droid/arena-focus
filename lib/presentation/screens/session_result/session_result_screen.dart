import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/focus_rank.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/xp_badge.dart';
import '../../../shared/widgets/progress_bar.dart';
import '../../providers/stats_provider.dart';
import '../../providers/daily_challenge_provider.dart';

class SessionResultScreen extends ConsumerStatefulWidget {
  final int sessionSeconds;
  final int xpEarned;

  const SessionResultScreen({
    super.key,
    required this.sessionSeconds,
    required this.xpEarned,
  });

  @override
  ConsumerState<SessionResultScreen> createState() => _SessionResultScreenState();
}

class _SessionResultScreenState extends ConsumerState<SessionResultScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animCtrl;
  late Animation<double> _fadeIn;
  late Animation<double> _scaleIn;
  double _displayedXp = 0;
  double _displayedScore = 0;
  bool _showDetails = false;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _fadeIn = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _scaleIn = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _animCtrl, curve: Curves.elasticOut),
    );
    _animCtrl.forward();
    _startCounters();
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) setState(() => _showDetails = true);
    });
  }

  void _startCounters() {
    Future.delayed(const Duration(milliseconds: 200), () {
      if (!mounted) return;
      _animateValue(0, widget.xpEarned.toDouble(), (v) => _displayedXp = v, 600);
      _animateValue(0, _focusScore.toDouble(), (v) => _displayedScore = v, 800);
    });
  }

  void _animateValue(double from, double to, Function(double) set, int ms) {
    final steps = 20;
    for (int i = 0; i <= steps; i++) {
      Future.delayed(Duration(milliseconds: (ms * i / steps).round()), () {
        if (mounted) {
          final t = i / steps;
          set(from + (to - from) * Curves.easeOut.transform(t));
          setState(() {});
        }
      });
    }
  }

  double get _focusScore => 100.0;

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stats = ref.watch(statsProvider);
    final challenge = ref.watch(dailyChallengeProvider);
    final focusScore = _focusScore.round();
    final rank = FocusRanks.getRank(stats.level, stats.currentStreak, stats.totalFocusSeconds ~/ 60);
    final prevRank = FocusRanks.getRank(stats.level - 1, stats.currentStreak, stats.totalFocusSeconds ~/ 60);
    final rankedUp = rank.id != prevRank.id;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeIn,
          child: ScaleTransition(
            scale: _scaleIn,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  // Focus Score circle
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: focusScore / 100),
                    duration: const Duration(milliseconds: 1000),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) {
                      return SizedBox(
                        width: 140, height: 140,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CircularProgressIndicator(
                              value: 1.0, strokeWidth: 6,
                              backgroundColor: Colors.transparent,
                              color: AppColors.surfaceContainerHigh,
                            ),
                            CircularProgressIndicator(
                              value: value.clamp(0.0, 1.0), strokeWidth: 6,
                              backgroundColor: Colors.transparent,
                              color: focusScore >= 90
                                  ? AppColors.success
                                  : focusScore >= 70
                                      ? AppColors.primary
                                      : AppColors.warning,
                              strokeCap: StrokeCap.round,
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('${_displayedScore.round()}',
                                    style: AppTextStyles.display.copyWith(
                                        color: focusScore >= 90 ? AppColors.success : AppColors.primary,
                                        fontSize: 36)),
                                Text('FOCUS', style: AppTextStyles.labelXs.copyWith(
                                    color: AppColors.outline, letterSpacing: 2)),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  // XP Earned
                  Text('+${_displayedXp.round()} XP',
                      style: AppTextStyles.headlineLg.copyWith(color: AppColors.accentXP)),
                  const SizedBox(height: 32),

                  // Rank badge
                  if (rankedUp)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _RankedUpBanner(rank: rank),
                    ),

                  // Details
                  if (_showDetails) ...[
                    AppCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        children: [
                          _detailRow(Icons.timer_outlined, 'Duration', '${widget.sessionSeconds ~/ 60}m ${widget.sessionSeconds % 60}s', AppColors.primary),
                          const Divider(height: 12, color: AppColors.divider),
                          _detailRow(Icons.center_focus_strong_outlined, 'Focus Score', '$focusScore%', focusScore >= 90 ? AppColors.success : AppColors.primary),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (challenge != null)
                      AppCard(
                        padding: const EdgeInsets.all(12),
                        borderColor: challenge.completed
                            ? AppColors.secondary.withValues(alpha: 0.4)
                            : AppColors.cardBorder,
                        child: Row(
                          children: [
                            Text(challenge.icon, style: const TextStyle(fontSize: 20)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(challenge.completed ? 'Challenge Complete!' : challenge.title,
                                      style: AppTextStyles.labelMd.copyWith(
                                          color: challenge.completed ? AppColors.secondary : AppColors.primary)),
                                  const SizedBox(height: 4),
                                  ProgressBar(
                                    value: challenge.progressFraction,
                                    height: 6,
                                    label: '${challenge.progress}/${challenge.target}',
                                    color: challenge.completed ? AppColors.secondary : AppColors.primary,
                                  ),
                                ],
                              ),
                            ),
                            if (challenge.completed) XpBadge(xp: challenge.rewardXP),
                          ],
                        ),
                      ),
                  ],
                  const Spacer(flex: 2),
                  AppButton(
                    label: 'Continue',
                    height: 56,
                    onPressed: () {
                      HapticFeedback.heavyImpact();
                      Navigator.of(context).pop();
                    },
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 10),
        Expanded(child: Text(label, style: AppTextStyles.bodyMd.copyWith(color: AppColors.onSurfaceVariant))),
        Text(value, style: AppTextStyles.bodyMd.copyWith(color: color, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _RankedUpBanner extends StatelessWidget {
  final FocusRank rank;
  const _RankedUpBanner({required this.rank});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [rank.color.withValues(alpha: 0.2), rank.color.withValues(alpha: 0.08)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: rank.color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(rank.icon, style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Rank Up!', style: AppTextStyles.labelMd.copyWith(color: rank.color)),
              Text('You are now ${rank.title}', style: AppTextStyles.bodySm.copyWith(color: rank.color.withValues(alpha: 0.8))),
            ],
          ),
        ],
      ),
    );
  }
}
