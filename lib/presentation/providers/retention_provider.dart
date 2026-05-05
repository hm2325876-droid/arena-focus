import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/local_storage.dart';
import '../../data/models/user_stats_model.dart';

final retentionProvider = NotifierProvider<RetentionNotifier, RetentionState>(
  RetentionNotifier.new,
);

class RetentionState {
  final bool showLoginReward;
  final int loginStreak;
  final int loginRewardXP;
  final bool showComeback;
  final int comebackXP;
  final String? nudge;

  const RetentionState({
    this.showLoginReward = false,
    this.loginStreak = 0,
    this.loginRewardXP = 0,
    this.showComeback = false,
    this.comebackXP = 0,
    this.nudge,
  });
}

class RetentionNotifier extends Notifier<RetentionState> {
  static const List<int> _loginRewards = [20, 30, 50, 75, 100, 150, 200];

  @override
  RetentionState build() {
    return const RetentionState();
  }

  Future<void> checkOnAppOpen() async {
    final stats = LocalStorage.stats;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    bool showLoginReward = false;
    bool showComeback = false;
    int loginRewardXP = 0;
    int comebackXP = 0;
    String? nudge;

    // --- COMEBACK BONUS ---
    final lastActive = DateTime(
      stats.lastActiveDate.year,
      stats.lastActiveDate.month,
      stats.lastActiveDate.day,
    );
    final daysSinceActive = today.difference(lastActive).inDays;
    if (daysSinceActive >= 2 && stats.lastActiveDate.year != 2000) {
      showComeback = true;
      comebackXP = (50 * stats.level).clamp(50, 500);
      stats.totalXP += comebackXP;
      stats.level = (stats.totalXP / 100).floor() + 1;
      stats.hasActiveXpBoost = true;
      stats.xpBoostMultiplier = 2;
      stats.xpBoostExpiry = now.add(const Duration(hours: 24));
      await LocalStorage.saveStats(stats);
    }

    // --- DAILY LOGIN REWARD ---
    if (stats.lastLoginDate == null) {
      stats.loginStreak = 1;
      showLoginReward = true;
      loginRewardXP = _loginRewards[0];
    } else {
      final lastLogin = DateTime(
        stats.lastLoginDate!.year,
        stats.lastLoginDate!.month,
        stats.lastLoginDate!.day,
      );
      final diff = today.difference(lastLogin).inDays;

      if (diff == 0) {
        // Already logged in today, no reward
      } else if (diff == 1) {
        stats.loginStreak = (stats.loginStreak + 1).clamp(1, 7);
        showLoginReward = true;
        loginRewardXP = _loginRewards[stats.loginStreak - 1];
      } else {
        // Missed a day → reset
        stats.loginStreak = 1;
        showLoginReward = true;
        loginRewardXP = _loginRewards[0];
      }
    }

    if (showLoginReward) {
      // Streak freeze on day 7
      if (stats.loginStreak == 7) {
        stats.streakFreezeAvailable += 1;
      }
      stats.totalXP += loginRewardXP;
      stats.level = (stats.totalXP / 100).floor() + 1;
    }

    stats.lastLoginDate = now;
    await LocalStorage.saveStats(stats);

    // --- SMART NUDGE ---
    nudge = _generateNudge(stats, today);

    state = RetentionState(
      showLoginReward: showLoginReward,
      loginStreak: stats.loginStreak,
      loginRewardXP: loginRewardXP,
      showComeback: showComeback,
      comebackXP: comebackXP,
      nudge: nudge,
    );
  }

  String? _generateNudge(UserStatsModel stats, DateTime today) {
    // Check if no session today
    final sessions = LocalStorage.getAllSessions();
    final hadSessionToday = sessions.any((s) {
      final d = DateTime(s.startedAt.year, s.startedAt.month, s.startedAt.day);
      return d == today;
    });
    if (!hadSessionToday) return 'Start a 5-min session now ⚡';

    // Check missions near completion
    final activeMissions = LocalStorage.getAllActiveMissions();
    for (final m in activeMissions) {
      if (m.status == 'active' && m.progress > 0 && m.progress >= m.target * 0.8) {
        return 'Almost done with "${m.title}"! 🔥';
      }
    }

    // Check streak at risk
    if (stats.currentStreak > 0 && !hadSessionToday) {
      final now = DateTime.now();
      if (now.hour >= 20) {
        return 'Don\'t lose your ${stats.currentStreak}-day streak! 🔥';
      }
    }

    return null;
  }

  void dismissNudge() {
    state = RetentionState(
      showLoginReward: state.showLoginReward,
      loginStreak: state.loginStreak,
      loginRewardXP: state.loginRewardXP,
      showComeback: state.showComeback,
      comebackXP: state.comebackXP,
      nudge: null,
    );
  }

  void dismissAll() {
    state = const RetentionState();
  }

  int xpWithBoost(int baseXP) {
    final stats = LocalStorage.stats;
    if (!stats.hasActiveXpBoost) return baseXP;
    final now = DateTime.now();
    if (stats.xpBoostExpiry != null && now.isAfter(stats.xpBoostExpiry!)) {
      stats.hasActiveXpBoost = false;
      stats.xpBoostMultiplier = 1;
      stats.xpBoostExpiry = null;
      LocalStorage.saveStats(stats);
      return baseXP;
    }
    return baseXP * stats.xpBoostMultiplier;
  }
}
