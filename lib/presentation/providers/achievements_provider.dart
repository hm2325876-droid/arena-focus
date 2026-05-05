import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/achievement_definitions.dart';
import '../../data/models/achievement_model.dart';
import '../../data/repositories/achievement_repository.dart';

final achievementsProvider =
    NotifierProvider<AchievementsNotifier, List<AchievementModel>>(
      AchievementsNotifier.new,
    );

class AchievementsNotifier extends Notifier<List<AchievementModel>> {
  late final AchievementRepository _repo = AchievementRepository();

  @override
  List<AchievementModel> build() {
    return _repo.getAll();
  }

  void refresh() {
    state = _repo.getAll();
  }

  int get unlockedCount => state.where((a) => a.unlocked).length;
  int get totalCount => AchievementDefinitions.all.length;

  List<AchievementModel> getByCategory(AchievementCategory category) {
    return state.where((a) {
      final def = a.definition;
      return def != null && def.category == category;
    }).toList();
  }
}
