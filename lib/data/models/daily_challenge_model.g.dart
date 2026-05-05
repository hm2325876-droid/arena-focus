// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_challenge_model.dart';

class DailyChallengeModelAdapter extends TypeAdapter<DailyChallengeModel> {
  @override
  final int typeId = 7;

  @override
  DailyChallengeModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < numOfFields; i++) {
      final key = reader.readByte();
      final value = reader.read();
      fields[key] = value;
    }
    return DailyChallengeModel(
      id: fields[0] as String,
      type: fields[1] as String,
      target: fields[2] as int,
      progress: fields[3] as int? ?? 0,
      completed: fields[4] as bool? ?? false,
      rewardXP: fields[5] as int,
      date: fields[6] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, DailyChallengeModel obj) {
    writer.writeByte(7);
    writer.writeByte(0); writer.write(obj.id);
    writer.writeByte(1); writer.write(obj.type);
    writer.writeByte(2); writer.write(obj.target);
    writer.writeByte(3); writer.write(obj.progress);
    writer.writeByte(4); writer.write(obj.completed);
    writer.writeByte(5); writer.write(obj.rewardXP);
    writer.writeByte(6); writer.write(obj.date);
  }
}
