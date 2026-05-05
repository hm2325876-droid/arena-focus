// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'active_mission_model.dart';

class ActiveMissionModelAdapter extends TypeAdapter<ActiveMissionModel> {
  @override
  final int typeId = 6;

  @override
  ActiveMissionModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < numOfFields; i++) {
      final key = reader.readByte();
      final value = reader.read();
      fields[key] = value;
    }
    return ActiveMissionModel(
      id: fields[0] as String,
      missionId: fields[1] as String,
      title: fields[2] as String,
      type: fields[3] as String,
      target: fields[4] as int,
      progress: fields[5] as int? ?? 0,
      rewardXP: fields[6] as int,
      status: fields[7] as String? ?? 'active',
      startedAt: fields[8] as DateTime,
      difficulty: fields[9] as String? ?? 'medium',
      failedCount: fields[10] as int? ?? 0,
      completedAt: fields[11] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, ActiveMissionModel obj) {
    writer.writeByte(12);
    writer.writeByte(0);
    writer.write(obj.id);
    writer.writeByte(1);
    writer.write(obj.missionId);
    writer.writeByte(2);
    writer.write(obj.title);
    writer.writeByte(3);
    writer.write(obj.type);
    writer.writeByte(4);
    writer.write(obj.target);
    writer.writeByte(5);
    writer.write(obj.progress);
    writer.writeByte(6);
    writer.write(obj.rewardXP);
    writer.writeByte(7);
    writer.write(obj.status);
    writer.writeByte(8);
    writer.write(obj.startedAt);
    writer.writeByte(9);
    writer.write(obj.difficulty);
    writer.writeByte(10);
    writer.write(obj.failedCount);
    writer.writeByte(11);
    writer.write(obj.completedAt);
  }
}
