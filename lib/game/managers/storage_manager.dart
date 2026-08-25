import 'package:shared_preferences/shared_preferences.dart';

import '../../config/game_config.dart';

enum EffectQuality { low, medium, high }
enum VisualTheme { space, retro, neon, monochrome }

/// Persistent player state, settings, and versioned saves.
class StorageManager {
  static final StorageManager instance = StorageManager._();
  StorageManager._();

  static const _kVersion = 'save_version';
  static const _kBestScore = 'best_score';
  static const _kBestTime = 'best_time';
  static const _kMostCoins = 'most_coins';
  static const _kMostDestroyed = 'most_destroyed';
  static const _kLifetimeCoins = 'lifetime_coins';
  static const _kRunsPlayed = 'runs_played';
  static const _kTutorialSeen = 'tutorial_seen';
  static const _kHaptics = 'haptics';
  static const _kMusic = 'music';
  static const _kSfx = 'sfx';
  static const _kMasterVol = 'master_volume';
  static const _kHighContrast = 'high_contrast';
  static const _kReducedMotion = 'reduced_motion';
  static const _kMonochrome = 'monochrome';
  static const _kColorblind = 'colorblind';
  static const _kQuality = 'effect_quality';
  static const _kTheme = 'visual_theme';
  static const _kConfirmQuit = 'confirm_quit';

  int bestScore = 0;
  double bestTime = 0;
  int mostCoins = 0;
  int mostDestroyed = 0;
  int lifetimeCoins = 0;
  int runsPlayed = 0;
  bool tutorialSeen = false;

  bool haptics = true;
  bool music = true;
  bool sfx = true;
  double masterVolume = 1.0;
  bool highContrast = false;
  bool reducedMotion = false;
  bool monochrome = false;
  bool colorblindSupport = false;
  EffectQuality effectQuality = EffectQuality.high;
  VisualTheme visualTheme = VisualTheme.space;
  bool confirmQuit = true;

  SharedPreferences? _prefs;
  bool _loaded = false;

  Future<void> load() async {
    if (_loaded) return;
    try {
      _prefs = await SharedPreferences.getInstance();
      final version = _prefs!.getInt(_kVersion) ?? 0;
      if (version > GameConfig.saveVersion) {
        // Future save — keep what we understand.
      }
      bestScore = _prefs!.getInt(_kBestScore) ?? 0;
      bestTime = _prefs!.getDouble(_kBestTime) ?? 0;
      mostCoins = _prefs!.getInt(_kMostCoins) ?? 0;
      mostDestroyed = _prefs!.getInt(_kMostDestroyed) ?? 0;
      lifetimeCoins = _prefs!.getInt(_kLifetimeCoins) ?? 0;
      runsPlayed = _prefs!.getInt(_kRunsPlayed) ?? 0;
      tutorialSeen = _prefs!.getBool(_kTutorialSeen) ?? false;
      haptics = _prefs!.getBool(_kHaptics) ?? true;
      music = _prefs!.getBool(_kMusic) ?? true;
      sfx = _prefs!.getBool(_kSfx) ?? true;
      masterVolume = _prefs!.getDouble(_kMasterVol) ?? 1.0;
      highContrast = _prefs!.getBool(_kHighContrast) ?? false;
      reducedMotion = _prefs!.getBool(_kReducedMotion) ?? false;
      monochrome = _prefs!.getBool(_kMonochrome) ?? false;
      colorblindSupport = _prefs!.getBool(_kColorblind) ?? false;
      confirmQuit = _prefs!.getBool(_kConfirmQuit) ?? true;
      effectQuality = EffectQuality.values[
          (_prefs!.getInt(_kQuality) ?? EffectQuality.high.index)
              .clamp(0, EffectQuality.values.length - 1)];
      visualTheme = VisualTheme.values[
          (_prefs!.getInt(_kTheme) ?? VisualTheme.space.index)
              .clamp(0, VisualTheme.values.length - 1)];
      _loaded = true;
    } catch (_) {
      _loaded = true;
    }
  }

  Future<void> _setInt(String k, int v) async {
    try {
      await _prefs?.setInt(k, v);
    } catch (_) {}
  }

  Future<void> _setDouble(String k, double v) async {
    try {
      await _prefs?.setDouble(k, v);
    } catch (_) {}
  }

  Future<void> _setBool(String k, bool v) async {
    try {
      await _prefs?.setBool(k, v);
    } catch (_) {}
  }

  Future<void> recordRun({
    required int score,
    required double time,
    required int coins,
    required int destroyed,
  }) async {
    runsPlayed++;
    lifetimeCoins += coins;
    var changed = false;
    if (score > bestScore) {
      bestScore = score;
      changed = true;
      await _setInt(_kBestScore, bestScore);
    }
    if (time > bestTime) {
      bestTime = time;
      await _setDouble(_kBestTime, bestTime);
    }
    if (coins > mostCoins) {
      mostCoins = coins;
      await _setInt(_kMostCoins, mostCoins);
    }
    if (destroyed > mostDestroyed) {
      mostDestroyed = destroyed;
      await _setInt(_kMostDestroyed, mostDestroyed);
    }
    await _setInt(_kRunsPlayed, runsPlayed);
    await _setInt(_kLifetimeCoins, lifetimeCoins);
    await _prefs?.setInt(_kVersion, GameConfig.saveVersion);
    if (changed) {
      // best score already saved
    }
  }

  Future<void> markTutorialSeen() async {
    tutorialSeen = true;
    await _setBool(_kTutorialSeen, true);
  }

  Future<void> saveSettings() async {
    await _setBool(_kHaptics, haptics);
    await _setBool(_kMusic, music);
    await _setBool(_kSfx, sfx);
    await _setDouble(_kMasterVol, masterVolume);
    await _setBool(_kHighContrast, highContrast);
    await _setBool(_kReducedMotion, reducedMotion);
    await _setBool(_kMonochrome, monochrome);
    await _setBool(_kColorblind, colorblindSupport);
    await _setBool(_kConfirmQuit, confirmQuit);
    await _setInt(_kQuality, effectQuality.index);
    await _setInt(_kTheme, visualTheme.index);
    await _prefs?.setInt(_kVersion, GameConfig.saveVersion);
  }

  bool get isFirstRun => runsPlayed == 0;
  bool get beginnerProtection => runsPlayed < 4;
}
