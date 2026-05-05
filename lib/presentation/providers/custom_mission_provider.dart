import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/local_storage.dart';
import '../../data/models/custom_mission_model.dart';
import '../../core/utils/id_generator.dart';

final customMissionProvider =
    NotifierProvider<CustomMissionNotifier, List<CustomMissionModel>>(
      CustomMissionNotifier.new,
    );

class CustomMissionNotifier extends Notifier<List<CustomMissionModel>> {
  @override
  List<CustomMissionModel> build() {
    return LocalStorage.getAllCustomMissions();
  }

  void refresh() {
    state = LocalStorage.getAllCustomMissions();
  }

  Future<void> createMission({
    required String title,
    required String type,
    required int target,
    required int rewardXP,
    String? parentMissionId,
  }) async {
    final mission = CustomMissionModel(
      id: IdGenerator.generateMissionId(),
      title: title,
      type: type,
      target: target,
      rewardXP: rewardXP,
      createdAt: DateTime.now(),
      parentMissionId: parentMissionId,
    );
    await LocalStorage.saveCustomMission(mission);
    state = LocalStorage.getAllCustomMissions();
  }

  Future<void> deleteMission(String id) async {
    await LocalStorage.deleteCustomMission(id);
    state = LocalStorage.getAllCustomMissions();
  }
}
