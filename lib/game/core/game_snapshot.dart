/// Frozen snapshot of the game state at the instant of death.
class GameSnapshot {
  final double survivalTime;
  final int coinCount;
  final int score;
  final int bestScore;
  final double maxSpeedReached;
  final int powersUsed;
  final int obstaclesDestroyed;
  final Map<String, double> activePowerTimers;
  final double currentSpeed;
  final double currentDifficultyMultiplier;
  final bool wasNewBest;

  const GameSnapshot({
    required this.survivalTime,
    required this.coinCount,
    required this.score,
    required this.bestScore,
    required this.maxSpeedReached,
    required this.powersUsed,
    required this.obstaclesDestroyed,
    required this.activePowerTimers,
    required this.currentSpeed,
    required this.currentDifficultyMultiplier,
    this.wasNewBest = false,
  });
}
