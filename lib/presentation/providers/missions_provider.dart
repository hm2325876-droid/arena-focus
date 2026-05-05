import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/daily_mission_model.dart';
import '../../data/repositories/mission_repository.dart';

final missionsProvider =
    NotifierProvider<MissionsNotifier, List<DailyMissionModel>>(
      MissionsNotifier.new,
    );

class MissionsNotifier extends Notifier<List<DailyMissionModel>> {
  late final MissionRepository _repo = MissionRepository();

  @override
  List<DailyMissionModel> build() {
    return _loadOrGenerate();
  }

  List<DailyMissionModel> _loadOrGenerate() {
    return MissionRepository.generateDailyMissions();
  }

  void refresh() {
    state = _loadOrGenerate();
  }

  bool get allComplete => _repo.areAllMissionsComplete(state);

  List<DailyMissionModel> get todayMissions => state;

  void checkProgress({
    int? sessionsToday,
    int? totalMinutesToday,
    bool? hadPerfectScore,
    bool? hadEarlyStart,
  }) {
    _repo.checkProgress(
      missions: state,
      sessionsToday: sessionsToday,
      totalMinutesToday: totalMinutesToday,
      hadPerfectScore: hadPerfectScore,
      hadEarlyStart: hadEarlyStart,
    );
    state = List.from(state);
  }
}
