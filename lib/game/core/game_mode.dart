/// Future-proof game-mode architecture. Endless is the first-release default.
enum GameModeId { endless, timeAttack, coinRush, bossRun, hardcore }

class GameMode {
  final GameModeId id;
  final String name;
  final bool endless;
  final double? timeLimit;
  final double spawnIntervalScale;
  final double coinValueScale;
  final bool powersEnabled;

  const GameMode({
    required this.id,
    required this.name,
    this.endless = true,
    this.timeLimit,
    this.spawnIntervalScale = 1.0,
    this.coinValueScale = 1.0,
    this.powersEnabled = true,
  });

  static const GameMode endlessMode = GameMode(
    id: GameModeId.endless,
    name: 'ENDLESS',
  );

  static const List<GameMode> all = [
    endlessMode,
    GameMode(
      id: GameModeId.timeAttack,
      name: 'TIME ATTACK',
      endless: false,
      timeLimit: 90,
    ),
    GameMode(
      id: GameModeId.coinRush,
      name: 'COIN RUSH',
      coinValueScale: 2.0,
      spawnIntervalScale: 1.1,
    ),
    GameMode(id: GameModeId.bossRun, name: 'BOSS RUN'),
    GameMode(
      id: GameModeId.hardcore,
      name: 'HARDCORE',
      spawnIntervalScale: 0.85,
      powersEnabled: true,
    ),
  ];
}
