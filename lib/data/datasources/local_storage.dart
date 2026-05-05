import 'package:hive_flutter/hive_flutter.dart';
import '../../config/achievement_definitions.dart';
import '../models/session_model.dart';
import '../models/user_stats_model.dart';
import '../models/achievement_model.dart';
import '../models/daily_mission_model.dart';
import '../models/custom_mission_model.dart';
import '../models/active_mission_model.dart';
import '../models/daily_challenge_model.dart';

class LocalStorage {
  static late Box<SessionModel> sessionBox;
  static late Box<UserStatsModel> userBox;
  static late Box<AchievementModel> achievementBox;
  static late Box<CustomMissionModel> customMissionBox;
  static late Box<ActiveMissionModel> activeMissionBox;
  static late Box<DailyChallengeModel> dailyChallengeBox;

  static Future<void> init() async {
    await Hive.initFlutter();

    Hive.registerAdapter(SessionModelAdapter());
    Hive.registerAdapter(UserStatsModelAdapter());
    Hive.registerAdapter(AchievementModelAdapter());
    Hive.registerAdapter(DailyMissionModelAdapter());
    Hive.registerAdapter(CustomMissionModelAdapter());
    Hive.registerAdapter(ActiveMissionModelAdapter());
    Hive.registerAdapter(DailyChallengeModelAdapter());

    sessionBox = await Hive.openBox<SessionModel>('session_box');
    userBox = await Hive.openBox<UserStatsModel>('user_box');
    achievementBox = await Hive.openBox<AchievementModel>('achievement_box');
    customMissionBox = await Hive.openBox<CustomMissionModel>(
      'custom_missions_box',
    );
    activeMissionBox = await Hive.openBox<ActiveMissionModel>(
      'active_missions_box',
    );
    dailyChallengeBox = await Hive.openBox<DailyChallengeModel>(
      'daily_challenge_box',
    );

    if (!userBox.containsKey('stats')) {
      userBox.put(
        'stats',
        UserStatsModel(
          totalXP: 0,
          level: 1,
          currentStreak: 0,
          longestStreak: 0,
          totalSessions: 0,
          totalFocusSeconds: 0,
          totalPenaltySeconds: 0,
          lastActiveDate: DateTime(2000),
          dailyXP: {},
          activeDays: [],
        ),
      );
    }

    if (achievementBox.isEmpty) {
      _seedAchievements();
    }
  }

  static void _seedAchievements() {
    for (final def in AchievementDefinitions.all) {
      achievementBox.put(
        'ach_${def.id}',
        AchievementModel(
          achievementId: def.id,
          unlocked: false,
          unlockedAt: null,
        ),
      );
    }
  }

  static UserStatsModel get stats => userBox.get('stats')!;

  static Future<void> saveStats(UserStatsModel stats) async {
    await userBox.put('stats', stats);
  }

  static Future<void> saveSession(SessionModel session) async {
    await sessionBox.put('session_${session.id}', session);
  }

  static SessionModel? getSession(String id) {
    return sessionBox.get('session_$id');
  }

  static List<SessionModel> getAllSessions() {
    return sessionBox.values.where((s) => s.id.isNotEmpty).toList();
  }

  static List<SessionModel> getRecentSessions({int limit = 20}) {
    final sessions = getAllSessions();
    sessions.sort((a, b) => b.startedAt.compareTo(a.startedAt));
    return sessions.take(limit).toList();
  }

  static void saveInProgress(SessionModel session) {
    sessionBox.put('in_progress', session);
  }

  static SessionModel? getInProgress() {
    return sessionBox.get('in_progress');
  }

  static void clearInProgress() {
    sessionBox.delete('in_progress');
  }

  static List<AchievementModel> getAllAchievements() {
    return achievementBox.values.toList();
  }

  static AchievementModel? getAchievement(String id) {
    return achievementBox.get('ach_$id');
  }

  static Future<void> saveAchievement(
    String id,
    AchievementModel achievement,
  ) async {
    await achievementBox.put('ach_$id', achievement);
  }

  static List<CustomMissionModel> getAllCustomMissions() {
    return customMissionBox.values.toList();
  }

  static Future<void> saveCustomMission(CustomMissionModel mission) async {
    await customMissionBox.put('custom_${mission.id}', mission);
  }

  static Future<void> deleteCustomMission(String id) async {
    await customMissionBox.delete('custom_$id');
  }

  static List<ActiveMissionModel> getAllActiveMissions() {
    return activeMissionBox.values.toList();
  }

  static Future<void> saveActiveMission(ActiveMissionModel mission) async {
    await activeMissionBox.put('active_${mission.id}', mission);
  }

  static Future<void> deleteActiveMission(String id) async {
    await activeMissionBox.delete('active_$id');
  }

  static DailyChallengeModel? getDailyChallenge(String dateKey) {
    return dailyChallengeBox.get('dc_$dateKey');
  }

  static Future<void> saveDailyChallenge(DailyChallengeModel challenge) async {
    await dailyChallengeBox.put('dc_${challenge.id}', challenge);
  }
}
