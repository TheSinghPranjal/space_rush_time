import 'storage_manager.dart';
import '../../config/game_config.dart';

class ScoreManager {
  int score = 0;
  int coinCount = 0;
  int totalCoinsThisRun = 0;
  int bestScore = 0;
  double survivalTime = 0;
  int obstaclesDestroyed = 0;
  int _survivalTickAccumulator = 0;
  bool wasNewBest = false;

  void bindBest(int stored) {
    bestScore = stored;
  }

  void updateSurvivalScore(double dt, double scoreMultiplier) {
    survivalTime += dt;
    final ticks = survivalTime.floor();
    if (ticks > _survivalTickAccumulator) {
      final newTicks = ticks - _survivalTickAccumulator;
      _survivalTickAccumulator = ticks;
      score += (GameConfig.survivalScorePerSecond * newTicks * scoreMultiplier)
          .round();
    }
  }

  /// Awards [coinValue] score for one collected coin. Coin count is always +1.
  int addCoin(int coinValue) {
    coinCount += 1;
    totalCoinsThisRun += 1;
    score += coinValue;
    return coinValue;
  }

  void addObstacleDestroy() {
    obstaclesDestroyed++;
  }

  bool checkAndSetNewBest() {
    wasNewBest = score > bestScore && score > 0;
    if (wasNewBest) {
      bestScore = score;
    }
    return wasNewBest;
  }

  Future<void> persist(StorageManager storage) {
    return storage.recordRun(
      score: score,
      time: survivalTime,
      coins: coinCount,
      destroyed: obstaclesDestroyed,
    );
  }

  void reset() {
    score = 0;
    coinCount = 0;
    totalCoinsThisRun = 0;
    survivalTime = 0;
    _survivalTickAccumulator = 0;
    obstaclesDestroyed = 0;
    wasNewBest = false;
  }

  String get formattedSurvivalTime {
    final total = survivalTime.isFinite ? survivalTime : 0.0;
    final mins = (total / 60).floor();
    final secs = (total % 60).floor();
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }
}
