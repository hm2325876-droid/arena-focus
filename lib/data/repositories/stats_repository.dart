import 'dart:math';
import '../../core/utils/xp_calculator.dart';
import '../datasources/local_storage.dart';
import '../models/user_stats_model.dart';

class StatsRepository {
  UserStatsModel get stats => LocalStorage.stats;

  Future<void> updateOnSessionComplete({
    required int xpEarned,
    required int completedSeconds,
    required DateTime sessionDate,
  }) async {
    final s = stats;

    s.totalXP += xpEarned;
    s.totalSessions++;
    s.totalFocusSeconds += completedSeconds;
    s.totalPenaltySeconds += 0;

    final newLevel = XpCalculator.calculateLevel(s.totalXP);
    s.level = newLevel;

    _updateStreak(s, sessionDate);

    final dateKey = _dateKey(sessionDate);
    s.dailyXP.update(dateKey, (v) => v + xpEarned, ifAbsent: () => xpEarned);

    if (!s.activeDays.any((d) => _sameDay(d, sessionDate))) {
      s.activeDays.add(sessionDate);
    }

    s.lastActiveDate = sessionDate;

    await LocalStorage.saveStats(s);
  }

  void _updateStreak(UserStatsModel s, DateTime sessionDate) {
    final lastDate = s.lastActiveDate;
    if (lastDate.year == 2000) {
      s.currentStreak = 1;
      s.longestStreak = max(s.longestStreak, s.currentStreak);
      return;
    }

    final difference = sessionDate.difference(lastDate).inDays;

    if (difference == 0) {
      return;
    } else if (difference == 1) {
      s.currentStreak++;
      s.longestStreak = max(s.longestStreak, s.currentStreak);
    } else {
      s.currentStreak = 1;
    }
  }

  String _dateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  bool _sameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  Map<String, int> getXpLast7Days() {
    final result = <String, int>{};
    final now = DateTime.now();
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final key = _dateKey(date);
      result[key] = stats.dailyXP[key] ?? 0;
    }
    return result;
  }

  Future<void> save() async {
    await LocalStorage.saveStats(stats);
  }
}
