import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/custom_mission_model.dart';
import '../../../data/models/active_mission_model.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/xp_badge.dart';
import '../../../shared/widgets/tab_switcher.dart';
import '../../../shared/widgets/progress_bar.dart';
import '../../../shared/widgets/section_header.dart';
import '../../providers/missions_provider.dart';
import '../../providers/custom_mission_provider.dart';
import '../../providers/active_mission_provider.dart';
import '../../providers/daily_challenge_provider.dart';

class MissionsScreen extends ConsumerStatefulWidget {
  const MissionsScreen({super.key});

  @override
  ConsumerState<MissionsScreen> createState() => _MissionsScreenState();
}

class _MissionsScreenState extends ConsumerState<MissionsScreen> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final dailyMissions = ref.watch(missionsProvider);
    final activeMissions = ref.watch(activeMissionProvider);
    final customMissions = ref.watch(customMissionProvider);
    final challenge = ref.watch(dailyChallengeProvider);

    final activeList = activeMissions.where((m) => m.status == 'active').toList();
    final completedList = activeMissions.where((m) => m.status == 'completed').toList();
    final activeOrCompletedIds = activeMissions.map((m) => m.missionId).toSet();
    final availableList = customMissions.where((m) => !activeOrCompletedIds.contains(m.id)).toList();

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
              SectionHeader(title: 'Missions', subtitle: 'Complete tasks to earn XP and level up.'),
              const SizedBox(height: 12),
              if (challenge != null)
                _DailyChallengeBanner(challenge: challenge),
              const SizedBox(height: 12),
              // Daily mini bar
              if (dailyMissions.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: AppCard(
                    padding: const EdgeInsets.all(10),
                    child: Row(children: [
                      const Text('📅', style: TextStyle(fontSize: 16)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${dailyMissions.where((m) => m.completed).length}/${dailyMissions.length} daily',
                          style: AppTextStyles.labelSm.copyWith(color: AppColors.onSurfaceVariant),
                        ),
                      ),
                      SizedBox(
                        width: 60, height: 6,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: LinearProgressIndicator(
                            value: dailyMissions.isNotEmpty
                                ? dailyMissions.where((m) => m.completed).length / dailyMissions.length
                                : 0,
                            backgroundColor: const Color(0xFF1A1A1A),
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ]),
                  ),
                ),
              TabSwitcher(
                tabs: ['Active (${activeList.length})', 'Available', 'Done'],
                selectedIndex: _tabIndex,
                onChanged: (i) => setState(() => _tabIndex = i),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: _buildTabContent(activeList, availableList, completedList),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent(
    List<ActiveMissionModel> active,
    List<CustomMissionModel> available,
    List<ActiveMissionModel> completed,
  ) {
    switch (_tabIndex) {
      case 0:
        return _buildActiveTab(active);
      case 1:
        return _buildAvailableTab(available);
      case 2:
        return _buildCompletedTab(completed);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildActiveTab(List<ActiveMissionModel> active) {
    if (active.isEmpty) {
      return _emptyState('No active missions', 'Start a mission from the Available tab');
    }
    return ListView.separated(
      itemCount: active.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final m = active[index];
        final pct = m.progressFraction;
        final nearComplete = pct >= 0.8;
        return AppCard(
          padding: const EdgeInsets.all(16),
          borderColor: nearComplete
              ? AppColors.primary.withValues(alpha: 0.4)
              : AppColors.cardBorder,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m.title, style: AppTextStyles.headlineSm),
                        const SizedBox(height: 4),
                        Text('${m.progress}/${m.target} ${m.type}',
                            style: AppTextStyles.bodySm.copyWith(
                                color: AppColors.onSurfaceVariant)),
                      ],
                    ),
                  ),
                  XpBadge(xp: m.rewardXP, icon: Icons.military_tech_outlined),
                ],
              ),
              const SizedBox(height: 12),
              ProgressBar(
                value: pct,
                label: '${m.progress}/${m.target}',
                trailing: '${(pct * 100).round()}%',
                color: nearComplete ? AppColors.primary : AppColors.primary,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: nearComplete ? 'Continue' : 'Start',
                      icon: Icons.play_arrow_rounded,
                      height: 48,
                      onPressed: () {},
                    ),
                  ),
                  const SizedBox(width: 12),
                  AppButton(
                    label: 'Cancel',
                    style: AppButtonStyle.outlined,
                    height: 48,
                    width: 100,
                    expanded: false,
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      ref.read(activeMissionProvider.notifier).cancelMission(m.id);
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAvailableTab(List<CustomMissionModel> available) {
    if (available.isEmpty) {
      return _emptyState('All caught up!', 'Create new missions with the + button');
    }
    return Stack(
      children: [
        ListView.separated(
          itemCount: available.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final m = available[index];
            final locked = m.parentMissionId != null &&
                !ref.read(activeMissionProvider).any((a) => a.missionId == m.parentMissionId && a.status == 'completed');
            return Opacity(
              opacity: locked ? 0.4 : 1.0,
              child: AppCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 44, height: 44,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          alignment: Alignment.center,
                          child: Text(locked ? '🔒' : _typeIcon(m.type),
                              style: const TextStyle(fontSize: 20)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(m.title, style: AppTextStyles.headlineSm),
                              const SizedBox(height: 2),
                              Text(_typeLabel(m),
                                  style: AppTextStyles.bodySm.copyWith(
                                      color: AppColors.onSurfaceVariant)),
                            ],
                          ),
                        ),
                        XpBadge(xp: m.rewardXP),
                      ],
                    ),
                    if (!locked) ...[
                      const SizedBox(height: 12),
                      AppButton(
                        label: 'Start Mission',
                        height: 48,
                        onPressed: () {
                          HapticFeedback.mediumImpact();
                          ref.read(activeMissionProvider.notifier).startMission(
                            missionId: m.id,
                            title: m.title,
                            type: m.type,
                            target: m.target,
                            rewardXP: m.rewardXP,
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
        Positioned(
          bottom: 16, right: 0,
          child: FloatingActionButton(
            mini: true,
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.onPrimary,
            onPressed: () => context.push('/create-mission'),
            child: const Icon(Icons.add),
          ),
        ),
      ],
    );
  }

  Widget _buildCompletedTab(List<ActiveMissionModel> completed) {
    if (completed.isEmpty) {
      return _emptyState('No completed missions', 'Complete missions to see them here');
    }
    return ListView.separated(
      itemCount: completed.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final m = completed[index];
        return AppCard(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.check_rounded, color: AppColors.secondary, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(m.title, style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.w600)),
                    Text('${m.progress}/${m.target} ${m.type}',
                        style: AppTextStyles.labelSm.copyWith(color: AppColors.outline)),
                  ],
                ),
              ),
              XpBadge(xp: m.rewardXP),
            ],
          ),
        );
      },
    );
  }

  Widget _emptyState(String title, String subtitle) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: AppTextStyles.headlineSm.copyWith(color: AppColors.onSurfaceVariant)),
          const SizedBox(height: 8),
          Text(subtitle, style: AppTextStyles.bodyMd.copyWith(color: AppColors.outline)),
        ],
      ),
    );
  }

  String _typeIcon(String type) {
    switch (type) {
      case 'sessions': return '🎯';
      case 'minutes': return '⏱️';
      case 'focusScore': return '🧠';
      case 'earlyStart': return '🌅';
      default: return '📋';
    }
  }

  String _typeLabel(CustomMissionModel m) {
    switch (m.type) {
      case 'sessions': return '${m.target} sessions';
      case 'minutes': return '${m.target} minutes';
      case 'focusScore': return 'Perfect focus';
      case 'earlyStart': return 'Before 9 AM';
      default: return '';
    }
  }
}

