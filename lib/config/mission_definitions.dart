enum MissionCondition {
  sessionsCount,
  totalMinutes,
  perfectScore,
  earlyStart,
}

class MissionDefinition {
  final String id;
  final String title;
  final String description;
  final MissionCondition conditionType;
  final int targetValue;
  final int rewardXP;
  final String icon;

  const MissionDefinition({
    required this.id,
    required this.title,
    required this.description,
    required this.conditionType,
    required this.targetValue,
    required this.rewardXP,
    required this.icon,
  });
}

class MissionDefinitions {
  MissionDefinitions._();

  static const List<MissionDefinition> all = [
    MissionDefinition(
      id: 'one_session',
      title: 'One Session',
      description: 'Complete 1 focus session',
      conditionType: MissionCondition.sessionsCount,
      targetValue: 1,
      rewardXP: 10,
      icon: '🎯',
    ),
    MissionDefinition(
      id: 'triple_threat',
      title: 'Triple Threat',
      description: 'Complete 3 focus sessions',
      conditionType: MissionCondition.sessionsCount,
      targetValue: 3,
      rewardXP: 30,
      icon: '🔥',
    ),
    MissionDefinition(
      id: 'thirty_minutes',
      title: '30 Minutes',
      description: 'Focus for 30 minutes total',
      conditionType: MissionCondition.totalMinutes,
      targetValue: 30,
      rewardXP: 15,
      icon: '⏱️',
    ),
    MissionDefinition(
      id: 'full_hour',
      title: 'Full Hour',
      description: 'Focus for 60 minutes total',
      conditionType: MissionCondition.totalMinutes,
      targetValue: 60,
      rewardXP: 40,
      icon: '⌛',
    ),
    MissionDefinition(
      id: 'perfect_focus',
      title: 'Perfect Focus',
      description: 'Achieve 100% focus score',
      conditionType: MissionCondition.perfectScore,
      targetValue: 1,
      rewardXP: 25,
      icon: '🎯',
    ),
    MissionDefinition(
      id: 'early_start',
      title: 'Early Start',
      description: 'Start a session before 9 AM',
      conditionType: MissionCondition.earlyStart,
      targetValue: 1,
      rewardXP: 15,
      icon: '🌅',
    ),
  ];

  static MissionDefinition? getById(String id) {
    for (final m in all) {
      if (m.id == id) return m;
    }
    return null;
  }

  static List<MissionDefinition> getDailyPool() {
    final pool = List<MissionDefinition>.from(all);
    pool.shuffle();
    return pool.take(3).toList();
  }
}
