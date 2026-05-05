import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/local_storage.dart';
import '../../data/models/active_mission_model.dart';
import '../../core/utils/id_generator.dart';
import '../../core/utils/difficulty_calculator.dart';

final activeMissionProvider =
    NotifierProvider<ActiveMissionNotifier, List<ActiveMissionModel>>(
      ActiveMissionNotifier.new,
    );

class ActiveMissionNotifier extends Notifier<List<ActiveMissionModel>> {
  static const int maxActive = 3;

  @override
  List<ActiveMissionModel> build() {
    return LocalStorage.getAllActiveMissions();
  }

  void refresh() {
    state = LocalStorage.getAllActiveMissions();
  }

  String? startMission({
    required String missionId,
    required String title,
    required String type,
    required int target,
    required int rewardXP,
  }) {
    final actives = activeMissions;
    if (actives.length >= maxActive) {
      return 'Max $maxActive active missions. Complete or cancel one first.';
    }

    final difficulty = DifficultyCalculator.calculate(target, rewardXP);
    final difficultyLabel = DifficultyCalculator.difficultyLabel(difficulty);

    final active = ActiveMissionModel(
      id: IdGenerator.generateMissionId(),
      missionId: missionId,
      title: title,
      type: type,
      target: target,
      progress: 0,
      rewardXP: rewardXP,
      status: 'active',
      startedAt: DateTime.now(),
      difficulty: difficultyLabel.toLowerCase(),
      failedCount: 0,
      completedAt: null,
    );
    LocalStorage.saveActiveMission(active);
    state = LocalStorage.getAllActiveMissions();
    return null;
  }

  void updateProgress({
    required double focusScore,
    required int sessionMinutes,
    required DateTime sessionStartedAt,
  }) {
    final actives = LocalStorage.getAllActiveMissions();
    final newlyCompleted = <ActiveMissionModel>[];

    for (final m in actives) {
      if (m.status != 'active') continue;

      switch (m.type) {
        case 'minutes':
          m.progress += sessionMinutes;
          break;
        case 'sessions':
          m.progress += 1;
          break;
        case 'focusScore':
          if (focusScore >= 1.0) m.progress += 1;
          break;
        case 'earlyStart':
          if (sessionStartedAt.hour < 9) m.progress += 1;
          break;
      }

      if (m.progress >= m.target) {
        m.status = 'completed';
        m.completedAt = DateTime.now();
        newlyCompleted.add(m);
      }

      LocalStorage.saveActiveMission(m);
    }

    if (newlyCompleted.isNotEmpty) {
      _unlockChainedMissions(newlyCompleted);
    }

    state = LocalStorage.getAllActiveMissions();
  }

  void _unlockChainedMissions(List<ActiveMissionModel> completed) {
    final completedMissionIds = completed.map((m) => m.missionId).toSet();
    final allCustom = LocalStorage.getAllCustomMissions();
    for (final custom in allCustom) {
      if (custom.parentMissionId != null &&
          completedMissionIds.contains(custom.parentMissionId)) {
        final alreadyStarted = state.any(
          (a) => a.missionId == custom.id && a.status == 'active',
        );
        final alreadyCompleted = state.any(
          (a) => a.missionId == custom.id && a.status == 'completed',
        );
        if (!alreadyStarted && !alreadyCompleted) {
          final difficulty = DifficultyCalculator.calculate(
            custom.target,
            custom.rewardXP,
          );
          final active = ActiveMissionModel(
            id: IdGenerator.generateMissionId(),
            missionId: custom.id,
            title: custom.title,
            type: custom.type,
            target: custom.target,
            progress: 0,
            rewardXP: custom.rewardXP,
            status: 'active',
            startedAt: DateTime.now(),
            difficulty: DifficultyCalculator.difficultyLabel(
              difficulty,
            ).toLowerCase(),
            failedCount: 0,
            completedAt: null,
          );
          LocalStorage.saveActiveMission(active);
        }
      }
    }
  }

  void onSessionAbandoned() {
    final actives = LocalStorage.getAllActiveMissions();
    for (final m in actives) {
      if (m.status != 'active') continue;
      m.failedCount += 1;
      if (m.failedCount >= 3) {
        m.status = 'failed';
      }
      LocalStorage.saveActiveMission(m);
    }
    state = LocalStorage.getAllActiveMissions();
  }

  int calculateScaledXP(ActiveMissionModel m, int userLevel) {
    return XpScaler.scaleXP(m.rewardXP, userLevel, m.difficulty);
  }

  List<ActiveMissionModel> get activeMissions =>
      state.where((m) => m.status == 'active').toList()
        ..sort((a, b) => b.progressFraction.compareTo(a.progressFraction));

  List<ActiveMissionModel> get completedMissions =>
      state.where((m) => m.status == 'completed').toList()..sort((a, b) {
        if (a.completedAt == null && b.completedAt == null) return 0;
        if (a.completedAt == null) return 1;
        if (b.completedAt == null) return -1;
        return b.completedAt!.compareTo(a.completedAt!);
      });

  List<ActiveMissionModel> get failedMissions =>
      state.where((m) => m.status == 'failed').toList();

  bool isMissionActive(String missionId) =>
      state.any((m) => m.missionId == missionId && m.status == 'active');

  bool isMissionCompleted(String missionId) =>
      state.any((m) => m.missionId == missionId && m.status == 'completed');

  bool isMissionFailed(String missionId) =>
      state.any((m) => m.missionId == missionId && m.status == 'failed');

  Future<void> cancelMission(String id) async {
    await LocalStorage.deleteActiveMission(id);
    state = LocalStorage.getAllActiveMissions();
  }
}
