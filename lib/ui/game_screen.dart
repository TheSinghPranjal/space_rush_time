import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../game/core/space_game.dart';
import '../game/core/game_snapshot.dart';
import '../config/game_config.dart';
import 'pause_overlay.dart';
import 'game_over_screen.dart';
import 'hud_overlay.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  late SpaceGame game;
  GameSnapshot? _lastSnapshot;
  bool _showGameOver = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    game = SpaceGame();
    game.onGameOver = () {
      _deferSetState(() => _showGameOver = true);
    };
    game.onGameOverWithSnapshot = (snapshot) {
      _lastSnapshot = snapshot;
    };
    game.onScoreChanged = () {
      _deferSetState(() {});
    };
    // Start the game after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        game.startGame();
        setState(() {});
      }
    });
  }

  /// Safely schedule a setState that runs after the current build phase.
  void _deferSetState(VoidCallback fn) {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(fn);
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
        if (game.isPlaying) {
          game.pauseGame();
          _deferSetState(() {});
        }
        break;
      case AppLifecycleState.resumed:
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GameConfig.colorBgDeep,
      body: Stack(
        children: [
          // Flame game view with gesture handling
          GameWidget<SpaceGame>(
            game: game,
          ),

          // Gesture detector overlay for controls
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTapDown: (details) {
                if (game.isPlaying) {
                  game.handleTouch(
                    details.localPosition.dx,
                    details.localPosition.dy,
                  );
                }
              },
              onPanUpdate: (details) {
                if (game.isPlaying) {
                  game.handleTouch(
                    details.localPosition.dx,
                    details.localPosition.dy,
                  );
                }
              },
              onPanEnd: (details) {
                game.handleTouchEnd();
              },
            ),
          ),

          // HUD
          if (game.isPlaying || game.isPaused)
            HudOverlay(
              game: game,
              onPause: () {
                game.pauseGame();
                _deferSetState(() {});
              },
            ),

          // Pause overlay
          if (game.isPaused)
            PauseOverlay(
              onResume: () {
                game.resumeGame();
                _deferSetState(() {
                  _showGameOver = false;
                });
              },
              onRestart: () {
                game.restartGame();
                _deferSetState(() {
                  _showGameOver = false;
                  _lastSnapshot = null;
                });
              },
              onHome: () {
                Navigator.of(context).pop();
              },
            ),

          // Game over overlay
          if (_showGameOver && game.isGameOver && _lastSnapshot != null)
            GameOverScreen(
              snapshot: _lastSnapshot!,
              onRestart: () {
                game.restartGame();
                _deferSetState(() {
                  _showGameOver = false;
                  _lastSnapshot = null;
                });
              },
              onHome: () {
                Navigator.of(context).pop();
              },
            ),
        ],
      ),
    );
  }
}
