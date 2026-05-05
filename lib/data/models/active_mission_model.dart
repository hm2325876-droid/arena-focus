import 'package:hive/hive.dart';

part 'active_mission_model.g.dart';

@HiveType(typeId: 6)
class ActiveMissionModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String missionId;

  @HiveField(2)
  final String title;

  @HiveField(3)
  final String type;

  @HiveField(4)
  final int target;

  @HiveField(5)
  int progress;

  @HiveField(6)
  final int rewardXP;

  @HiveField(7)
  String status;

  @HiveField(8)
  final DateTime startedAt;

  @HiveField(9)
  final String difficulty;

  @HiveField(10)
  int failedCount;

  @HiveField(11)
  DateTime? completedAt;

  ActiveMissionModel({
    required this.id,
    required this.missionId,
    required this.title,
    required this.type,
    required this.target,
    this.progress = 0,
    required this.rewardXP,
    this.status = 'active',
    required this.startedAt,
    this.difficulty = 'medium',
    this.failedCount = 0,
    this.completedAt,
  });

  double get progressFraction => target > 0 ? progress / target : 0.0;
}
