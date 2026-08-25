import 'dart:math';
import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../config/game_config.dart';
import '../../game/core/game_snapshot.dart';
import 'widgets/game_button.dart';

class GameOverScreen extends StatefulWidget {
  final GameSnapshot snapshot;
  final VoidCallback onRestart;
  final VoidCallback onHome;

  const GameOverScreen({
    super.key,
    required this.snapshot,
    required this.onRestart,
    required this.onHome,
  });

  @override
  State<GameOverScreen> createState() => _GameOverScreenState();
}

class _GameOverScreenState extends State<GameOverScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 620),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.snapshot;
    final mins = (s.survivalTime / 60).floor();
    final secs = (s.survivalTime % 60).floor();
    final time =
        '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';

    return FadeTransition(
      opacity: CurvedAnimation(parent: _c, curve: Curves.easeOut),
      child: Container(
        color: Colors.black.withValues(alpha: 0.72),
        child: Center(
          child: ScaleTransition(
            scale: Tween(begin: 0.86, end: 1.0).animate(
              CurvedAnimation(parent: _c, curve: Curves.easeOutBack),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('GAME OVER', style: AppTheme.heading),
                const SizedBox(height: 20),
                if (s.wasNewBest) _NewBest(controller: _c),
                if (s.wasNewBest) const SizedBox(height: 16),
                const Text('SCORE', style: AppTheme.caption),
                Text(
                  '${s.score}',
                  style: const TextStyle(
                    fontSize: 52,
                    fontWeight: FontWeight.w900,
                    color: GameConfig.colorShipEngine,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _stat('TIME', time),
                    const SizedBox(width: 28),
                    _stat('COINS', '${s.coinCount}'),
                    const SizedBox(width: 28),
                    _stat('BEST', '${s.bestScore}'),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _stat('MAX SPEED', s.maxSpeedReached.toStringAsFixed(0)),
                    const SizedBox(width: 24),
                    _stat('POWERS', '${s.powersUsed}'),
                    const SizedBox(width: 24),
                    _stat('DESTROYED', '${s.obstaclesDestroyed}'),
                  ],
                ),
                const SizedBox(height: 32),
                GameButton(label: 'PLAY AGAIN', primary: true, onTap: widget.onRestart),
                const SizedBox(height: 14),
                GameButton(label: 'HOME', color: AppTheme.dim, onTap: widget.onHome),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _stat(String k, String v) {
    return Column(
      children: [
        Text(k, style: AppTheme.caption),
        const SizedBox(height: 4),
        Text(v, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
      ],
    );
  }
}

class _NewBest extends StatelessWidget {
  final AnimationController controller;
  const _NewBest({required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final bounce = sin(controller.value * 3 * pi) * 4 * (1 - controller.value);
        return Transform.translate(
          offset: Offset(0, bounce),
          child: Transform.scale(
            scale: 0.9 + controller.value * 0.1,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [
                  GameConfig.colorDoubleScore,
                  GameConfig.colorCoinMultiplier,
                ]),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: GameConfig.colorDoubleScore.withValues(alpha: 0.5),
                    blurRadius: 16,
                  ),
                ],
              ),
              child: const Text(
                'NEW BEST!',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 3,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
