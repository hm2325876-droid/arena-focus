import 'package:hive/hive.dart';
import '../../config/mission_definitions.dart';

part 'daily_mission_model.g.dart';

@HiveType(typeId: 3)
class DailyMissionModel extends HiveObject {
  @HiveField(0)
  final String missionId;

  @HiveField(1)
  final int target;

  @HiveField(2)
  int progress;

  @HiveField(3)
  bool completed;

  @HiveField(4)
  final int rewardXP;

  DailyMissionModel({
    required this.missionId,
    required this.target,
    this.progress = 0,
    this.completed = false,
    this.rewardXP = 0,
  });

  MissionDefinition? get definition => MissionDefinitions.getById(missionId);
}
