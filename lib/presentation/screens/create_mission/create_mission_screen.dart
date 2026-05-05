import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../providers/custom_mission_provider.dart';
import 'widgets/mission_type_selector.dart';
import 'widgets/target_slider.dart';
import 'widgets/reward_slider.dart';
import 'widgets/mission_preview_card.dart';

class CreateMissionScreen extends ConsumerStatefulWidget {
  const CreateMissionScreen({super.key});

  @override
  ConsumerState<CreateMissionScreen> createState() =>
      _CreateMissionScreenState();
}

class _CreateMissionScreenState extends ConsumerState<CreateMissionScreen> {
  final _pageController = PageController();
  final _titleController = TextEditingController();
  final _titleFocusNode = FocusNode();
  int _currentStep = 0;

  String? _selectedType;
  int _target = 5;
  int _rewardXP = 50;
  String _title = '';

  bool _showSuccess = false;
  String? _errorText;

  static const _totalSteps = 5;

  @override
  void dispose() {
    _pageController.dispose();
    _titleController.dispose();
    _titleFocusNode.dispose();
    super.dispose();
  }

  String? get _stepTitle {
    switch (_currentStep) {
      case 0:
        return 'Mission Type';
      case 1:
        return 'Set Target';
      case 2:
        return 'Reward';
      case 3:
        return 'Name It';
      case 4:
        return 'Preview';
      default:
        return '';
    }
  }

  bool get _canProceed {
    switch (_currentStep) {
      case 0:
        return _selectedType != null;
      case 1:
        return _selectedType == 'focusScore' ||
            _selectedType == 'earlyStart' ||
            _target > 0;
      case 2:
        return _rewardXP >= 10;
      case 3:
        return _title.trim().isNotEmpty;
      case 4:
        return true;
      default:
        return false;
    }
  }

