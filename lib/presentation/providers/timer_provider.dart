import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/enums/session_state.dart';
import '../../data/datasources/local_storage.dart';
import '../../data/models/session_model.dart';
import 'stats_provider.dart';

final timerProvider = NotifierProvider<TimerNotifier, TimerState>(TimerNotifier.new);

class TimerNotifier extends Notifier<TimerState> {
  Timer? _ticker;
  DateTime? _startTime;
  int _elapsedBeforePause = 0;
  DateTime? _sessionStartedAt;
  int _pauseCount = 0;
  int _currentMilestoneMinutes = 0;
  bool _microXpShownAtCurrentMilestone = false;

  int get _currentElapsed {
    if (_startTime == null) return _elapsedBeforePause;
    return _elapsedBeforePause + DateTime.now().difference(_startTime!).inSeconds;
  }

  int get focusQuality {
    final target = state.targetSeconds;
    if (target <= 0) return 100;
    final completion = (_currentElapsed / target).clamp(0.0, 1.0);
    final pausePenalty = _pauseCount * 3;
    final quality = (completion * 100) - pausePenalty;
    return quality.round().clamp(10, 100);
  }

  bool get shouldShowMicroXp {
    final minutes = _currentElapsed ~/ 60;
    if (minutes > _currentMilestoneMinutes && minutes > 0 && minutes % 2 == 0) {
      if (!_microXpShownAtCurrentMilestone) {
        _microXpShownAtCurrentMilestone = true;
        _currentMilestoneMinutes = minutes;
        return true;
      }
    }
    if (minutes % 2 != 0) {
      _microXpShownAtCurrentMilestone = false;
    }
    return false;
  }

  int get lastMicroXp => _currentMilestoneMinutes * 2;
  int get pauseCount => _pauseCount;

  @override
  TimerState build() {
    ref.onDispose(() => _ticker?.cancel());
    _tryRestoreSession();
    return TimerState.initial();
  }

  void _tryRestoreSession() {
    final saved = LocalStorage.getInProgress();
    if (saved == null) return;
    final elapsed = saved.completedSeconds;
    final target = saved.targetMinutes * 60;
    if (elapsed >= target * 0.5) {
      ref.read(statsProvider.notifier).completeSession(
        completedSeconds: elapsed,
        targetSeconds: target,
        startedAt: saved.startedAt,
      );
    }
    LocalStorage.clearInProgress();
  }

  void start(int durationSeconds) {
    _startTime = DateTime.now();
    _elapsedBeforePause = 0;
    _sessionStartedAt = DateTime.now();
    _pauseCount = 0;
    _currentMilestoneMinutes = 0;
    _microXpShownAtCurrentMilestone = false;

    state = TimerState(
      sessionState: SessionState.running,
      targetSeconds: durationSeconds,
      remainingSeconds: durationSeconds,
      progress: 0.0,
    );
    _persistInProgress();
    _startTicker();
  }

  void pause() {
    if (state.sessionState != SessionState.running) return;
    _elapsedBeforePause = _currentElapsed;
    _startTime = null;
    _ticker?.cancel();
    _pauseCount++;
    state = state.copyWith(sessionState: SessionState.paused);
    _persistInProgress();
  }

  void resume() {
    if (state.sessionState != SessionState.paused) return;
    _startTime = DateTime.now();
    state = state.copyWith(sessionState: SessionState.running);
    _startTicker();
  }

  void stop() {
    _ticker?.cancel();
    _startTime = null;
    state = TimerState.initial();
    LocalStorage.clearInProgress();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 200), (_) {
      final remaining = (state.targetSeconds - _currentElapsed).clamp(0, state.targetSeconds);
      if (remaining <= 0) {
        _complete();
        return;
      }
      state = state.copyWith(
        remainingSeconds: remaining,
        progress: 1.0 - (remaining / state.targetSeconds),
      );
    });
  }

  void _complete() {
    _ticker?.cancel();
    _startTime = null;
    state = state.copyWith(sessionState: SessionState.completed);

    ref.read(statsProvider.notifier).completeSession(
      completedSeconds: _elapsedBeforePause,
      targetSeconds: state.targetSeconds,
      startedAt: _sessionStartedAt ?? DateTime.now(),
    );
    LocalStorage.clearInProgress();
  }

  void _persistInProgress() {
    LocalStorage.saveInProgress(SessionModel(
      id: 'in_progress',
      startedAt: _sessionStartedAt ?? DateTime.now(),
      endedAt: null,
      targetMinutes: (state.targetSeconds / 60).ceil(),
      completedSeconds: _currentElapsed,
      penaltySeconds: 0,
      focusScore: focusQuality / 100.0,
      xpEarned: 0,
      sessionTypeIndex: 0,
    ));
  }
}
