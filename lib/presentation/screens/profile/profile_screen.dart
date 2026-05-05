import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/focus_rank.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/xp_badge.dart';
import '../../../data/datasources/local_storage.dart';
import '../../providers/stats_provider.dart';
import '../../providers/achievements_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(statsProvider);
    final achNotifier = ref.read(achievementsProvider.notifier);
    final sessions = LocalStorage.getRecentSessions(limit: 10);
    final rank = FocusRanks.getRank(stats.level, stats.currentStreak, stats.totalFocusSeconds ~/ 60);
    final nextRank = FocusRanks.getNextRank(stats.level, stats.currentStreak, stats.totalFocusSeconds ~/ 60);

    return Scaffold(
      appBar: AppBar(title: const Text('FOCUS ARENA'), centerTitle: true),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              // Avatar + Rank
              Center(
                child: Column(
                  children: [
                    Stack(
                      children: [
                        Container(
                          width: 80, height: 80,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: [rank.color, rank.color.withValues(alpha: 0.6)]),
                            shape: BoxShape.circle,
                            boxShadow: [BoxShadow(color: rank.color.withValues(alpha: 0.3), blurRadius: 16, offset: const Offset(0, 4))],
                          ),
                          child: Center(child: Text(rank.icon, style: const TextStyle(fontSize: 36))),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(rank.title, style: AppTextStyles.headlineMd.copyWith(color: rank.color)),
                    const SizedBox(height: 4),
                    Text('Level ${stats.level} · ${_formatDuration(stats.totalFocusSeconds)} focused',
                        style: AppTextStyles.bodySm.copyWith(color: AppColors.onSurfaceVariant)),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Next rank progress
              if (nextRank != null)
                AppCard(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Text(nextRank.icon, style: const TextStyle(fontSize: 24)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Next: ${nextRank.title}',
                                style: AppTextStyles.labelMd.copyWith(color: nextRank.color)),
                            Text(nextRank.description,
                                style: AppTextStyles.labelSm.copyWith(color: AppColors.outline)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),
              // Stats
              Row(children: [
                Expanded(child: _StatTile(label: 'Focus Time', value: _formatDuration(stats.totalFocusSeconds))),
                const SizedBox(width: 12),
                Expanded(child: _StatTile(label: 'Sessions', value: '${stats.totalSessions}')),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: _StatTile(label: 'Streak', value: '${stats.currentStreak}d')),
                const SizedBox(width: 12),
                Expanded(child: _StatTile(label: 'Achievements', value: '${achNotifier.unlockedCount}/${achNotifier.totalCount}')),
              ]),
              const SizedBox(height: 24),
              Text('Recent Activity', style: AppTextStyles.headlineSm),
              const SizedBox(height: 12),
              ...sessions.map((s) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: AppCard(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(color: AppColors.surfaceContainer, borderRadius: BorderRadius.circular(8)),
                        child: const Icon(Icons.timer_outlined, color: AppColors.onSurfaceVariant, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('${s.completedSeconds ~/ 60} min session', style: AppTextStyles.bodyMd),
                          Text(DateFormat('MMM d, HH:mm').format(s.startedAt),
                              style: AppTextStyles.labelSm.copyWith(color: AppColors.outline)),
                        ]),
                      ),
                      XpBadge(xp: s.xpEarned),
                    ],
                  ),
                ),
              )),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDuration(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    return '${h}h ${m}m';
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  const _StatTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: AppTextStyles.labelSm.copyWith(color: AppColors.onSurfaceVariant)),
        const SizedBox(height: 6),
        Text(value, style: AppTextStyles.headlineMd.copyWith(color: AppColors.primary)),
      ]),
    );
  }
}
