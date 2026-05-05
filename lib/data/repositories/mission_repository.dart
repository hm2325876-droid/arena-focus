import 'dart:math';
import '../../config/mission_definitions.dart';
import '../models/daily_mission_model.dart';

class MissionRepository {
  static List<DailyMissionModel> generateDailyMissions() {
    final pool = MissionDefinitions.getDailyPool();
    return pool.map((def) {
      return DailyMissionModel(
        missionId: def.id,
        target: def.targetValue,
        progress: 0,
        completed: false,
        rewardXP: def.rewardXP,
      );
    }).toList();
  }

  void checkProgress({
    required List<DailyMissionModel> missions,
    int? sessionsToday,
    int? totalMinutesToday,
    bool? hadPerfectScore,
    bool? hadEarlyStart,
  }) {
    for (final mission in missions) {
      if (mission.completed) continue;

      final def = MissionDefinitions.getById(mission.missionId);
      if (def == null) continue;

      int newProgress = mission.progress;

      switch (def.conditionType) {
        case MissionCondition.sessionsCount:
          if (sessionsToday != null) newProgress = sessionsToday;
          break;
        case MissionCondition.totalMinutes:
          if (totalMinutesToday != null) newProgress = totalMinutesToday;
          break;
        case MissionCondition.perfectScore:
          if (hadPerfectScore == true) newProgress = mission.target;
          break;
        case MissionCondition.earlyStart:
          if (hadEarlyStart == true) newProgress = mission.target;
          break;
      }

      mission.progress = min(newProgress, mission.target);
      if (mission.progress >= mission.target) {
        mission.completed = true;
      }
    }
  }

  bool areAllMissionsComplete(List<DailyMissionModel> missions) {
    return missions.every((m) => m.completed);
  }
}
