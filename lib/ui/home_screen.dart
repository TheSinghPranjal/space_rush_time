import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/game_config.dart';
import 'game_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late AnimationController _bgController;
  double _playScale = 1.0;
  int _bestScore = 0;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
    _loadBest();
  }

  Future<void> _loadBest() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() => _bestScore = prefs.getInt('best_score') ?? 0);
    } catch (_) {}
  }

  @override
  void dispose() {
    _bgController.dispose();
    super.dispose();
  }

  void _startGame() {
    setState(() => _playScale = 0.92);
    Future.delayed(const Duration(milliseconds: 100), () {
      setState(() => _playScale = 1.0);
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 400),
          pageBuilder: (context, animation, secondaryAnimation) => const GameScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
              child: ScaleTransition(
                scale: Tween<double>(begin: 1.1, end: 1.0).animate(
                  CurvedAnimation(parent: animation, curve: Curves.easeOut),
                ),
                child: child,
              ),
            );
          },
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GameConfig.colorBgDeep,
      body: AnimatedBuilder(
        animation: _bgController,
        builder: (context, _) {
          return CustomPaint(
            painter: _HomeBackgroundPainter(_bgController.value),
            child: SafeArea(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(flex: 3),
                    // Title
                    Text(
                      'SPACE',
                      style: TextStyle(
                        fontSize: 64,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 12,
                        shadows: [
                          Shadow(
                            blurRadius: 30,
                            color: GameConfig.colorShipEngine.withValues(alpha: 0.6),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'SURVIVAL',
                      style: TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.w700,
                        color: GameConfig.colorShipEngine,
                        letterSpacing: 8,
                        shadows: [
                          Shadow(
                            blurRadius: 20,
                            color: GameConfig.colorShipEngine.withValues(alpha: 0.4),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'BEST: $_bestScore',
                      style: TextStyle(
                        fontSize: 16,
                        color: GameConfig.colorHudDim,
                        letterSpacing: 2,
                      ),
                    ),
                    const Spacer(flex: 3),
                    // Play button
                    GestureDetector(
                      onTap: _startGame,
                      child: AnimatedScale(
                        scale: _playScale,
                        duration: const Duration(milliseconds: 100),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 18),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [GameConfig.colorShipEngine, GameConfig.colorShipEngineInner],
                            ),
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [
                              BoxShadow(
                                color: GameConfig.colorShipEngine.withValues(alpha: 0.5),
                                blurRadius: 20,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: const Text(
                            'PLAY',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 4,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _iconButton(Icons.settings, () {}),
                        const SizedBox(width: 20),
                        _iconButton(Icons.help_outline, () {}),
                        const SizedBox(width: 20),
                        _iconButton(Icons.volume_up, () {}),
                      ],
                    ),
                    const Spacer(flex: 2),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 40),
                      child: _buildShipPreview(),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _iconButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
        ),
        child: Icon(icon, color: Colors.white.withValues(alpha: 0.6), size: 22),
      ),
    );
  }

  Widget _buildShipPreview() {
    return AnimatedBuilder(
      animation: _bgController,
      builder: (context, _) {
        final bob = sin(_bgController.value * 2 * pi * 1.5) * 3;
        return Transform.translate(
          offset: Offset(0, bob),
          child: Container(
            width: 50,
            height: 60,
            decoration: BoxDecoration(
              color: GameConfig.colorShip,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: GameConfig.colorShipEngine.withValues(alpha: 0.6),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  top: 10,
                  child: Container(
                    width: 16,
                    height: 12,
                    decoration: BoxDecoration(
                      color: const Color(0xFF29B6F6),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -8,
                  child: Container(
                    width: 12,
                    height: 16 + sin(_bgController.value * 12) * 4,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [GameConfig.colorShipEngineInner, GameConfig.colorShipEngine, Colors.transparent],
                      ),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _HomeBackgroundPainter extends CustomPainter {
  final double animationValue;
  _HomeBackgroundPainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = GameConfig.colorBgDeep;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    final rng = Random(42);
    final starPaint = Paint();
    for (int i = 0; i < 80; i++) {
      final x = rng.nextDouble() * size.width;
      final y = (rng.nextDouble() * size.height + animationValue * size.height * 0.3) % size.height;
      final brightness = 0.2 + rng.nextDouble() * 0.5;
      final twinkle = 0.5 + sin(animationValue * 2 * pi * (1 + rng.nextDouble()) + i) * 0.5;
      starPaint.color = Colors.white.withValues(alpha: brightness * twinkle);
      canvas.drawCircle(Offset(x, y), 0.5 + rng.nextDouble(), starPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _HomeBackgroundPainter oldDelegate) => true;
}
