import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/focus_rank.dart';
import '../../../core/enums/session_state.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/xp_badge.dart';
import '../../providers/timer_provider.dart';
import '../../providers/stats_provider.dart';
import '../../providers/daily_challenge_provider.dart';
import '../../providers/retention_provider.dart';
import '../../../data/datasources/local_storage.dart';
import '../session_result/session_result_screen.dart';

class TimerScreen extends ConsumerStatefulWidget {
  const TimerScreen({super.key});

  @override
  ConsumerState<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends ConsumerState<TimerScreen>
    with TickerProviderStateMixin {
  bool _showingResult = false;
  bool _showMicroXp = false;
  int _microXpAmount = 0;
  bool _keepAwake = true;
  final _hourCtrl = TextEditingController(text: '0');
  final _minCtrl = TextEditingController(text: '25');
  final _secCtrl = TextEditingController(text: '0');
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.03).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
    _pulseCtrl.repeat(reverse: true);
    _updateWakelock(false);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    WakelockPlus.disable();
    _hourCtrl.dispose();
    _minCtrl.dispose();
    _secCtrl.dispose();
    super.dispose();
  }

  void _updateWakelock(bool running) {
    if (_keepAwake && running) {
      WakelockPlus.enable();
    } else {
      WakelockPlus.disable();
    }
  }

  int get _totalSeconds {
    final h = int.tryParse(_hourCtrl.text) ?? 0;
    final m = int.tryParse(_minCtrl.text) ?? 0;
    final s = int.tryParse(_secCtrl.text) ?? 0;
    return h * 3600 + m * 60 + s;
  }

  void _onSessionComplete() {
    if (_showingResult) return;
    _showingResult = true;
    _updateWakelock(false);
    final sessions = LocalStorage.getRecentSessions(limit: 1);
    final xp = sessions.isNotEmpty ? sessions.first.xpEarned : 0;
    final secs = sessions.isNotEmpty ? sessions.first.completedSeconds : 0;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.of(context).push(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => SessionResultScreen(
            sessionSeconds: secs,
            xpEarned: xp,
          ),
          transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: ScaleTransition(scale: a, child: child)),
          transitionDuration: const Duration(milliseconds: 400),
        ),
      ).then((_) {
        _showingResult = false;
        ref.read(timerProvider.notifier).stop();
      });
    });
  }

  void _openFullscreen() {
    final timerState = ref.read(timerProvider);
    if (timerState.sessionState != SessionState.running &&
        timerState.sessionState != SessionState.paused) return;

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        pageBuilder: (_, __, ___) => _FullscreenTimer(
          keepAwake: _keepAwake,
          onClose: () {
            SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
            if (!_keepAwake) WakelockPlus.disable();
          },
        ),
        transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final timerState = ref.watch(timerProvider);
    final stats = ref.watch(statsProvider);
    final challenge = ref.watch(dailyChallengeProvider);
    final retention = ref.watch(retentionProvider);
    final isComplete = timerState.sessionState == SessionState.completed;
    final isRunning = timerState.sessionState == SessionState.running;
    final isIdle = timerState.sessionState == SessionState.idle;
    final notifier = ref.read(timerProvider.notifier);

    if (isComplete) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_showingResult) _onSessionComplete();
      });
    }

    if (!isComplete) {
      _showingResult = false;
    }

    final hours = timerState.remainingSeconds ~/ 3600;
    final minutes = (timerState.remainingSeconds % 3600) ~/ 60;
    final seconds = timerState.remainingSeconds % 60;
    final timerDisplayText = hours > 0
        ? '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}'
        : '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';

    final rank = FocusRanks.getRank(stats.level, stats.currentStreak, stats.totalFocusSeconds ~/ 60);
    final nextRank = FocusRanks.getNextRank(stats.level, stats.currentStreak, stats.totalFocusSeconds ~/ 60);

    final remaining = challenge != null && !challenge.completed
        ? ref.read(dailyChallengeProvider.notifier).timeRemaining : null;

    if (isRunning && notifier.shouldShowMicroXp) {
      _microXpAmount = notifier.lastMicroXp;
      _showMicroXp = true;
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _showMicroXp = false);
      });
    }

    _updateWakelock(isRunning);

    final screenW = MediaQuery.of(context).size.width;
    final ringSize = screenW - 56;

    return Scaffold(
      appBar: isIdle
          ? AppBar(
              leading: IconButton(icon: const Icon(Icons.menu_rounded), onPressed: () {}),
              title: const Text('FOCUS ARENA'),
              centerTitle: true,
              actions: [
                IconButton(icon: const Icon(Icons.person_outline_rounded), onPressed: () {}),
              ],
            )
          : AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              title: Text(isRunning ? 'FOCUSING' : 'PAUSED',
                  style: AppTextStyles.labelMd.copyWith(color: AppColors.primary, letterSpacing: 2)),
              centerTitle: true,
              actions: [
                IconButton(
                  icon: const Icon(Icons.fullscreen_rounded, color: AppColors.outline),
                  onPressed: _openFullscreen,
                ),
              ],
            ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 8),
                    if (challenge != null && isIdle)
                      _DailyChallengeCard(challenge: challenge, remaining: remaining),
                    if (retention.nudge != null && isIdle)
                      GestureDetector(
                        onTap: () => ref.read(retentionProvider.notifier).dismissNudge(),
                        child: Container(
                          margin: const EdgeInsets.only(top: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppColors.warning.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.warning.withValues(alpha: 0.2)),
                          ),
                          child: Row(
                            children: [
                              const Text('💡', style: TextStyle(fontSize: 16)),
                              const SizedBox(width: 8),
                              Expanded(child: Text(retention.nudge!,
                                  style: AppTextStyles.bodySm.copyWith(color: AppColors.warning))),
                              const Icon(Icons.close, color: AppColors.warning, size: 16),
                            ],
                          ),
                        ),
                      ),
                    if (isIdle) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          FocusRankBadge(rank: rank, compact: true),
                          const Spacer(),
                          if (stats.currentStreak > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.warning.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(100),
                                border: Border.all(color: AppColors.warning.withValues(alpha: 0.2)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text('🔥', style: TextStyle(fontSize: 12)),
                                  const SizedBox(width: 4),
                                  Text('${stats.currentStreak}', style: TextStyle(
                                    color: AppColors.warning, fontSize: 11, fontWeight: FontWeight.w700,
                                  )),
                                ],
                              ),
                            ),
                          const SizedBox(width: 8),
                          Text('Lv.${stats.level}',
                              style: AppTextStyles.labelSm.copyWith(color: AppColors.onSurfaceVariant)),
                        ],
                      ),
                    ],
                    const SizedBox(height: 16),
                    // Timer ring - responsive
                    Center(
                      child: AnimatedBuilder(
                        animation: _pulseAnim,
                        builder: (context, child) => Transform.scale(
                          scale: isRunning && notifier.focusQuality >= 80 ? _pulseAnim.value : 1.0,
                          child: SizedBox(
                            width: ringSize, height: ringSize,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                SizedBox(width: ringSize, height: ringSize,
                                  child: CircularProgressIndicator(value: 1.0, strokeWidth: 3,
                                      backgroundColor: Colors.transparent, color: AppColors.surfaceContainerHigh)),
                                if (isRunning && notifier.focusQuality >= 90)
                                  SizedBox(width: ringSize + 10, height: ringSize + 10,
                                    child: CircularProgressIndicator(value: timerState.progress.clamp(0.0, 1.0),
                                        strokeWidth: 8, backgroundColor: Colors.transparent,
                                        color: AppColors.primary.withValues(alpha: 0.15), strokeCap: StrokeCap.round)),
                                SizedBox(width: ringSize, height: ringSize,
                                  child: CircularProgressIndicator(
                                      value: timerState.progress.clamp(0.0, 1.0), strokeWidth: 3,
                                      backgroundColor: Colors.transparent,
                                      color: AppColors.primary, strokeCap: StrokeCap.round)),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    FittedBox(
                                      child: Text(timerDisplayText,
                                          style: AppTextStyles.timerDisplay.copyWith(color: AppColors.onSurface)),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(isRunning ? 'REMAINING' : 'PAUSED',
                                        style: AppTextStyles.labelSm.copyWith(
                                            color: AppColors.outline, letterSpacing: 3)),
                                    if (isRunning && _showMicroXp)
                                      TweenAnimationBuilder<double>(
                                        tween: Tween(begin: 0, end: 1),
                                        duration: const Duration(milliseconds: 400),
                                        builder: (context, v, _) => Opacity(
                                          opacity: 1 - v,
                                          child: Padding(
                                            padding: const EdgeInsets.only(top: 8),
                                            child: Text('+$_microXpAmount XP',
                                                style: AppTextStyles.labelMd.copyWith(color: AppColors.accentXP)),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (isRunning)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ...List.generate(5, (i) {
                              final filled = i < (notifier.focusQuality / 20).round();
                              return Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 3),
                                child: Icon(
                                  filled ? Icons.circle : Icons.circle_outlined,
                                  size: 8,
                                  color: filled
                                      ? notifier.focusQuality >= 80
                                          ? AppColors.success
                                          : notifier.focusQuality >= 50
                                              ? AppColors.warning
                                              : AppColors.danger
                                      : AppColors.outline,
                                ),
                              );
                            }),
                            const SizedBox(width: 8),
                            Text('Focus ${notifier.focusQuality}%',
                                style: AppTextStyles.labelXs.copyWith(
                                    color: notifier.focusQuality >= 80
                                        ? AppColors.success : AppColors.outline)),
                            if (notifier.pauseCount > 0) ...[
                              const SizedBox(width: 12),
                              Text('${notifier.pauseCount} pause${notifier.pauseCount > 1 ? 's' : ''}',
                                  style: AppTextStyles.labelXs.copyWith(color: AppColors.outline)),
                            ],
                          ],
                        ),
                      ),
                    const SizedBox(height: 20),
                    // HH:MM:SS input when idle
                    if (isIdle) ...[
                      SizedBox(
                        width: ringSize,
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(child: _TimeField(ctrl: _hourCtrl, label: 'HH', onChanged: (_) => setState(() {}))),
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 3),
                                  child: Text(':', style: TextStyle(color: AppColors.onSurface, fontSize: 28, fontWeight: FontWeight.w700)),
                                ),
                                Expanded(child: _TimeField(ctrl: _minCtrl, label: 'MM', onChanged: (_) => setState(() {}))),
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 3),
                                  child: Text(':', style: TextStyle(color: AppColors.onSurface, fontSize: 28, fontWeight: FontWeight.w700)),
                                ),
                                Expanded(child: _TimeField(ctrl: _secCtrl, label: 'SS', onChanged: (_) => setState(() {}))),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text('${_totalSeconds ~/ 3600}h ${(_totalSeconds % 3600) ~/ 60}m ${_totalSeconds % 60}s',
                                style: AppTextStyles.labelSm.copyWith(color: AppColors.onSurfaceVariant)),
                            const SizedBox(height: 16),
                            AppButton(
                              label: _totalSeconds > 0 ? 'Start Focus' : 'Set a duration',
                              icon: Icons.play_arrow_rounded,
                              onPressed: _totalSeconds > 0
                                  ? () {
                                      HapticFeedback.lightImpact();
                                      ref.read(timerProvider.notifier).start(_totalSeconds);
                                    }
                                  : null,
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: AppButton(
                                    label: '⚡ Quick (5m)',
                                    style: AppButtonStyle.outlined,
                                    height: 48,
                                    onPressed: () {
                                      HapticFeedback.lightImpact();
                                      ref.read(timerProvider.notifier).start(300);
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: AppButton(
                                    label: '⚡ Quick (25m)',
                                    style: AppButtonStyle.outlined,
                                    height: 48,
                                    onPressed: () {
                                      HapticFeedback.lightImpact();
                                      ref.read(timerProvider.notifier).start(1500);
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                    // Pause/Resume/Stop controls
                    if (!isIdle) ...[
                      SizedBox(
                        width: ringSize,
                        child: Row(children: [
                          Expanded(
                            child: AppButton(
                              label: isRunning ? 'Pause' : 'Resume',
                              icon: isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
                              style: AppButtonStyle.primary,
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                if (isRunning) ref.read(timerProvider.notifier).pause();
                                else ref.read(timerProvider.notifier).resume();
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(child: AppButton(label: 'Stop', icon: Icons.stop_rounded,
                              style: AppButtonStyle.outlined,
                              onPressed: () {
                                HapticFeedback.mediumImpact();
                                _updateWakelock(false);
                                ref.read(timerProvider.notifier).stop();
                              })),
                        ]),
                      ),
                      const SizedBox(height: 12),
                      // Keep awake toggle
                      GestureDetector(
                        onTap: () => setState(() => _keepAwake = !_keepAwake),
                        child: Container(
                          width: ringSize,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _keepAwake ? Icons.brightness_medium : Icons.brightness_low,
                                color: _keepAwake ? AppColors.primary : AppColors.outline,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Text('Keep screen awake',
                                  style: AppTextStyles.labelSm.copyWith(
                                      color: _keepAwake ? AppColors.onSurface : AppColors.outline)),
                              const Spacer(),
                              Switch(
                                value: _keepAwake,
                                onChanged: (v) => setState(() => _keepAwake = v),
                                activeThumbColor: AppColors.primary,
                                activeTrackColor: AppColors.primary.withValues(alpha: 0.3),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    // XP + Next Unlock
                    AppCard(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Level ${stats.level}',
                                  style: AppTextStyles.labelMd.copyWith(color: AppColors.primary)),
                              Text('${stats.totalXP} XP',
                                  style: AppTextStyles.labelSm.copyWith(color: AppColors.onSurfaceVariant)),
                            ],
                          ),
                          if (stats.hasActiveXpBoost)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Row(
                                children: [
                                  const Icon(Icons.bolt, color: AppColors.warning, size: 14),
                                  const SizedBox(width: 4),
                                  Text('${stats.xpBoostMultiplier}x XP Boost active',
                                      style: AppTextStyles.labelXs.copyWith(color: AppColors.warning)),
                                ],
                              ),
                            ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: LinearProgressIndicator(
                              value: (stats.totalXP % 100) / 100,
                              minHeight: 6,
                              backgroundColor: const Color(0xFF1A1A1A),
                              color: AppColors.primary,
                            ),
                          ),
                          if (nextRank != null) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Text('Next: ${nextRank.icon} ${nextRank.title}',
                                    style: AppTextStyles.labelXs.copyWith(color: nextRank.color)),
                                const Spacer(),
                                Text('${_xpToNextRank(stats, nextRank)} XP needed',
                                    style: AppTextStyles.labelXs.copyWith(color: AppColors.outline)),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  int _xpToNextRank(dynamic stats, FocusRank nextRank) {
    final currentLevel = stats.level as int;
    final currentStreak = stats.currentStreak as int;
    final currentMinutes = (stats.totalFocusSeconds as int) ~/ 60;

    int needed = 0;
    if (currentLevel < nextRank.minLevel) needed += (nextRank.minLevel - currentLevel) * 100;
    if (currentStreak < nextRank.minStreak) needed += (nextRank.minStreak - currentStreak) * 20;
    if (currentMinutes < nextRank.minTotalMinutes) needed += (nextRank.minTotalMinutes - currentMinutes) ~/ 10;
    return needed.clamp(0, 99999);
  }
}

class _TimeField extends StatelessWidget {
  final TextEditingController ctrl;
  final String label;
  final ValueChanged<String> onChanged;
  const _TimeField({required this.ctrl, required this.label, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: ctrl,
      keyboardType: TextInputType.number,
      textAlign: TextAlign.center,
      maxLength: 2,
      style: const TextStyle(color: AppColors.onSurface, fontSize: 32, fontWeight: FontWeight.w700),
      decoration: InputDecoration(
        counterText: '',
        hintText: label,
        hintStyle: TextStyle(color: AppColors.outline.withValues(alpha: 0.4), fontSize: 32, fontWeight: FontWeight.w700),
        filled: true,
        fillColor: AppColors.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
      onChanged: (v) {
        final filtered = v.replaceAll(RegExp(r'[^0-9]'), '');
        if (filtered != v) {
          ctrl.text = filtered;
          ctrl.selection = TextSelection.collapsed(offset: filtered.length);
        }
        onChanged(v);
      },
    );
  }
}

class _FullscreenTimer extends ConsumerStatefulWidget {
  final bool keepAwake;
  final VoidCallback onClose;
  const _FullscreenTimer({required this.keepAwake, required this.onClose});

  @override
  ConsumerState<_FullscreenTimer> createState() => _FullscreenTimerState();
}

class _FullscreenTimerState extends ConsumerState<_FullscreenTimer>
    with TickerProviderStateMixin {
  bool _landscape = false;
  bool _keepAwake = true;
  late AnimationController _fsPulseCtrl;
  late Animation<double> _fsPulseAnim;

  @override
  void initState() {
    super.initState();
    _keepAwake = widget.keepAwake;
    if (_keepAwake) WakelockPlus.enable();
    _fsPulseCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
    _fsPulseAnim = Tween<double>(begin: 1.0, end: 1.03).animate(
      CurvedAnimation(parent: _fsPulseCtrl, curve: Curves.easeInOut),
    );
    _fsPulseCtrl.repeat(reverse: true);
  }

  @override
  void dispose() {
    _fsPulseCtrl.dispose();
    if (!widget.keepAwake && !_keepAwake) {
      WakelockPlus.disable();
    }
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    widget.onClose();
    super.dispose();
  }

  void _toggleOrientation() {
    setState(() => _landscape = !_landscape);
    if (_landscape) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } else {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final timerState = ref.watch(timerProvider);
    final isRunning = timerState.sessionState == SessionState.running;
    final notifier = ref.read(timerProvider.notifier);

    final hours = timerState.remainingSeconds ~/ 3600;
    final minutes = (timerState.remainingSeconds % 3600) ~/ 60;
    final seconds = timerState.remainingSeconds % 60;
    final display = hours > 0
        ? '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}'
        : '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';

    final size = MediaQuery.of(context).size;
    final isLandscape = size.width > size.height;
    final ringSize = isLandscape ? size.height * 0.75 : size.width * 0.88;

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: () => Navigator.of(context).pop(),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Main content - adapts to orientation
            Center(
              child: AnimatedBuilder(
                animation: _fsPulseAnim,
                builder: (context, child) => Transform.scale(
                  scale: isRunning ? _fsPulseAnim.value : 1.0,
                  child: isLandscape
                      ? _buildLandscapeLayout(size, ringSize, display, isRunning, notifier)
                      : _buildPortraitLayout(ringSize, display, isRunning, notifier, timerState),
                ),
              ),
            ),
            // Top bar with controls
            Positioned(
              top: MediaQuery.of(context).padding.top + 8,
              left: 0, right: 0,
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: AppColors.outline, size: 28),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const Spacer(),
                  // Orientation toggle
                  IconButton(
                    icon: Icon(
                      _landscape ? Icons.screen_rotation : Icons.screen_rotation_alt_rounded,
                      color: AppColors.outline,
                      size: 24,
                    ),
                    onPressed: _toggleOrientation,
                  ),
                  // Keep awake toggle
                  IconButton(
                    icon: Icon(
                      _keepAwake ? Icons.brightness_medium : Icons.brightness_low,
                      color: _keepAwake ? AppColors.primary : AppColors.outline,
                      size: 24,
                    ),
                    onPressed: () {
                      setState(() => _keepAwake = !_keepAwake);
                      if (_keepAwake) WakelockPlus.enable();
                      else WakelockPlus.disable();
                    },
                  ),
                ],
              ),
            ),
            // Control buttons
            Positioned(
              bottom: MediaQuery.of(context).padding.bottom + 32,
              left: 0, right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLow.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _fsButton(
                          icon: isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
                          label: isRunning ? 'Pause' : 'Resume',
                          onTap: () {
                            HapticFeedback.lightImpact();
                            if (isRunning) notifier.pause();
                            else notifier.resume();
                          },
                        ),
                        const SizedBox(width: 4),
                        Container(width: 1, height: 32, color: AppColors.cardBorder),
                        const SizedBox(width: 4),
                        _fsButton(
                          icon: Icons.stop_rounded,
                          label: 'Stop',
                          onTap: () {
                            HapticFeedback.mediumImpact();
                            notifier.stop();
                            Navigator.of(context).pop();
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Tap hint
            Positioned(
              top: MediaQuery.of(context).padding.top + 58,
              left: 0, right: 0,
              child: IgnorePointer(
                child: Center(
                  child: Text('Tap anywhere to exit',
                      style: AppTextStyles.labelXs.copyWith(color: AppColors.outline.withValues(alpha: 0.4))),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPortraitLayout(double ringSize, String display, bool isRunning, TimerNotifier notifier, TimerState timerState) {
    return SizedBox(
      width: ringSize, height: ringSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(value: 1.0, strokeWidth: 4,
              backgroundColor: Colors.transparent, color: AppColors.surfaceContainerHigh),
          CircularProgressIndicator(
              value: timerState.progress.clamp(0.0, 1.0), strokeWidth: 4,
              backgroundColor: Colors.transparent,
              color: AppColors.primary, strokeCap: StrokeCap.round),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FittedBox(
                child: Text(display,
                    style: TextStyle(
                      color: AppColors.onSurface,
                      fontSize: ringSize * 0.18,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -2,
                    )),
              ),
              const SizedBox(height: 8),
              FittedBox(
                child: Text(isRunning ? 'FOCUSING' : 'PAUSED',
                    style: AppTextStyles.labelMd.copyWith(
                        color: AppColors.outline, letterSpacing: 4, fontSize: 14)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLandscapeLayout(Size size, double ringSize, String display, bool isRunning, TimerNotifier notifier) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Timer ring
        SizedBox(
          width: ringSize, height: ringSize,
          child: CircularProgressIndicator(
              value: 1.0, strokeWidth: 4,
              backgroundColor: Colors.transparent, color: AppColors.surfaceContainerHigh),
        ),
        // Time display to the side
        Padding(
          padding: const EdgeInsets.only(left: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(display,
                  style: TextStyle(
                    color: AppColors.onSurface,
                    fontSize: ringSize * 0.15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -2,
                  )),
              const SizedBox(height: 8),
              Text(isRunning ? 'FOCUSING' : 'PAUSED',
                  style: AppTextStyles.labelMd.copyWith(
                      color: AppColors.outline, letterSpacing: 4, fontSize: 14)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _fsButton({required IconData icon, required String label, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.onSurface, size: 22),
            const SizedBox(width: 6),
            Text(label, style: AppTextStyles.labelMd.copyWith(color: AppColors.onSurface)),
          ],
        ),
      ),
    );
  }
}

class _DailyChallengeCard extends StatelessWidget {
  final dynamic challenge;
  final Duration? remaining;
  const _DailyChallengeCard({required this.challenge, this.remaining});

  @override
  Widget build(BuildContext context) {
    final isComplete = challenge.completed;
    final hours = remaining?.inHours ?? 0;
    final mins = remaining?.inMinutes.remainder(60) ?? 0;
    final isUrgent = !isComplete && hours < 3;
    return AppCard(
      padding: const EdgeInsets.all(12),
      borderColor: isComplete ? AppColors.secondary.withValues(alpha: 0.4)
          : isUrgent ? AppColors.danger.withValues(alpha: 0.3) : AppColors.primary.withValues(alpha: 0.2),
      child: Row(
        children: [
          Container(width: 36, height: 36,
            decoration: BoxDecoration(
              color: isComplete ? AppColors.secondary.withValues(alpha: 0.15)
                  : isUrgent ? AppColors.danger.withValues(alpha: 0.1) : AppColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8)),
            child: Center(child: Text(challenge.icon, style: const TextStyle(fontSize: 18)))),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text(isComplete ? 'Done!' : 'Daily',
                  style: AppTextStyles.labelSm.copyWith(color: isComplete ? AppColors.secondary : AppColors.primary)),
              const Spacer(),
              if (challenge.completed) XpBadge(xp: challenge.rewardXP)
              else Text('${challenge.progress}/${challenge.target}',
                  style: AppTextStyles.labelXs.copyWith(color: AppColors.onSurfaceVariant)),
            ]),
            const SizedBox(height: 2),
            Text(challenge.title, style: AppTextStyles.bodySm.copyWith(color: AppColors.onSurfaceVariant)),
            const SizedBox(height: 4),
            Row(children: [
              Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(value: challenge.progressFraction, minHeight: 4,
                      backgroundColor: const Color(0xFF1A1A1A),
                      color: isComplete ? AppColors.secondary : AppColors.primary))),
              if (!isComplete) ...[
                const SizedBox(width: 6),
                Icon(isUrgent ? Icons.access_time_filled : Icons.access_time,
                    color: isUrgent ? AppColors.danger : AppColors.outline, size: 12),
                const SizedBox(width: 2),
                Text('${hours}h ${mins.toString().padLeft(2, '0')}m',
                    style: AppTextStyles.labelXs.copyWith(color: isUrgent ? AppColors.danger : AppColors.outline)),
              ],
            ]),
          ])),
        ],
      ),
    );
  }
}
