import '../../core/utils/id_generator.dart';
import '../../core/utils/xp_calculator.dart';
import '../datasources/local_storage.dart';
import '../models/session_model.dart';

class SessionRepository {
  SessionModel? completeSession({
    required int completedSeconds,
    required int targetSeconds,
    required int userLevel,
    required int streakDays,
    required DateTime startedAt,
  }) {
    final focusScore = _calculateFocusScore(
      completedSeconds: completedSeconds,
      targetSeconds: targetSeconds,
    );

    final xp = XpCalculator.calculateXP(
      completedSeconds: completedSeconds,
      focusScore: focusScore,
      streakDays: streakDays,
      userLevel: userLevel,
    );

    final session = SessionModel(
      id: IdGenerator.generateSessionId(),
      startedAt: startedAt,
      endedAt: DateTime.now(),
      targetMinutes: targetSeconds ~/ 60,
      completedSeconds: completedSeconds,
      penaltySeconds: 0,
      focusScore: focusScore,
      xpEarned: xp.toInt(),
      sessionTypeIndex: 0,
    );

    LocalStorage.saveSession(session);
    return session;
  }

  double _calculateFocusScore({
    required int completedSeconds,
    required int targetSeconds,
  }) {
    if (targetSeconds <= 0) return 1.0;
    return (completedSeconds / targetSeconds).clamp(0.0, 1.0);
  }
}
