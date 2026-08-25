import 'package:shared_preferences/shared_preferences.dart';

import '../../config/game_config.dart';

class ScoreManager {
  int score = 0;
  int coinCount = 0;
  int totalCoinsThisRun = 0;
  int bestScore = 0;
  double survivalTime = 0;
  int obstaclesDestroyed = 0;
  int _survivalTickAccumulator = 0;
  static const String _bestScoreKey = 'best_score';

  void updateSurvivalScore(double dt, double scoreMultiplier) {
    survivalTime += dt;
    final ticks = survivalTime.floor();
    if (ticks > _survivalTickAccumulator) {
      final newTicks = ticks - _survivalTickAccumulator;
      _survivalTickAccumulator = ticks;
      score += (GameConfig.survivalScorePerSecond * newTicks * scoreMultiplier).round();
    }
  }

  int addCoin(int coinValue) {
    coinCount += coinValue;
    totalCoinsThisRun += coinValue;
    score += coinValue;
    return coinValue;
  }

  void addObstacleDestroy() {
    obstaclesDestroyed++;
  }

  bool checkAndSetNewBest() {
    if (score > bestScore) {
      bestScore = score;
      _saveBestScore();
      return true;
    }
    return false;
  }

  Future<void> loadBestScore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      bestScore = prefs.getInt(_bestScoreKey) ?? 0;
    } catch (_) {
      bestScore = 0;
    }
  }

  Future<void> _saveBestScore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_bestScoreKey, bestScore);
    } catch (_) {}
  }

  void reset() {
    score = 0;
    coinCount = 0;
    totalCoinsThisRun = 0;
    survivalTime = 0;
    _survivalTickAccumulator = 0;
    obstaclesDestroyed = 0;
  }

  String get formattedSurvivalTime {
    final mins = (survivalTime / 60).floor();
    final secs = (survivalTime % 60).floor();
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }
}
