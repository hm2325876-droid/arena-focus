import 'dart:math';

enum Difficulty { easy, medium, hard, epic }

class DifficultyCalculator {
  DifficultyCalculator._();

  static Difficulty calculate(int target, int rewardXP) {
    if (rewardXP <= 0) return Difficulty.easy;
    final ratio = rewardXP / target;

    if (ratio > 10) return Difficulty.epic;
    if (ratio > 5) return Difficulty.hard;
    if (ratio > 2) return Difficulty.medium;
    return Difficulty.easy;
  }

  static String difficultyLabel(Difficulty d) {
    switch (d) {
      case Difficulty.easy:
        return 'Easy';
      case Difficulty.medium:
        return 'Medium';
      case Difficulty.hard:
        return 'Hard';
      case Difficulty.epic:
        return 'Epic';
    }
  }

  static int difficultyOrdinal(Difficulty d) {
    switch (d) {
      case Difficulty.easy:
        return 0;
      case Difficulty.medium:
        return 1;
      case Difficulty.hard:
        return 2;
      case Difficulty.epic:
        return 3;
    }
  }
}

class XpScaler {
  XpScaler._();

  static int scaleXP(int baseXP, int userLevel, String difficulty) {
    final difficultyMultiplier = _difficultyMultiplier(difficulty);
    final levelBonus = 1.0 + (userLevel - 1).clamp(0, 100) * 0.05;
    final scaled = (baseXP * difficultyMultiplier * levelBonus).round();
    return max(scaled, baseXP);
  }

  static double _difficultyMultiplier(String difficulty) {
    switch (difficulty) {
      case 'easy':
        return 1.0;
      case 'medium':
        return 1.5;
      case 'hard':
        return 2.0;
      case 'epic':
        return 3.0;
      default:
        return 1.0;
    }
  }
}
