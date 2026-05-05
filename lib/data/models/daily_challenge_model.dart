import 'package:hive/hive.dart';

part 'daily_challenge_model.g.dart';

@HiveType(typeId: 7)
class DailyChallengeModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String type;

  @HiveField(2)
  final int target;

  @HiveField(3)
  int progress;

  @HiveField(4)
  bool completed;

  @HiveField(5)
  final int rewardXP;

  @HiveField(6)
  final DateTime date;

  DailyChallengeModel({
    required this.id,
    required this.type,
    required this.target,
    this.progress = 0,
    this.completed = false,
    required this.rewardXP,
    required this.date,
  });

  String get title {
    switch (type) {
      case 'sessionsCount':
        return 'Complete $target focus session${target > 1 ? 's' : ''}';
      case 'totalMinutes':
        return 'Focus for $target minutes';
      case 'completeMissions':
        return 'Complete $target mission${target > 1 ? 's' : ''}';
      case 'perfectFocus':
        return 'Achieve 100% focus score';
      default:
        return 'Daily Challenge';
    }
  }

  String get icon {
    switch (type) {
      case 'sessionsCount':
        return '🎯';
      case 'totalMinutes':
        return '⏱️';
      case 'completeMissions':
        return '🏆';
      case 'perfectFocus':
        return '💎';
      default:
        return '📅';
    }
  }

  double get progressFraction => target > 0 ? (progress / target).clamp(0.0, 1.0) : 0.0;
}