  void _nextStep() {
    if (!_canProceed) return;
    HapticFeedback.lightImpact();

    if (_currentStep == 3 && _title.trim().isEmpty) {
      setState(() => _errorText = 'Give your mission a name');
      return;
    }

    setState(() => _errorText = null);

    if (_currentStep < _totalSteps - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      _createMission();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      HapticFeedback.lightImpact();
      _pageController.previousPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  Future<void> _createMission() async {
    HapticFeedback.heavyImpact();

    await ref
        .read(customMissionProvider.notifier)
        .createMission(
          title: _title.trim(),
          type: _selectedType!,
          target: _selectedType == 'sessions' || _selectedType == 'minutes'
              ? _target
              : 1,
          rewardXP: _rewardXP,
        );

    setState(() => _showSuccess = true);

    await Future.delayed(const Duration(milliseconds: 400));

    if (mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppColors.textSecondary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Text(
            _showSuccess ? 'Mission Created!' : _stepTitle!,
            key: ValueKey(_currentStep),
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        centerTitle: true,
      ),
      body: _showSuccess ? _buildSuccess() : _buildCreateFlow(),
    );
  }

  Widget _buildSuccess() {
    return Center(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 500),
        curve: Curves.elasticOut,
        builder: (context, value, child) {
          return Transform.scale(
            scale: value,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.success.withValues(alpha: 0.4),
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: AppColors.success,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Mission Created!',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: MissionPreviewCard(
                    title: _title,
                    missionType: _selectedType,
                    target: _target,
                    rewardXP: _rewardXP,
                    compact: true,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCreateFlow() {
    return Column(
      children: [
        // Step indicator
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_totalSteps, (i) {
              final isActive = i <= _currentStep;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _currentStep ? 24 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: isActive ? AppColors.primary : AppColors.ringTrack,
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 8),

        // Error message
        if (_errorText != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.danger.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.danger.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: AppColors.danger,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _errorText!,
                    style: const TextStyle(
                      color: AppColors.danger,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),

        // Page content
        Expanded(
          child: PageView(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(),
            onPageChanged: (i) => setState(() => _currentStep = i),
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: MissionTypeSelector(
                  selectedType: _selectedType,
                  onSelected: (type) {
                    setState(() {
                      _selectedType = type;
                      if (type == 'focusScore' ||
                          type == 'earlyStart') {
                        _target = 1;
                      } else if (type == 'sessions') {
                        _target = 3;
                      } else {
                        _target = 25;
                      }
                    });
                  },
                ),
              ),
              SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: TargetSlider(
                  missionType: _selectedType ?? 'sessions',
                  value: _target,
                  onChanged: (v) => setState(() => _target = v),
                ),
              ),
              SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: RewardSlider(
                  value: _rewardXP,
                  onChanged: (v) => setState(() => _rewardXP = v),
                ),
              ),
              SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: _buildNameStep(),
              ),
              SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: _buildPreviewStep(),
              ),
            ],
          ),
        ),

        // Bottom navigation
        Container(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          decoration: BoxDecoration(
            color: AppColors.background,
            border: Border(
              top: BorderSide(color: AppColors.divider.withValues(alpha: 0.5)),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _previousStep,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                    side: const BorderSide(color: AppColors.cardBorder),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    _currentStep == 0 ? 'Cancel' : 'Back',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 2,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  child: ElevatedButton(
                    onPressed: _nextStep,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _canProceed
                          ? AppColors.primary
                          : AppColors.primary.withValues(alpha: 0.4),
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: AppColors.primary.withValues(
                        alpha: 0.3,
                      ),
                      disabledForegroundColor: Colors.white38,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: _canProceed ? 4 : 0,
                      shadowColor: AppColors.primary.withValues(alpha: 0.3),
                    ),
                    child: Text(
                      _currentStep == _totalSteps - 1
                          ? 'Create Mission'
                          : 'Continue',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNameStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Name Your Mission',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Give your challenge a cool name',
          style: TextStyle(
            color: AppColors.textSecondary.withValues(alpha: 0.7),
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 32),
        TextField(
          controller: _titleController,
          focusNode: _titleFocusNode,
          maxLength: 50,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: 'e.g. Warrior Focus',
            hintStyle: TextStyle(
              color: AppColors.textSecondary.withValues(alpha: 0.4),
              fontSize: 20,
              fontWeight: FontWeight.w500,
            ),
            filled: true,
            fillColor: AppColors.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.cardBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.cardBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
            counterStyle: const TextStyle(color: AppColors.textSecondary),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 20,
            ),
          ),
          onChanged: (v) {
            setState(() => _title = v);
            if (v.trim().isNotEmpty) setState(() => _errorText = null);
          },
          onSubmitted: (_) => _nextStep(),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.lightbulb_outline,
                color: AppColors.warning,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Pro tip: Short, punchy names feel more rewarding when completed!',
                  style: TextStyle(
                    color: AppColors.textSecondary.withValues(alpha: 0.7),
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Final Preview',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'This is how your mission will look',
          style: TextStyle(
            color: AppColors.textSecondary.withValues(alpha: 0.7),
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 32),
        MissionPreviewCard(
          title: _title.isNotEmpty ? _title : 'My Mission',
          missionType: _selectedType,
          target: _target,
          rewardXP: _rewardXP,
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            children: [
              _summaryRow('Type', _typeLabel),
              const SizedBox(height: 10),
              _summaryRow('Target', _typeTarget),
              const SizedBox(height: 10),
              _summaryRow(
                'XP Reward',
                '+$_rewardXP XP',
                color: AppColors.accentXP,
              ),
              const SizedBox(height: 10),
              _summaryRow('Created', 'Just now'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _summaryRow(String label, String value, {Color? color}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: AppColors.textSecondary.withValues(alpha: 0.7),
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: color ?? AppColors.textPrimary,
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  String get _typeLabel {
    switch (_selectedType) {
      case 'sessions':
        return 'Sessions';
      case 'minutes':
        return 'Minutes';
      case 'focusScore':
        return 'Focus Score';
      case 'earlyStart':
        return 'Early Start';
      default:
        return '';
    }
  }

  String get _typeTarget {
    switch (_selectedType) {
      case 'sessions':
        return '$_target sessions';
      case 'minutes':
        return '$_target minutes';
      case 'focusScore':
        return '100% score';
      case 'earlyStart':
        return 'Before 9 AM';
      default:
        return '';
    }
  }
}
