// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_stats_model.dart';

class UserStatsModelAdapter extends TypeAdapter<UserStatsModel> {
  @override
  final int typeId = 1;

  @override
  UserStatsModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < numOfFields; i++) {
      final key = reader.readByte();
      final value = reader.read();
      fields[key] = value;
    }
    return UserStatsModel(
      totalXP: fields[0] as int? ?? 0,
      level: fields[1] as int? ?? 1,
      currentStreak: fields[2] as int? ?? 0,
      longestStreak: fields[3] as int? ?? 0,
      totalSessions: fields[4] as int? ?? 0,
      totalFocusSeconds: fields[5] as int? ?? 0,
      totalPenaltySeconds: fields[6] as int? ?? 0,
      lastActiveDate: fields[7] as DateTime? ?? DateTime(2000),
      dailyXP: (fields[8] as Map?)?.cast<String, int>() ?? {},
      activeDays: (fields[9] as List?)?.cast<DateTime>() ?? [],
      missionsCompleted: fields[10] as int? ?? 0,
      missionsFailed: fields[11] as int? ?? 0,
      missionXPEarned: fields[12] as int? ?? 0,
      dailyChallengeStreak: fields[13] as int? ?? 0,
      loginStreak: fields[14] as int? ?? 0,
      lastLoginDate: fields[15] as DateTime?,
      hasActiveXpBoost: fields[16] as bool? ?? false,
      xpBoostMultiplier: fields[17] as int? ?? 1,
      xpBoostExpiry: fields[18] as DateTime?,
      streakFreezeAvailable: fields[19] as int? ?? 0,
    );
  }

  @override
  void write(BinaryWriter writer, UserStatsModel obj) {
    writer.writeByte(20);
    writer.writeByte(0); writer.write(obj.totalXP);
    writer.writeByte(1); writer.write(obj.level);
    writer.writeByte(2); writer.write(obj.currentStreak);
    writer.writeByte(3); writer.write(obj.longestStreak);
    writer.writeByte(4); writer.write(obj.totalSessions);
    writer.writeByte(5); writer.write(obj.totalFocusSeconds);
    writer.writeByte(6); writer.write(obj.totalPenaltySeconds);
    writer.writeByte(7); writer.write(obj.lastActiveDate);
    writer.writeByte(8); writer.write(obj.dailyXP);
    writer.writeByte(9); writer.write(obj.activeDays);
    writer.writeByte(10); writer.write(obj.missionsCompleted);
    writer.writeByte(11); writer.write(obj.missionsFailed);
    writer.writeByte(12); writer.write(obj.missionXPEarned);
    writer.writeByte(13); writer.write(obj.dailyChallengeStreak);
    writer.writeByte(14); writer.write(obj.loginStreak);
    writer.writeByte(15); writer.write(obj.lastLoginDate);
    writer.writeByte(16); writer.write(obj.hasActiveXpBoost);
    writer.writeByte(17); writer.write(obj.xpBoostMultiplier);
    writer.writeByte(18); writer.write(obj.xpBoostExpiry);
    writer.writeByte(19); writer.write(obj.streakFreezeAvailable);
  }
}
