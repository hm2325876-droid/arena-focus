import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class FocusRank {
  final String id;
  final String title;
  final String subtitle;
  final String description;
  final int minLevel;
  final int minStreak;
  final int minTotalMinutes;
  final Color color;
  final String icon;

  const FocusRank({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.minLevel,
    required this.minStreak,
    required this.minTotalMinutes,
    required this.color,
    required this.icon,
  });
}

class FocusRanks {
  FocusRanks._();

  static const List<FocusRank> all = [
    FocusRank(
      id: 'beginner',
      title: 'Beginner',
      subtitle: 'Starting the journey',
      description: 'Focusing is a skill. Every session builds it.',
      minLevel: 1,
      minStreak: 0,
      minTotalMinutes: 0,
      color: Color(0xFF958EA0),
      icon: '🌱',
    ),
    FocusRank(
      id: 'grinder',
      title: 'Grinder',
      subtitle: 'Building consistency',
      description: 'Consistent effort day after day.',
      minLevel: 5,
      minStreak: 7,
      minTotalMinutes: 600,
      color: Color(0xFFD0BCFF),
      icon: '⚡',
    ),
    FocusRank(
      id: 'deep_worker',
      title: 'Deep Worker',
      subtitle: 'Master of flow',
      description: 'You enter flow states regularly.',
      minLevel: 12,
      minStreak: 14,
      minTotalMinutes: 3000,
      color: Color(0xFF4EDEA3),
      icon: '🎯',
    ),
    FocusRank(
      id: 'focus_master',
      title: 'Focus Master',
      subtitle: 'Elite concentration',
      description: 'Few can match your discipline.',
      minLevel: 25,
      minStreak: 30,
      minTotalMinutes: 10000,
      color: const Color(0xFFFFD600),
      icon: '🔥',
    ),
    FocusRank(
      id: 'legend',
      title: 'Legend',
      subtitle: 'Living legend',
      description: 'An inspiration to all who seek focus.',
      minLevel: 50,
      minStreak: 60,
      minTotalMinutes: 30000,
      color: const Color(0xFFFF5252),
      icon: '👑',
    ),
  ];

  static FocusRank getRank(int level, int streak, int totalMinutes) {
    FocusRank result = all[0];
    for (final r in all) {
      if (level >= r.minLevel &&
          streak >= r.minStreak &&
          totalMinutes >= r.minTotalMinutes) {
        result = r;
      }
    }
    return result;
  }

  static FocusRank? getNextRank(int level, int streak, int totalMinutes) {
    for (final r in all) {
      if (level < r.minLevel || streak < r.minStreak || totalMinutes < r.minTotalMinutes) {
        return r;
      }
    }
    return null;
  }
}

class FocusRankBadge extends StatelessWidget {
  final FocusRank rank;
  final bool compact;

  const FocusRankBadge({super.key, required this.rank, this.compact = false});

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: rank.color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(100),
          border: Border.all(color: rank.color.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(rank.icon, style: const TextStyle(fontSize: 12)),
            const SizedBox(width: 4),
            Text(rank.title, style: TextStyle(
              color: rank.color, fontSize: 11, fontWeight: FontWeight.w700,
            )),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [rank.color.withValues(alpha: 0.12), rank.color.withValues(alpha: 0.05)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: rank.color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(
              color: rank.color.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(child: Text(rank.icon, style: const TextStyle(fontSize: 24))),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(rank.title, style: AppTextStyles.headlineSm.copyWith(color: rank.color)),
                    const SizedBox(width: 8),
                    Text(rank.subtitle, style: AppTextStyles.labelSm.copyWith(color: rank.color.withValues(alpha: 0.7))),
                  ],
                ),
                const SizedBox(height: 2),
                Text(rank.description, style: AppTextStyles.bodySm.copyWith(color: AppColors.onSurfaceVariant)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
