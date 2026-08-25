import 'dart:math';

import '../../config/game_config.dart';

class VisualEffects {
  double screenShakeX = 0;
  double screenShakeY = 0;
  double screenShakeIntensity = 0;
  double _screenShakeTimer = 0;

  double slowMotionScale = 1.0;
  double _slowMotionTarget = 1.0;

  double nearMissTimer = 0;
  String nearMissText = '';

  double empOverlayAlpha = 0;
  double slowTimeOverlayAlpha = 0;

  int countdownValue = 0;
  double countdownTimer = 0;
  bool showCountdown = false;

  bool gameOverAnimating = false;
  double gameOverTimer = 0;
  double gameOverSlowdown = 1.0;

  void shake(double intensity, {double duration = 0.2}) {
    screenShakeIntensity = intensity;
    _screenShakeTimer = duration;
  }

  void showNearMiss() {
    nearMissTimer = GameConfig.nearMissDisplayDuration;
    nearMissText = 'NEAR MISS';
  }

  void startCountdown(int value) {
    countdownValue = value;
    showCountdown = true;
    countdownTimer = 1.0;
  }

  void startGameOverAnimation() {
    gameOverAnimating = true;
    gameOverTimer = 0;
    gameOverSlowdown = 1.0;
    _slowMotionTarget = 0.1;
  }

  void update(double dt) {
    if (_screenShakeTimer > 0) {
      _screenShakeTimer -= dt;
      final rng = Random();
      screenShakeX = (rng.nextDouble() - 0.5) * screenShakeIntensity * 2;
      screenShakeY = (rng.nextDouble() - 0.5) * screenShakeIntensity * 2;
      screenShakeIntensity *= 0.9;
    } else {
      screenShakeX = 0;
      screenShakeY = 0;
    }

    slowMotionScale += (_slowMotionTarget - slowMotionScale) * dt * 8;

    if (nearMissTimer > 0) nearMissTimer -= dt;

    if (showCountdown) {
      countdownTimer -= dt;
      if (countdownTimer <= 0) {
        countdownValue--;
        if (countdownValue > 0) {
          countdownTimer = 1.0;
        } else {
          showCountdown = false;
        }
      }
    }

    if (gameOverAnimating) {
      gameOverTimer += dt;
      gameOverSlowdown = max(0.1, 1.0 - gameOverTimer / GameConfig.gameOverSlowdownDuration);
      _slowMotionTarget = gameOverSlowdown;
      if (gameOverTimer >= GameConfig.gameOverSlowdownDuration) {
        gameOverAnimating = false;
      }
    }

    empOverlayAlpha *= 0.95;
    slowTimeOverlayAlpha *= 0.98;
  }

  void resetSlowMotion() {
    _slowMotionTarget = 1.0;
    slowMotionScale = 1.0;
  }

  void reset() {
    screenShakeX = 0;
    screenShakeY = 0;
    screenShakeIntensity = 0;
    _screenShakeTimer = 0;
    slowMotionScale = 1.0;
    _slowMotionTarget = 1.0;
    nearMissTimer = 0;
    empOverlayAlpha = 0;
    slowTimeOverlayAlpha = 0;
    showCountdown = false;
    gameOverAnimating = false;
    gameOverTimer = 0;
    gameOverSlowdown = 1.0;
  }
}
