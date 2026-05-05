import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/local_storage.dart';
import '../../data/models/daily_challenge_model.dart';

final dailyChallengeProvider =
    NotifierProvider<DailyChallengeNotifier, DailyChallengeModel?>(
  DailyChallengeNotifier.new,
);

class DailyChallengeNotifier extends Notifier<DailyChallengeModel?> {
  @override
  DailyChallengeModel? build() {
    _checkDate();
    return _loadToday();
  }

  void _checkDate() {
    final stats = LocalStorage.stats;
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final lastActive = DateTime(
      stats.lastActiveDate.year,
      stats.lastActiveDate.month,
      stats.lastActiveDate.day,
    );

    if (lastActive.isBefore(todayDate)) {
      final diff = todayDate.difference(lastActive).inDays;
      if (diff > 1) {
        stats.dailyChallengeStreak = 0;
        LocalStorage.saveStats(stats);
      }
    }
  }

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  DailyChallengeModel? _loadToday() {
    final key = _todayKey();
    final existing = LocalStorage.getDailyChallenge(key);
    if (existing != null && _isSameDay(existing.date, DateTime.now())) {
      return existing;
    }
    return _generate();
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  DailyChallengeModel _generate() {
    final stats = LocalStorage.stats;
    final rng = Random();
    final types = ['sessionsCount', 'totalMinutes', 'completeMissions', 'perfectFocus'];
    final type = types[rng.nextInt(types.length)];

    int target;
    int baseXP;

    switch (type) {
      case 'sessionsCount':
        target = _chooseTarget([1, 3, 5], stats.level);
        baseXP = target * 30;
        break;
      case 'totalMinutes':
        target = _chooseTarget([25, 60, 120], stats.level);
        baseXP = target * 2;
        break;
      case 'completeMissions':
        target = _chooseTarget([1, 2, 3], stats.level);
        baseXP = target * 50;
        break;
      case 'perfectFocus':
        target = 1;
        baseXP = 80;
        break;
      default:
        target = 1;
        baseXP = 30;
    }

    final levelMultiplier = 1.0 + (stats.level - 1) * 0.05;
    final rewardXP = (baseXP * levelMultiplier).round();

    final challenge = DailyChallengeModel(
      id: _todayKey(),
      type: type,
      target: target,
      progress: 0,
      completed: false,
      rewardXP: rewardXP,
      date: DateTime.now(),
    );

    LocalStorage.saveDailyChallenge(challenge);
    return challenge;
  }

  int _chooseTarget(List<int> options, int level) {
    if (level >= 15) return options[2];
    if (level >= 6) return options[1];
    return options[0];
  }

  void updateProgress({
    int? sessionsToday,
    int? totalMinutesToday,
    int? missionsCompletedToday,
    bool? hadPerfectFocus,
  }) {
    final challenge = _loadToday();
    if (challenge == null || challenge.completed) return;

    switch (challenge.type) {
      case 'sessionsCount':
        if (sessionsToday != null) challenge.progress = sessionsToday;
        break;
      case 'totalMinutes':
        if (totalMinutesToday != null) challenge.progress = totalMinutesToday;
        break;
      case 'completeMissions':
        if (missionsCompletedToday != null) challenge.progress = missionsCompletedToday;
        break;
      case 'perfectFocus':
        if (hadPerfectFocus == true) challenge.progress = 1;
        break;
    }

    if (challenge.progress >= challenge.target) {
      challenge.completed = true;
      _onComplete(challenge);
    }

    LocalStorage.saveDailyChallenge(challenge);
    state = challenge;
  }

  void _onComplete(DailyChallengeModel challenge) {
    final stats = LocalStorage.stats;
    stats.totalXP += challenge.rewardXP;
    stats.level = (stats.totalXP / 100).floor() + 1;
    stats.dailyChallengeStreak += 1;
    LocalStorage.saveStats(stats);
  }

  Duration get timeRemaining {
    final now = DateTime.now();
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);
    return endOfDay.difference(now);
  }

  void refresh() {
    state = _loadToday();
  }
}
