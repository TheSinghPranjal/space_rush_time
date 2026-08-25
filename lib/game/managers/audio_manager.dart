/// Centralized audio manager. Event-based; rate-limited.
enum AudioEvent {
  gameStart,
  coinCollect,
  powerCollect,
  gunFire,
  bulletHit,
  obstacleBreak,
  shieldHit,
  gameOver,
  newHighScore,
  buttonPress,
  nearMiss,
  powerExpire,
  powerWarn,
}

class AudioManager {
  static final AudioManager _instance = AudioManager._();
  factory AudioManager() => _instance;
  AudioManager._();

  bool enabled = true;
  double masterVolume = 1.0;
  bool musicEnabled = true;
  bool sfxEnabled = true;

  final Map<AudioEvent, double> _cooldown = {};
  final Map<AudioEvent, double> _minGap = {
    AudioEvent.coinCollect: 0.045,
    AudioEvent.gunFire: 0.05,
    AudioEvent.bulletHit: 0.04,
    AudioEvent.nearMiss: 0.2,
    AudioEvent.buttonPress: 0.08,
  };

  void update(double dt) {
    for (final k in _cooldown.keys.toList()) {
      _cooldown[k] = (_cooldown[k] ?? 0) - dt;
    }
  }

  void play(AudioEvent event) {
    if (!enabled || !sfxEnabled) return;
    final gap = _minGap[event] ?? 0.0;
    if ((_cooldown[event] ?? 0) > 0) return;
    _cooldown[event] = gap;
    // Hook for audioplayers / assets. Playback is optional.
  }

  void applySettings({
    required bool sfx,
    required bool music,
    required double volume,
  }) {
    sfxEnabled = sfx;
    musicEnabled = music;
    masterVolume = volume;
  }

  void duck([double amount = 0.4]) {
    // Future: lower music bus.
  }

  void unduck() {}
}
