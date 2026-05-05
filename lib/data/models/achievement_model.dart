import 'package:hive/hive.dart';
import '../../config/achievement_definitions.dart';

part 'achievement_model.g.dart';

@HiveType(typeId: 2)
class AchievementModel extends HiveObject {
  @HiveField(0)
  final String achievementId;

  @HiveField(1)
  bool unlocked;

  @HiveField(2)
  DateTime? unlockedAt;

  AchievementModel({
    required this.achievementId,
    this.unlocked = false,
    this.unlockedAt,
  });

  AchievementDefinition? get definition =>
      AchievementDefinitions.getById(achievementId);
}
