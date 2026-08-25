import 'dart:math';
import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../config/game_config.dart';
import 'widgets/game_button.dart';

class TutorialScreen extends StatefulWidget {
  final VoidCallback onDone;
  final VoidCallback? onSkip;
  const TutorialScreen({super.key, required this.onDone, this.onSkip});

  @override
  State<TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialScreenState extends State<TutorialScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  )..repeat();
  int _page = 0;

  static const _pages = [
    ('MOVE', 'Drag left and right. The ship never moves up or down.'),
    ('DODGE', 'Fly through gaps. There is always a safe route.'),
    ('COLLECT', 'Pick up coins for score. Trails often mark the opening.'),
    ('POWER UP', 'Magnet, Gun, Shield, Slow Time and rare powers last a few seconds.'),
  ];

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final page = _pages[_page];
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(GameConfig.space24),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: widget.onSkip ?? widget.onDone,
                  child: const Text('SKIP', style: AppTheme.caption),
                ),
              ),
              const Spacer(),
              Text(page.$1, style: AppTheme.display.copyWith(fontSize: 40)),
              const SizedBox(height: 12),
              Text(page.$2, style: AppTheme.body, textAlign: TextAlign.center),
              const SizedBox(height: 40),
              AnimatedBuilder(
                animation: _c,
                builder: (context, _) {
                  final t = sin(_c.value * 2 * pi);
                  return Transform.translate(
                    offset: Offset(t * 70, 0),
                    child: Transform.rotate(
                      angle: t * 0.12,
                      child: Container(
                        width: 44,
                        height: 54,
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
                  );
                },
              ),
              const SizedBox(height: 16),
              const Text('←  MOVE  →', style: AppTheme.caption),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (int i = 0; i < _pages.length; i++)
                    Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i == _page ? GameConfig.colorShipEngine : Colors.white24,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              GameButton(
                label: _page == _pages.length - 1 ? 'PLAY' : 'NEXT',
                primary: true,
                onTap: () {
                  if (_page < _pages.length - 1) {
                    setState(() => _page++);
                  } else {
                    widget.onDone();
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
