class AppStrings {
  AppStrings._();

  static const String appName = 'Focus Arena';
  static const String tagline = 'Level Up Your Focus';

  // Timer
  static const String startFocus = 'Start Focus';
  static const String pause = 'Pause';
  static const String resume = 'Resume';
  static const String stop = 'Stop';
  static const String focusComplete = 'Focus Complete!';
  static const String breakTime = 'Break Time';
  static const String sessionAbandoned = 'Session Abandoned';

  // Stats
  static const String yourStats = 'Your Stats';
  static const String totalFocus = 'Total Focus';
  static const String sessions = 'Sessions';
  static const String focusScore = 'Focus Score';
  static const String streak = 'Streak';
  static const String currentStreak = 'Current Streak';
  static const String longestStreak = 'Longest Streak';
  static const String recentSessions = 'Recent Sessions';
  static const String focusTrend = 'Focus Trend';
  static const String xpHistory = 'XP History';

  // Achievements
  static const String achievements = 'Achievements';
  static const String unlocked = 'Unlocked!';

  // Missions
  static const String dailyMissions = 'Daily Missions';
  static const String allMissionsComplete = 'All Missions Complete!';

  // Errors
  static const String storageFull = 'Storage is full. Please free up space.';
  static const String dataRestored = 'Data has been restored.';
  static const String sessionRestored = 'Previous session restored.';
  static const String sessionAbandonedMessage =
      'Your previous session was interrupted.';

  // Levels
  static String level(int n) => 'Level $n';
  static String xpGained(int xp) => '+$xp XP';
}
