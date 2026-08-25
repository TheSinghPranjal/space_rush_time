import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../game/core/space_game.dart';
import '../game/core/game_snapshot.dart';
import '../game/core/game_state.dart';
import '../game/managers/storage_manager.dart';
import '../config/game_config.dart';
import 'pause_overlay.dart';
import 'game_over_screen.dart';
import 'hud_overlay.dart';
import 'settings_screen.dart';
import 'widgets/game_button.dart';

class GameScreen extends StatefulWidget {
  final VoidCallback onHome;
  const GameScreen({super.key, required this.onHome});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  late SpaceGame game;
  GameSnapshot? _lastSnapshot;
  bool _showGameOver = false;
  bool _showPause = false;
  bool _showSettings = false;
  bool _rebuildScheduled = false;

  /// Flame's GameWidget builds through a LayoutBuilder. Game-loop callbacks
  /// must not call setState while that build is in progress.
  void _deferRebuild([VoidCallback? apply]) {
    apply?.call();
    if (!mounted || _rebuildScheduled) return;
    _rebuildScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _rebuildScheduled = false;
      if (mounted) setState(() {});
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    game = SpaceGame();
    game.onHudChanged = () => _deferRebuild();
    game.onStateChanged = () {
      _deferRebuild(() {
        _showPause = game.isPaused;
        if (game.gameState == GameState.countdown) {
          _showGameOver = false;
          _lastSnapshot = null;
        }
      });
    };
    game.onPaused = () => _deferRebuild(() => _showPause = true);
    game.onGameOverReady = () {
      _deferRebuild(() {
        _lastSnapshot = game.lastSnapshot;
        _showGameOver = true;
      });
    };
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) game.startGame();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
        if (game.isPlaying) game.pauseGame(immediate: true);
        break;
      default:
        break;
    }
  }

  Future<void> _home() async {
    if (StorageManager.instance.confirmQuit &&
        (game.isPlaying || game.isPaused)) {
      final ok = await confirmQuitRun(context);
      if (!ok) return;
    }
    game.goHome();
    widget.onHome();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GameConfig.colorBgDeep,
      body: Stack(
        children: [
          GameWidget<SpaceGame>(game: game),
          Positioned.fill(
            child: Listener(
              behavior: HitTestBehavior.translucent,
              onPointerDown: (e) {
                if (!game.acceptsMove) return;
                game.handlePointerDown(e.pointer, e.localPosition.dx, e.localPosition.dy);
              },
              onPointerMove: (e) {
                if (!game.acceptsMove) return;
                game.handlePointerMove(e.pointer, e.localPosition.dx, e.localPosition.dy);
              },
              onPointerUp: (e) => game.handlePointerUp(e.pointer),
              onPointerCancel: (e) => game.handlePointerUp(e.pointer),
            ),
          ),
          if (game.isPlaying || game.isPaused || game.isCountdown)
            HudOverlay(
              game: game,
              onPause: () {
                if (game.isPlaying) game.pauseGame();
              },
            ),
          if (_showPause && game.isPaused && !_showSettings)
            PauseOverlay(
              game: game,
              onResume: () {
                game.resumeGame();
                setState(() => _showPause = false);
              },
              onRestart: () {
                game.restartGame();
                setState(() {
                  _showPause = false;
                  _showGameOver = false;
                });
              },
              onHome: _home,
              onSettings: () => setState(() => _showSettings = true),
            ),
          if (_showSettings)
            SettingsScreen(
              onBack: () {
                game.audio.applySettings(
                  sfx: StorageManager.instance.sfx,
                  music: StorageManager.instance.music,
                  volume: StorageManager.instance.masterVolume,
                );
                game.haptics.enabled = StorageManager.instance.haptics;
                game.vfx.reducedMotion = StorageManager.instance.reducedMotion;
                setState(() => _showSettings = false);
              },
            ),
          if (_showGameOver && game.isGameOver && _lastSnapshot != null)
            GameOverScreen(
              snapshot: _lastSnapshot!,
              onRestart: () {
                game.restartGame();
                setState(() {
                  _showGameOver = false;
                  _lastSnapshot = null;
                });
              },
              onHome: _home,
            ),
        ],
      ),
    );
  }
}
