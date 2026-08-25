import 'dart:ui';

class FloatingText {
  String text;
  double x;
  double y;
  Color color;
  double life;
  double maxLife;
  double vy;
  double scale;

  FloatingText({
    required this.text,
    required this.x,
    required this.y,
    required this.color,
    this.life = 0.7,
    this.vy = -40,
    this.scale = 1,
  }) : maxLife = life;

  bool get active => life > 0;

  void update(double dt) {
    life -= dt;
    y += vy * dt;
    scale = 1.0 + (1 - life / maxLife) * 0.25;
  }
}
