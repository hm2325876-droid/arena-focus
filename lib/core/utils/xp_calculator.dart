import 'dart:math';

class XpCalculator {
  XpCalculator._();

  static double calculateXP({
    required int completedSeconds,
    required double focusScore,
    required int streakDays,
    required int userLevel,
  }) {
    final focusMinutes = completedSeconds / 60.0;
    final focusMultiplier = 1.0 + focusScore.clamp(0.0, 1.0);
    final streakMultiplier = 1.0 + min(streakDays, 30) / 50.0;
    final levelBonus = 1.0 + userLevel / 100.0;

    final xp = focusMinutes * focusMultiplier * streakMultiplier * levelBonus;
    return xp.ceilToDouble();
  }

  static int calculateLevel(int totalXP) {
    if (totalXP < 100) return 1;
    return (sqrt(totalXP / 100)).floor() + 1;
  }

  static int xpForNextLevel(int currentLevel) {
    return currentLevel * currentLevel * 100;
  }

  static int totalXpForLevel(int level) {
    int total = 0;
    for (int i = 1; i < level; i++) {
      total += i * i * 100;
    }
    return total;
  }

  static double progressToNextLevel(int totalXP, int currentLevel) {
    final currentLevelTotal = totalXpForLevel(currentLevel);
    final xpInCurrentLevel = totalXP - currentLevelTotal;
    final needed = xpForNextLevel(currentLevel);
    return (xpInCurrentLevel / needed).clamp(0.0, 1.0);
  }
}
