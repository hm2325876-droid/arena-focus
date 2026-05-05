import 'package:hive/hive.dart';

part 'session_model.g.dart';

@HiveType(typeId: 0)
class SessionModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime startedAt;

  @HiveField(2)
  final DateTime? endedAt;

  @HiveField(3)
  final int targetMinutes;

  @HiveField(4)
  final int completedSeconds;

  @HiveField(5)
  final int penaltySeconds;

  @HiveField(6)
  final double focusScore;

  @HiveField(7)
  final int xpEarned;

  @HiveField(8)
  final int sessionTypeIndex;

  SessionModel({
    required this.id,
    required this.startedAt,
    this.endedAt,
    required this.targetMinutes,
    required this.completedSeconds,
    required this.penaltySeconds,
    required this.focusScore,
    required this.xpEarned,
    required this.sessionTypeIndex,
  });
}
