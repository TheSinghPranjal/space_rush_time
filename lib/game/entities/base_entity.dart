import 'dart:ui';

/// Abstract base for all game-world entities.
abstract class BaseEntity {
  double x;
  double y;
  double width;
  double height;
  bool active = true;

  BaseEntity({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });

  Rect get hitbox => Rect.fromLTWH(x - width / 2, y - height / 2, width, height);

  void update(double dt);

  void render(Canvas canvas);

  void activate(double x, double y) {
    this.x = x;
    this.y = y;
    active = true;
  }

  void deactivate() {
    active = false;
  }
}

/// Mixin for entities that can move with world speed.
mixin WorldMover on BaseEntity {
  double worldSpeed = 0;

  void moveDown(double dt) {
    y += worldSpeed * dt;
  }

  bool get isOffScreen => y > 1200;
}

/// Mixin for poolable entities.
mixin Poolable on BaseEntity {
  int poolIndex = -1;
}
