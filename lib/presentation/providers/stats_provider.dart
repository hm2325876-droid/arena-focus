import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/local_storage.dart';
import '../../data/models/user_stats_model.dart';
import '../../data/repositories/session_repository.dart';
import '../../data/repositories/stats_repository.dart';
import '../../data/repositories/achievement_repository.dart';
import 'missions_provider.dart';
import 'active_mission_provider.dart';
import 'daily_challenge_provider.dart';

final statsProvider = NotifierProvider<StatsNotifier, UserStatsModel>(
  StatsNotifier.new,
);

class StatsNotifier extends Notifier<UserStatsModel> {
  late final SessionRepository _sessionRepo = SessionRepository();
  late final StatsRepository _statsRepo = StatsRepository();
  late final AchievementRepository _achRepo = AchievementRepository();

  @override
  UserStatsModel build() {
    _checkMidnightReset();
    return LocalStorage.stats;
  }

  void _checkMidnightReset() {
    final stats = LocalStorage.stats;
    if (stats.lastActiveDate.year == 2000) return;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final lastActive = DateTime(
      stats.lastActiveDate.year,
      stats.lastActiveDate.month,
      stats.lastActiveDate.day,
    );

    if (lastActive.isBefore(today)) {
      final diff = today.difference(lastActive).inDays;
      if (diff > 1) {
        stats.currentStreak = 0;
        _statsRepo.save();
        state = stats;
      }
    }
  }

  Future<void> completeSession({
    required int completedSeconds,
    required int targetSeconds,
    required DateTime startedAt,
  }) async {
    final stats = LocalStorage.stats;

    final session = _sessionRepo.completeSession(
      completedSeconds: completedSeconds,
      targetSeconds: targetSeconds,
      userLevel: stats.level,
      streakDays: stats.currentStreak,
      startedAt: startedAt,
    );

    if (session == null) return;

    await _statsRepo.updateOnSessionComplete(
      xpEarned: session.xpEarned,
      completedSeconds: completedSeconds,
      sessionDate: startedAt,
    );

    final updatedStats = LocalStorage.stats;

    _achRepo.checkNewAchievements(
      stats: updatedStats,
      lastSessionStart: startedAt,
      lastFocusScore: session.focusScore,
      lastTargetMinutes: targetSeconds ~/ 60,
    );

    ref
        .read(missionsProvider.notifier)
        .checkProgress(
          sessionsToday: _sessionsToday(startedAt),
          totalMinutesToday: _totalMinutesToday(startedAt),
          hadPerfectScore: session.focusScore >= 1.0,
          hadEarlyStart: startedAt.hour < 9,
        );

    final activeNotifier = ref.read(activeMissionProvider.notifier);
    activeNotifier.updateProgress(
      focusScore: session.focusScore,
      sessionMinutes: completedSeconds ~/ 60,
      sessionStartedAt: startedAt,
    );

    await _processMissionRewards(updatedStats, activeNotifier);

    ref.read(dailyChallengeProvider.notifier).updateProgress(
      sessionsToday: _sessionsToday(startedAt),
      totalMinutesToday: _totalMinutesToday(startedAt),
      missionsCompletedToday: updatedStats.missionsCompleted,
      hadPerfectFocus: session.focusScore >= 1.0,
    );

    state = LocalStorage.stats;
  }

  Future<void> _processMissionRewards(
    UserStatsModel stats,
    ActiveMissionNotifier activeNotifier,
  ) async {
    final newlyCompleted = activeNotifier.completedMissions;
    final newlyFailed = activeNotifier.failedMissions;

    int bonusXP = 0;
    int newlyCompletedThisTick = 0;

    for (final m in newlyCompleted) {
      if (m.status == 'completed' && m.progress >= m.target && m.rewardXP > 0) {
        final scaled = activeNotifier.calculateScaledXP(m, stats.level);
        bonusXP += scaled;
        newlyCompletedThisTick++;
      }
    }

    if (newlyCompletedThisTick > 0) {
      stats.missionsCompleted += newlyCompletedThisTick;
    }

    if (newlyFailed.isNotEmpty) {
      stats.missionsFailed += newlyFailed.length;
    }

    if (bonusXP > 0) {
      stats.totalXP += bonusXP;
      stats.missionXPEarned += bonusXP;
      stats.level = (stats.totalXP / 100).floor() + 1;
      await LocalStorage.saveStats(stats);
    }
  }

  void onSessionAbandoned() {
    ref.read(activeMissionProvider.notifier).onSessionAbandoned();
  }

  int _sessionsToday(DateTime date) {
    final key =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final sessions = LocalStorage.getAllSessions();
    return sessions
        .where(
          (s) =>
              '${s.startedAt.year}-${s.startedAt.month.toString().padLeft(2, '0')}-${s.startedAt.day.toString().padLeft(2, '0')}' ==
              key,
        )
        .length;
  }

  int _totalMinutesToday(DateTime date) {
    final key =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final sessions = LocalStorage.getAllSessions();
    int total = 0;
    for (final s in sessions) {
      final skey =
          '${s.startedAt.year}-${s.startedAt.month.toString().padLeft(2, '0')}-${s.startedAt.day.toString().padLeft(2, '0')}';
      if (skey == key) {
        total += s.completedSeconds;
      }
    }
    return total ~/ 60;
  }

  void refresh() {
    state = LocalStorage.stats;
  }
}
