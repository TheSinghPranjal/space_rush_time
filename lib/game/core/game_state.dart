/// All possible states the game can be in.
/// Single source of truth — do not track overlapping booleans.
enum GameState {
  menu,
  countdown,
  playing,
  paused,
  resuming,
  gameOver,
  restarting,
  transitioning,
}

/// Legal state-machine transitions (spec 352–353).
class GameStateMachine {
  GameState current;

  GameStateMachine([this.current = GameState.menu]);

  static const Map<GameState, Set<GameState>> legal = {
    GameState.menu: {GameState.countdown, GameState.transitioning},
    GameState.countdown: {GameState.playing, GameState.paused, GameState.menu},
    GameState.playing: {
      GameState.paused,
      GameState.gameOver,
      GameState.transitioning,
    },
    GameState.paused: {
      GameState.resuming,
      GameState.restarting,
      GameState.menu,
      GameState.transitioning,
    },
    GameState.resuming: {GameState.playing, GameState.paused, GameState.menu},
    GameState.gameOver: {
      GameState.countdown,
      GameState.menu,
      GameState.restarting,
      GameState.transitioning,
    },
    GameState.restarting: {GameState.countdown, GameState.menu},
    GameState.transitioning: {
      GameState.menu,
      GameState.countdown,
      GameState.paused,
    },
  };

  bool canGo(GameState next) => legal[current]?.contains(next) == true;

  bool trySet(GameState next) {
    if (next == current) return true;
    if (!canGo(next)) return false;
    current = next;
    return true;
  }

  void force(GameState next) {
    current = next;
  }
}
