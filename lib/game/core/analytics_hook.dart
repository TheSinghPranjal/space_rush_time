/// Analytics hook interface. All game events flow through here.
class AnalyticsHook {
  static final AnalyticsHook _instance = AnalyticsHook._();
  factory AnalyticsHook() => _instance;
  AnalyticsHook._();

  final List<Function(String event, Map<String, dynamic> data)> _listeners = [];

  void addListener(Function(String, Map<String, dynamic>) listener) {
    _listeners.add(listener);
  }

  void removeListener(Function(String, Map<String, dynamic>) listener) {
    _listeners.remove(listener);
  }

  void emit(String event, [Map<String, dynamic> data = const {}]) {
    for (final listener in _listeners) {
      listener(event, data);
    }
  }

  void gameStarted() => emit('game_started');
  void gamePaused(double time) => emit('game_paused', {'time': time});
  void gameResumed(double time) => emit('game_resumed', {'time': time});
  void gameOver(int score, double time) =>
      emit('game_over', {'score': score, 'time': time});
  void coinCollected(int total) => emit('coin_collected', {'total': total});
  void powerCollected(String type) =>
      emit('power_collected', {'type': type});
  void powerExpired(String type) => emit('power_expired', {'type': type});
  void obstacleDestroyed(String type) =>
      emit('obstacle_destroyed', {'type': type});
  void highScore(int score) => emit('high_score', {'score': score});
}
