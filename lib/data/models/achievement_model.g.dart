// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'achievement_model.dart';

class AchievementModelAdapter extends TypeAdapter<AchievementModel> {
  @override
  final int typeId = 2;

  @override
  AchievementModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < numOfFields; i++) {
      final key = reader.readByte();
      final value = reader.read();
      fields[key] = value;
    }
    return AchievementModel(
      achievementId: fields[0] as String,
      unlocked: fields[1] as bool? ?? false,
      unlockedAt: fields[2] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, AchievementModel obj) {
    writer.writeByte(3);
    writer.writeByte(0);
    writer.write(obj.achievementId);
    writer.writeByte(1);
    writer.write(obj.unlocked);
    writer.writeByte(2);
    writer.write(obj.unlockedAt);
  }
}
