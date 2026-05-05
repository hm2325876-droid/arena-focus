import 'package:uuid/uuid.dart';

class IdGenerator {
  IdGenerator._();

  static const _uuid = Uuid();

  static String generateSessionId() => _uuid.v4();

  static String generateMissionId() => _uuid.v4();
}
