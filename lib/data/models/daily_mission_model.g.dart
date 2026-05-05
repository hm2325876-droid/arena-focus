// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_mission_model.dart';

class DailyMissionModelAdapter extends TypeAdapter<DailyMissionModel> {
  @override
  final int typeId = 3;

  @override
  DailyMissionModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < numOfFields; i++) {
      final key = reader.readByte();
      final value = reader.read();
      fields[key] = value;
    }
    return DailyMissionModel(
      missionId: fields[0] as String,
      target: fields[1] as int,
      progress: fields[2] as int? ?? 0,
      completed: fields[3] as bool? ?? false,
      rewardXP: fields[4] as int? ?? 0,
    );
  }

  @override
  void write(BinaryWriter writer, DailyMissionModel obj) {
    writer.writeByte(5);
    writer.writeByte(0);
    writer.write(obj.missionId);
    writer.writeByte(1);
    writer.write(obj.target);
    writer.writeByte(2);
    writer.write(obj.progress);
    writer.writeByte(3);
    writer.write(obj.completed);
    writer.writeByte(4);
    writer.write(obj.rewardXP);
  }
}
