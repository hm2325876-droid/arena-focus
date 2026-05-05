enum SessionState { idle, running, paused, completed }

enum SessionType { focus, shortBreak, longBreak }

class TimerState {
  final SessionState sessionState;
  final int targetSeconds;
  final int remainingSeconds;
  final double progress;

  const TimerState({
    this.sessionState = SessionState.idle,
    this.targetSeconds = 0,
    this.remainingSeconds = 0,
    this.progress = 0.0,
  });

  TimerState copyWith({
    SessionState? sessionState,
    int? targetSeconds,
    int? remainingSeconds,
    double? progress,
  }) {
    return TimerState(
      sessionState: sessionState ?? this.sessionState,
      targetSeconds: targetSeconds ?? this.targetSeconds,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      progress: progress ?? this.progress,
    );
  }

  factory TimerState.initial() => const TimerState();
}
