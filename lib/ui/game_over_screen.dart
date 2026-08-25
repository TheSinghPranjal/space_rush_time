import 'dart:math';
import 'package:flutter/material.dart';
import '../config/game_config.dart';
import '../game/core/game_snapshot.dart';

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
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  late Animation<double> _scaleAnim;
  bool _isNewBest = false;

  @override
  void initState() {
    super.initState();
    _isNewBest = widget.snapshot.score > widget.snapshot.bestScore &&
        widget.snapshot.score > 0;

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _scaleAnim = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.snapshot;
    final survivalMins = (s.survivalTime / 60).floor();
    final survivalSecs = (s.survivalTime % 60).floor();
    final survivalStr =
        '${survivalMins.toString().padLeft(2, '0')}:${survivalSecs.toString().padLeft(2, '0')}';

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _fadeAnim.value,
          child: Container(
            color: Colors.black.withValues(alpha: 0.7),
            child: Center(
              child: Transform.scale(
                scale: _scaleAnim.value,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'GAME OVER',
                      style: TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 6,
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (_isNewBest) _buildNewBestBadge(),
                    if (_isNewBest) const SizedBox(height: 16),
                    _buildStat('SCORE', '${s.score}', GameConfig.colorShipEngine, large: true),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildCompactStat('TIME', survivalStr),
                        const SizedBox(width: 30),
                        _buildCompactStat('COINS', '${s.coinCount}'),
                        const SizedBox(width: 30),
                        _buildCompactStat('BEST', '${s.bestScore}'),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildCompactStat('MAX SPEED', s.currentSpeed.toStringAsFixed(0)),
                        const SizedBox(width: 30),
                        _buildCompactStat('POWERS', '${s.powersUsed}'),
                      ],
                    ),
                    const SizedBox(height: 30),
                    GestureDetector(
                      onTap: widget.onRestart,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [GameConfig.colorShipEngine, GameConfig.colorShipEngineInner],
                          ),
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: GameConfig.colorShipEngine.withValues(alpha: 0.5),
                              blurRadius: 15,
                            ),
                          ],
                        ),
                        child: const Text(
                          'PLAY AGAIN',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 3,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: widget.onHome,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                        ),
                        child: const Text(
                          'HOME',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: GameConfig.colorHudDim,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildNewBestBadge() {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final bounce = sin(_controller.value * 4 * pi) * 3;
        return Transform.translate(
          offset: Offset(0, bounce),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [GameConfig.colorDoubleScore, GameConfig.colorCoinMultiplier],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: GameConfig.colorDoubleScore.withValues(alpha: 0.5),
                  blurRadius: 15,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const Text(
              'NEW BEST!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 4,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStat(String label, String value, Color color, {bool large = false}) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12, color: GameConfig.colorHudDim, letterSpacing: 2),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: large ? 48 : 22,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildCompactStat(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 10, color: GameConfig.colorHudDim, letterSpacing: 1),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}