class _DailyChallengeBanner extends ConsumerWidget {
  final dynamic challenge;
  const _DailyChallengeBanner({required this.challenge});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isComplete = challenge.completed;
    final remaining = ref.read(dailyChallengeProvider.notifier).timeRemaining;
    final hours = remaining.inHours;
    final mins = remaining.inMinutes.remainder(60);
    final isUrgent = !isComplete && hours < 3;

    return GestureDetector(
      onTap: () {},
      child: AppCard(
        padding: const EdgeInsets.all(12),
        borderColor: isComplete
            ? AppColors.secondary.withValues(alpha: 0.4)
            : isUrgent ? AppColors.danger.withValues(alpha: 0.3) : AppColors.primary.withValues(alpha: 0.2),
        child: Row(
          children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: isComplete
                    ? AppColors.secondary.withValues(alpha: 0.15)
                    : isUrgent ? AppColors.danger.withValues(alpha: 0.1) : AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(child: Text(challenge.icon, style: const TextStyle(fontSize: 18))),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(isComplete ? 'Challenge Complete!' : 'Daily Challenge',
                          style: AppTextStyles.labelMd.copyWith(
                              color: isComplete ? AppColors.secondary : AppColors.primary)),
                      const Spacer(),
                      XpBadge(xp: challenge.rewardXP),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(challenge.title,
                      style: AppTextStyles.bodySm.copyWith(color: AppColors.onSurfaceVariant)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: LinearProgressIndicator(
                            value: challenge.progressFraction, minHeight: 6,
                            backgroundColor: const Color(0xFF1A1A1A),
                            color: isComplete ? AppColors.secondary : AppColors.primary,
                          ),
                        ),
                      ),
                      if (!isComplete) ...[
                        const SizedBox(width: 8),
                        Icon(isUrgent ? Icons.access_time_filled : Icons.access_time,
                            color: isUrgent ? AppColors.danger : AppColors.outline, size: 14),
                        const SizedBox(width: 4),
                        Text('${hours}h ${mins.toString().padLeft(2, '0')}m',
                            style: AppTextStyles.labelXs.copyWith(
                                color: isUrgent ? AppColors.danger : AppColors.outline)),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
