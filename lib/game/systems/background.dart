import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../config/game_config.dart';
import '../managers/storage_manager.dart';

class Star {
  double x;
  double y;
  double size;
  double brightness;
  double speed;
  double twinklePhase;

  Star({
    required this.x,
    required this.y,
    required this.size,
    required this.brightness,
    required this.speed,
    required this.twinklePhase,
  });
}

class Background {
  final List<List<Star>> layers = [[], [], []];
  double _width = GameConfig.designWidth;
  double _height = GameConfig.designHeight;
  double nebulaPhase = 0;
  bool ready = false;

  void ensureSize(double width, double height) {
    if ((width - _width).abs() < 1 && (height - _height).abs() < 1 && ready) {
      return;
    }
    _width = width;
    _height = height;
    _initStars();
    ready = true;
  }

  void _initStars() {
    final rng = Random(42);
    final speeds = [
      GameConfig.parallaxLayer1Speed,
      GameConfig.parallaxLayer2Speed,
      GameConfig.parallaxLayer3Speed,
    ];
    final quality = StorageManager.instance.effectQuality;
    final counts = switch (quality) {
      EffectQuality.low => [30, 18, 8],
      EffectQuality.medium => [48, 28, 14],
      EffectQuality.high => [64, 40, 22],
    };
    final sizes = [0.8, 1.2, 1.9];
    for (int layer = 0; layer < 3; layer++) {
      layers[layer]
        ..clear()
        ..addAll([
          for (int i = 0; i < counts[layer]; i++)
            Star(
              x: rng.nextDouble() * _width,
              y: rng.nextDouble() * _height * 1.5,
              size: sizes[layer] * (0.5 + rng.nextDouble()),
              brightness: 0.3 + rng.nextDouble() * 0.7,
              speed: speeds[layer],
              twinklePhase: rng.nextDouble() * 2 * pi,
            ),
        ]);
    }
  }

  void update(double dt, double worldSpeed) {
    nebulaPhase += dt * 0.1;
    for (int layer = 0; layer < layers.length; layer++) {
      for (final star in layers[layer]) {
        star.y += worldSpeed * star.speed * dt;
        star.twinklePhase += dt * (1 + layer * 0.5);
        if (star.y > _height + 20) {
          star.y = -10;
          star.x = Random().nextDouble() * _width;
        }
      }
    }
  }

  void render(Canvas canvas, double width, double height) {
    ensureSize(width, height);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, width, height),
      Paint()..color = GameConfig.colorBgDeep,
    );

    final nebulaPaint = Paint()
      ..shader = RadialGradient(
        center: Alignment(
          sin(nebulaPhase) * 0.3,
          cos(nebulaPhase * 0.7) * 0.2 - 0.3,
        ),
        radius: 0.62,
        colors: const [Color(0x181A237E), Color(0x05070B18)],
      ).createShader(Rect.fromLTWH(0, 0, width, height));
    canvas.drawRect(Rect.fromLTWH(0, 0, width, height), nebulaPaint);

    final layerColors = [
      Colors.white.withValues(alpha: 0.35),
      Colors.white.withValues(alpha: 0.55),
      Colors.white.withValues(alpha: 0.85),
    ];
    for (int layer = 0; layer < layers.length; layer++) {
      final paint = Paint();
      for (final star in layers[layer]) {
        final twinkle = 0.5 + sin(star.twinklePhase) * 0.5;
        paint.color = layerColors[layer].withValues(alpha: star.brightness * twinkle);
        canvas.drawCircle(Offset(star.x, star.y), star.size, paint);
      }
    }
  }
}
