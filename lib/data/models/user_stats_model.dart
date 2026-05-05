import 'package:hive/hive.dart';

part 'user_stats_model.g.dart';

@HiveType(typeId: 1)
class UserStatsModel extends HiveObject {
  @HiveField(0)
  int totalXP;

  @HiveField(1)
  int level;

  @HiveField(2)
  int currentStreak;

  @HiveField(3)
  int longestStreak;

  @HiveField(4)
  int totalSessions;

  @HiveField(5)
  int totalFocusSeconds;

  @HiveField(6)
  int totalPenaltySeconds;

  @HiveField(7)
  DateTime lastActiveDate;

  @HiveField(8)
  Map<String, int> dailyXP;

  @HiveField(9)
  List<DateTime> activeDays;

  @HiveField(10)
  int missionsCompleted;

  @HiveField(11)
  int missionsFailed;

  @HiveField(12)
  int missionXPEarned;

  @HiveField(13)
  int dailyChallengeStreak;

  @HiveField(14)
  int loginStreak;

  @HiveField(15)
  DateTime? lastLoginDate;

  @HiveField(16)
  bool hasActiveXpBoost;

  @HiveField(17)
  int xpBoostMultiplier;

  @HiveField(18)
  DateTime? xpBoostExpiry;

  @HiveField(19)
  int streakFreezeAvailable;

  UserStatsModel({
    this.totalXP = 0,
    this.level = 1,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.totalSessions = 0,
    this.totalFocusSeconds = 0,
    this.totalPenaltySeconds = 0,
    required this.lastActiveDate,
    Map<String, int>? dailyXP,
    List<DateTime>? activeDays,
    this.missionsCompleted = 0,
    this.missionsFailed = 0,
    this.missionXPEarned = 0,
    this.dailyChallengeStreak = 0,
    this.loginStreak = 0,
    this.lastLoginDate,
    this.hasActiveXpBoost = false,
    this.xpBoostMultiplier = 1,
    this.xpBoostExpiry,
    this.streakFreezeAvailable = 0,
  })  : dailyXP = dailyXP ?? {},
        activeDays = activeDays ?? [];
}
