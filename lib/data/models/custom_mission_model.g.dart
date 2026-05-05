// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custom_mission_model.dart';

class CustomMissionModelAdapter extends TypeAdapter<CustomMissionModel> {
  @override
  final int typeId = 5;

  @override
  CustomMissionModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < numOfFields; i++) {
      final key = reader.readByte();
      final value = reader.read();
      fields[key] = value;
    }
    return CustomMissionModel(
      id: fields[0] as String,
      title: fields[1] as String,
      type: fields[2] as String,
      target: fields[3] as int,
      rewardXP: fields[4] as int,
      createdAt: fields[5] as DateTime,
      parentMissionId: fields[6] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, CustomMissionModel obj) {
    writer.writeByte(7);
    writer.writeByte(0);
    writer.write(obj.id);
    writer.writeByte(1);
    writer.write(obj.title);
    writer.writeByte(2);
    writer.write(obj.type);
    writer.writeByte(3);
    writer.write(obj.target);
    writer.writeByte(4);
    writer.write(obj.rewardXP);
    writer.writeByte(5);
    writer.write(obj.createdAt);
    writer.writeByte(6);
    writer.write(obj.parentMissionId);
  }
}
