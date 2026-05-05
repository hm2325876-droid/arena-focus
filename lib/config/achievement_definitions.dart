enum AchievementCondition {
  totalSessions,
  streak,
  level,
  totalFocusMinutes,
  earlyBird,
  nightOwl,
  marathon,
  focusMaster,
  allMissions,
}

enum AchievementCategory { focus, streak, levels, special }

class AchievementDefinition {
  final String id;
  final String title;
  final String description;
  final AchievementCategory category;
  final AchievementCondition conditionType;
  final int conditionValue;
  final String icon;
  final int xpReward;

  const AchievementDefinition({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.conditionType,
    this.conditionValue = 0,
    required this.icon,
    required this.xpReward,
  });
}

class AchievementDefinitions {
  AchievementDefinitions._();

  static List<AchievementDefinition> get all => _all;
  static final Map<String, AchievementDefinition> _byId = {};

  static final List<AchievementDefinition> _all = [
    AchievementDefinition(
      id: 'first_session',
      title: 'First Step',
      description: 'Complete your first focus session',
      category: AchievementCategory.focus,
      conditionType: AchievementCondition.totalSessions,
      conditionValue: 1,
      icon: '🌟',
      xpReward: 50,
    ),
    AchievementDefinition(
      id: 'ten_sessions',
      title: 'Dedicated',
      description: 'Complete 10 focus sessions',
      category: AchievementCategory.focus,
      conditionType: AchievementCondition.totalSessions,
      conditionValue: 10,
      icon: '🔥',
      xpReward: 100,
    ),
    AchievementDefinition(
      id: 'hundred_sessions',
      title: 'Centurion',
      description: 'Complete 100 focus sessions',
      category: AchievementCategory.focus,
      conditionType: AchievementCondition.totalSessions,
      conditionValue: 100,
      icon: '💯',
      xpReward: 500,
    ),
    AchievementDefinition(
      id: 'perfect_week',
      title: 'Perfect Week',
      description: 'Maintain a 7-day streak',
      category: AchievementCategory.streak,
      conditionType: AchievementCondition.streak,
      conditionValue: 7,
      icon: '📅',
      xpReward: 200,
    ),
    AchievementDefinition(
      id: 'perfect_month',
      title: 'Unstoppable',
      description: 'Maintain a 30-day streak',
      category: AchievementCategory.streak,
      conditionType: AchievementCondition.streak,
      conditionValue: 30,
      icon: '🗓️',
      xpReward: 500,
    ),
    AchievementDefinition(
      id: 'early_bird',
      title: 'Early Bird',
      description: 'Complete a session before 8 AM',
      category: AchievementCategory.special,
      conditionType: AchievementCondition.earlyBird,
      icon: '🌅',
      xpReward: 100,
    ),
    AchievementDefinition(
      id: 'night_owl',
      title: 'Night Owl',
      description: 'Complete a session after 10 PM',
      category: AchievementCategory.special,
      conditionType: AchievementCondition.nightOwl,
      icon: '🌙',
      xpReward: 100,
    ),
    AchievementDefinition(
      id: 'marathon',
      title: 'Marathon',
      description: 'Complete a 2-hour focus session',
      category: AchievementCategory.focus,
      conditionType: AchievementCondition.marathon,
      conditionValue: 120,
      icon: '🏃',
      xpReward: 200,
    ),
    AchievementDefinition(
      id: 'focus_master',
      title: 'Focus Master',
      description: 'Achieve 100% focus score',
      category: AchievementCategory.special,
      conditionType: AchievementCondition.focusMaster,
      icon: '🎯',
      xpReward: 300,
    ),
    AchievementDefinition(
      id: 'level_5',
      title: 'Apprentice',
      description: 'Reach level 5',
      category: AchievementCategory.levels,
      conditionType: AchievementCondition.level,
      conditionValue: 5,
      icon: '📗',
      xpReward: 100,
    ),
    AchievementDefinition(
      id: 'level_10',
      title: 'Warrior',
      description: 'Reach level 10',
      category: AchievementCategory.levels,
      conditionType: AchievementCondition.level,
      conditionValue: 10,
      icon: '📘',
      xpReward: 200,
    ),
    AchievementDefinition(
      id: 'level_25',
      title: 'Grandmaster',
      description: 'Reach level 25',
      category: AchievementCategory.levels,
      conditionType: AchievementCondition.level,
      conditionValue: 25,
      icon: '📕',
      xpReward: 500,
    ),
    AchievementDefinition(
      id: 'focus_10h',
      title: 'Focused',
      description: 'Accumulate 10 hours of focus',
      category: AchievementCategory.focus,
      conditionType: AchievementCondition.totalFocusMinutes,
      conditionValue: 600,
      icon: '⏱️',
      xpReward: 200,
    ),
    AchievementDefinition(
      id: 'focus_100h',
      title: 'Zen Master',
      description: 'Accumulate 100 hours of focus',
      category: AchievementCategory.focus,
      conditionType: AchievementCondition.totalFocusMinutes,
      conditionValue: 6000,
      icon: '⌛',
      xpReward: 500,
    ),
    AchievementDefinition(
      id: 'all_missions',
      title: 'Mission Complete',
      description: 'Complete all daily missions',
      category: AchievementCategory.special,
      conditionType: AchievementCondition.allMissions,
      icon: '✅',
      xpReward: 100,
    ),
  ];

  static AchievementDefinition? getById(String id) {
    if (_byId.isEmpty) {
      for (final a in _all) {
        _byId[a.id] = a;
      }
    }
    return _byId[id];
  }
}
