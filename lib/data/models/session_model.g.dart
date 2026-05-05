// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_model.dart';

class SessionModelAdapter extends TypeAdapter<SessionModel> {
  @override
  final int typeId = 0;

  @override
  SessionModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < numOfFields; i++) {
      final key = reader.readByte();
      final value = reader.read();
      fields[key] = value;
    }
    return SessionModel(
      id: fields[0] as String,
      startedAt: fields[1] as DateTime,
      endedAt: fields[2] as DateTime?,
      targetMinutes: fields[3] as int,
      completedSeconds: fields[4] as int,
      penaltySeconds: fields[5] as int,
      focusScore: fields[6] as double,
      xpEarned: fields[7] as int,
      sessionTypeIndex: fields[8] as int,
    );
  }

  @override
  void write(BinaryWriter writer, SessionModel obj) {
    writer.writeByte(9);
    writer.writeByte(0);
    writer.write(obj.id);
    writer.writeByte(1);
    writer.write(obj.startedAt);
    writer.writeByte(2);
    writer.write(obj.endedAt);
    writer.writeByte(3);
    writer.write(obj.targetMinutes);
    writer.writeByte(4);
    writer.write(obj.completedSeconds);
    writer.writeByte(5);
    writer.write(obj.penaltySeconds);
    writer.writeByte(6);
    writer.write(obj.focusScore);
    writer.writeByte(7);
    writer.write(obj.xpEarned);
    writer.writeByte(8);
    writer.write(obj.sessionTypeIndex);
  }
}
