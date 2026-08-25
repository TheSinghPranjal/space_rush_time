/// Audio event types that map to sounds.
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
}

/// Centralized audio manager. Uses an event-based system.
/// Actual audio playback is configurable; stubs are provided for integration.
class AudioManager {
  static final AudioManager _instance = AudioManager._();
  factory AudioManager() => _instance;
  AudioManager._();

  bool enabled = true;
  double masterVolume = 1.0;
  bool musicEnabled = true;
  bool sfxEnabled = true;

  final Map<AudioEvent, double> _volumes = {
    AudioEvent.gameStart: 0.8,
    AudioEvent.coinCollect: 0.4,
    AudioEvent.powerCollect: 0.7,
    AudioEvent.gunFire: 0.6,
    AudioEvent.bulletHit: 0.5,
    AudioEvent.obstacleBreak: 0.6,
    AudioEvent.shieldHit: 0.8,
    AudioEvent.gameOver: 0.9,
    AudioEvent.newHighScore: 0.9,
    AudioEvent.buttonPress: 0.3,
    AudioEvent.nearMiss: 0.3,
  };

  void play(AudioEvent event) {
    if (!enabled || !sfxEnabled) return;
    final volume = (_volumes[event] ?? 0.5) * masterVolume;
    // In production, this would trigger the actual audio player.
    // For now, it's a hook ready for audioplayers integration.
    _emitPlay(event, volume);
  }

  void _emitPlay(AudioEvent event, double volume) {
    // Future: map event to asset path and play via AudioPlayer.
    // Example:
    //   final player = AudioPlayer();
    //   player.play(AssetSource(_eventToPath(event)), volume: volume);
  }

  String _eventToPath(AudioEvent event) {
    switch (event) {
      case AudioEvent.gameStart:
        return 'audio/game_start.mp3';
      case AudioEvent.coinCollect:
        return 'audio/coin.mp3';
      case AudioEvent.powerCollect:
        return 'audio/power_up.mp3';
      case AudioEvent.gunFire:
        return 'audio/gun_fire.mp3';
      case AudioEvent.bulletHit:
        return 'audio/bullet_hit.mp3';
      case AudioEvent.obstacleBreak:
        return 'audio/obstacle_break.mp3';
      case AudioEvent.shieldHit:
        return 'audio/shield_hit.mp3';
      case AudioEvent.gameOver:
        return 'audio/game_over.mp3';
      case AudioEvent.newHighScore:
        return 'audio/new_high_score.mp3';
      case AudioEvent.buttonPress:
        return 'audio/button_press.mp3';
      case AudioEvent.nearMiss:
        return 'audio/near_miss.mp3';
    }
  }

  void setVolume(AudioEvent event, double volume) {
    _volumes[event] = volume.clamp(0.0, 1.0);
  }

  void toggleSfx() {
    sfxEnabled = !sfxEnabled;
  }

  void toggleMusic() {
    musicEnabled = !musicEnabled;
  }

  void reset() {
    enabled = true;
    masterVolume = 1.0;
    sfxEnabled = true;
    musicEnabled = true;
  }
}
