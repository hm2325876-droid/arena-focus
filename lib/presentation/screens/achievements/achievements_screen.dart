import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../config/achievement_definitions.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/xp_badge.dart';
import '../../providers/achievements_provider.dart';

class AchievementsScreen extends ConsumerStatefulWidget {
  const AchievementsScreen({super.key});

  @override
  ConsumerState<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends ConsumerState<AchievementsScreen> {
  AchievementCategory _category = AchievementCategory.focus;

  @override
  Widget build(BuildContext context) {
    final notifier = ref.read(achievementsProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded),
          onPressed: () {},
        ),
        title: const Text('FOCUS ARENA'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline_rounded),
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Achievements', style: AppTextStyles.headlineLg),
                  Text(
                    '${notifier.unlockedCount}/${notifier.totalCount}',
                    style: AppTextStyles.labelMd.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Progress bar
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: notifier.totalCount > 0
                      ? notifier.unlockedCount / notifier.totalCount
                      : 0,
                  minHeight: 8,
                  backgroundColor: const Color(0xFF1A1A1A),
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 20),

              // Category filter
              SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: AchievementCategory.values.map((cat) {
                    final isSelected = _category == cat;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => setState(() => _category = cat),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.surfaceContainer,
                            borderRadius: BorderRadius.circular(100),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.outlineVariant,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            _categoryLabel(cat),
                            style: AppTextStyles.labelSm.copyWith(
                              color: isSelected
                                  ? AppColors.onPrimary
                                  : AppColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 20),

              // Achievements list
              Expanded(
                child: ListView.builder(
                  itemCount: notifier.getByCategory(_category).length,
                  itemBuilder: (context, index) {
                    final ach = notifier.getByCategory(_category)[index];
                    final def = ach.definition;
                    final unlocked = ach.unlocked;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: AppCard(
                        backgroundColor: unlocked
                            ? AppColors.surfaceContainerLow
                            : AppColors.surfaceContainerLowest,
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: unlocked
                                    ? AppColors.primary.withValues(alpha: 0.15)
                                    : AppColors.surfaceContainer,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                unlocked ? (def?.icon ?? '🏆') : '🔒',
                                style: const TextStyle(fontSize: 20),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    def?.title ?? '',
                                    style: AppTextStyles.bodyMd.copyWith(
                                      color: unlocked
                                          ? AppColors.onSurface
                                          : AppColors.onSurfaceVariant,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    def?.description ?? '',
                                    style: AppTextStyles.labelSm.copyWith(
                                      color: AppColors.outline,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (unlocked && def != null)
                              XpBadge(xp: def.xpReward),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _categoryLabel(AchievementCategory cat) {
    switch (cat) {
      case AchievementCategory.focus:
        return 'Focus';
      case AchievementCategory.streak:
        return 'Streak';
      case AchievementCategory.levels:
        return 'Levels';
      case AchievementCategory.special:
        return 'Special';
    }
  }
}
