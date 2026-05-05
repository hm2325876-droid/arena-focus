import 'package:hive/hive.dart';

part 'custom_mission_model.g.dart';

@HiveType(typeId: 5)
class CustomMissionModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String type;

  @HiveField(3)
  final int target;

  @HiveField(4)
  final int rewardXP;

  @HiveField(5)
  final DateTime createdAt;

  @HiveField(6)
  final String? parentMissionId;

  CustomMissionModel({
    required this.id,
    required this.title,
    required this.type,
    required this.target,
    required this.rewardXP,
    required this.createdAt,
    this.parentMissionId,
  });
}
