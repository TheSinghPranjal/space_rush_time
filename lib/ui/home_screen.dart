import 'dart:math';
import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../config/game_config.dart';
import '../../game/managers/storage_manager.dart';
import 'widgets/game_button.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onPlay;
  final VoidCallback onSettings;
  final VoidCallback onHelp;
  final VoidCallback onRecords;

  const HomeScreen({
    super.key,
    required this.onPlay,
    required this.onSettings,
    required this.onHelp,
    required this.onRecords,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bg = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 22),
  )..repeat();
  bool _busy = false;

  @override
  void dispose() {
    _bg.dispose();
    super.dispose();
  }

  void _play() {
    if (_busy) return;
    setState(() => _busy = true);
    Future.delayed(const Duration(milliseconds: 140), () {
      if (!mounted) return;
      widget.onPlay();
    });
  }

  @override
  Widget build(BuildContext context) {
    final best = StorageManager.instance.bestScore;
    return Scaffold(
      backgroundColor: GameConfig.colorBgDeep,
      body: AnimatedBuilder(
        animation: _bg,
        builder: (context, _) {
          return CustomPaint(
            painter: _HomeBackgroundPainter(_bg.value),
            child: SafeArea(
              child: Center(
                child: Column(
                  children: [
                    const Spacer(flex: 3),
                    Text('SPACE', style: AppTheme.display.copyWith(
                      shadows: [
                        Shadow(
                          blurRadius: 28,
                          color: GameConfig.colorShipEngine.withValues(alpha: 0.55),
                        ),
                      ],
                    )),
                    Text(
                      'SURVIVAL',
                      style: AppTheme.heading.copyWith(
                        color: GameConfig.colorShipEngine,
                        letterSpacing: 8,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text('BEST  $best', style: AppTheme.caption),
                    const Spacer(flex: 3),
                    GameButton(
                      label: 'PLAY',
                      primary: true,
                      width: 220,
                      onTap: _busy ? null : _play,
                    ),
                    const SizedBox(height: 28),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _icon(Icons.settings, widget.onSettings),
                        const SizedBox(width: 16),
                        _icon(Icons.help_outline, widget.onHelp),
                        const SizedBox(width: 16),
                        _icon(Icons.emoji_events_outlined, widget.onRecords),
                        const SizedBox(width: 16),
                        _icon(
                          StorageManager.instance.sfx ? Icons.volume_up : Icons.volume_off,
                          () async {
                            StorageManager.instance.sfx = !StorageManager.instance.sfx;
                            await StorageManager.instance.saveSettings();
                            setState(() {});
                          },
                        ),
                      ],
                    ),
                    const Spacer(flex: 2),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 36),
                      child: Transform.translate(
                        offset: Offset(0, sin(_bg.value * 2 * pi * 1.4) * 4),
                        child: Container(
                          width: 48,
                          height: 58,
                          decoration: BoxDecoration(
                            color: GameConfig.colorShip,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: GameConfig.colorShipEngine.withValues(alpha: 0.55),
                                blurRadius: 16,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                        ),
                      ),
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

  Widget _icon(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: AppTheme.panelDecoration(),
        child: Icon(icon, color: Colors.white70, size: 22),
      ),
    );
  }
}

class _HomeBackgroundPainter extends CustomPainter {
  final double t;
  _HomeBackgroundPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = GameConfig.colorBgDeep);
    final rng = Random(42);
    for (int i = 0; i < 90; i++) {
      final x = rng.nextDouble() * size.width;
      final y = (rng.nextDouble() * size.height + t * size.height * 0.28) % size.height;
      final b = 0.18 + rng.nextDouble() * 0.55;
      final tw = 0.5 + sin(t * 2 * pi * (1 + rng.nextDouble()) + i) * 0.5;
      canvas.drawCircle(
        Offset(x, y),
        0.5 + rng.nextDouble(),
        Paint()..color = Colors.white.withValues(alpha: b * tw),
      );
    }
    // drifting asteroid
    final ax = size.width * 0.82;
    final ay = (t * size.height * 0.35) % (size.height + 40) - 20;
    canvas.drawCircle(
      Offset(ax, ay),
      7,
      Paint()..color = GameConfig.colorAsteroid.withValues(alpha: 0.7),
    );
  }

  @override
  bool shouldRepaint(covariant _HomeBackgroundPainter old) => true;
}
