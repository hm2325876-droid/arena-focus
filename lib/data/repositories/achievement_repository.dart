import '../../config/achievement_definitions.dart';
import '../datasources/local_storage.dart';
import '../models/achievement_model.dart';
import '../models/user_stats_model.dart';

class AchievementRepository {
  List<AchievementModel> getAll() => LocalStorage.getAllAchievements();

  List<String> checkNewAchievements({
    required UserStatsModel stats,
    required DateTime? lastSessionStart,
    required double? lastFocusScore,
    required int? lastTargetMinutes,
  }) {
    final newlyUnlocked = <String>[];

    for (final def in AchievementDefinitions.all) {
      final ach = LocalStorage.getAchievement(def.id);
      if (ach == null) {
        final newAch = AchievementModel(
          achievementId: def.id,
          unlocked: false,
          unlockedAt: null,
        );
        LocalStorage.saveAchievement(def.id, newAch);
      }
    }

    for (final ach in getAll()) {
      if (ach.unlocked) continue;

      final def = AchievementDefinitions.getById(ach.achievementId);
      if (def == null) continue;

      final conditionMet = _checkCondition(
        def: def,
        stats: stats,
        lastSessionStart: lastSessionStart,
        lastFocusScore: lastFocusScore,
        lastTargetMinutes: lastTargetMinutes,
      );

      if (conditionMet) {
        ach.unlocked = true;
        ach.unlockedAt = DateTime.now();
        LocalStorage.saveAchievement(ach.achievementId, ach);
        newlyUnlocked.add(def.id);
      }
    }

    return newlyUnlocked;
  }

  bool _checkCondition({
    required AchievementDefinition def,
    required UserStatsModel stats,
    DateTime? lastSessionStart,
    double? lastFocusScore,
    int? lastTargetMinutes,
  }) {
    switch (def.conditionType) {
      case AchievementCondition.totalSessions:
        return stats.totalSessions >= def.conditionValue;
      case AchievementCondition.streak:
        return stats.currentStreak >= def.conditionValue;
      case AchievementCondition.level:
        return stats.level >= def.conditionValue;
      case AchievementCondition.totalFocusMinutes:
        return stats.totalFocusSeconds >= def.conditionValue * 60;
      case AchievementCondition.earlyBird:
        return lastSessionStart != null && lastSessionStart.hour < 8;
      case AchievementCondition.nightOwl:
        return lastSessionStart != null && lastSessionStart.hour >= 22;
      case AchievementCondition.marathon:
        return lastTargetMinutes != null &&
            lastTargetMinutes >= def.conditionValue;
      case AchievementCondition.focusMaster:
        return lastFocusScore != null && lastFocusScore >= 1.0;
      case AchievementCondition.allMissions:
        return false;
    }
  }

  int get unlockedCount => getAll().where((a) => a.unlocked).length;
  int get totalCount => AchievementDefinitions.all.length;
}
