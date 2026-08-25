import 'dart:math';

import '../../config/game_config.dart';

class VisualEffects {
  double screenShakeX = 0;
  double screenShakeY = 0;
  double screenShakeIntensity = 0;
  double _screenShakeTimer = 0;
  bool reducedMotion = false;

  double slowMotionScale = 1.0;
  double _slowMotionTarget = 1.0;

  double nearMissTimer = 0;
  String nearMissText = '';

  double empOverlayAlpha = 0;
  double slowTimeOverlayAlpha = 0;
  double empShockwave = 0;
  double empShockwaveX = 0;
  double empShockwaveY = 0;

  int countdownValue = 0;
  double countdownTimer = 0;
  bool showCountdown = false;
  bool countdownFinished = false;
  bool showingGo = false;

  bool gameOverAnimating = false;
  double gameOverTimer = 0;
  bool gameOverReadyForOverlay = false;

  double pauseSlowdown = 1.0;
  bool pausing = false;
  double _pauseTimer = 0;

  String bannerText = '';
  double bannerTimer = 0;

  double restartFade = 0;
  bool restartingVisual = false;

  void shake(double intensity, {double duration = 0.2}) {
    if (reducedMotion) {
      screenShakeIntensity = intensity * 0.25;
      _screenShakeTimer = duration * 0.5;
      return;
    }
    screenShakeIntensity = intensity;
    _screenShakeTimer = duration;
  }

  void showNearMiss() {
    nearMissTimer = GameConfig.nearMissDisplayDuration;
    nearMissText = 'NEAR MISS';
  }

  void showBanner(String text, {double duration = 0.85}) {
    bannerText = text;
    bannerTimer = duration;
  }

  void startCountdown(int value, {double interval = 1.0}) {
    countdownValue = value;
    showCountdown = true;
    countdownFinished = false;
    showingGo = false;
    countdownTimer = interval;
  }

  void startEmpShockwave(double x, double y) {
    empShockwave = 0.01;
    empShockwaveX = x;
    empShockwaveY = y;
    empOverlayAlpha = 0.28;
  }

  void startGameOverAnimation() {
    gameOverAnimating = true;
    gameOverTimer = 0;
    gameOverReadyForOverlay = false;
    _slowMotionTarget = 0.12;
  }

  void startPauseSlowdown() {
    pausing = true;
    _pauseTimer = 0;
  }

  void startRestartFade() {
    restartingVisual = true;
    restartFade = 0;
  }

  void update(double dt) {
    if (_screenShakeTimer > 0) {
      _screenShakeTimer -= dt;
      final rng = Random();
      screenShakeX = (rng.nextDouble() - 0.5) * screenShakeIntensity * 2;
      screenShakeY = (rng.nextDouble() - 0.5) * screenShakeIntensity * 2;
      screenShakeIntensity *= 0.88;
    } else {
      screenShakeX = 0;
      screenShakeY = 0;
    }

    slowMotionScale += (_slowMotionTarget - slowMotionScale) * dt * 8;

    if (nearMissTimer > 0) nearMissTimer -= dt;
    if (bannerTimer > 0) bannerTimer -= dt;

    if (empShockwave > 0) {
      empShockwave += dt * 1.8;
      if (empShockwave > 1.2) empShockwave = 0;
    }

    if (pausing) {
      _pauseTimer += dt;
      pauseSlowdown = (1.0 - _pauseTimer / GameConfig.pauseSlowdownDuration).clamp(0.0, 1.0);
      if (_pauseTimer >= GameConfig.pauseSlowdownDuration) {
        pausing = false;
        pauseSlowdown = 0;
      }
    }

    if (restartingVisual) {
      restartFade += dt / GameConfig.restartTransitionDuration;
      if (restartFade >= 1) {
        restartingVisual = false;
        restartFade = 0;
      }
    }

    if (showCountdown) {
      countdownTimer -= dt;
      if (countdownTimer <= 0) {
        if (!showingGo && countdownValue > 1) {
          countdownValue--;
          countdownTimer = countdownValue == 1
              ? GameConfig.resumeCountdownInterval
              : GameConfig.countdownInterval;
        } else if (!showingGo && countdownValue <= 1) {
          showingGo = true;
          countdownValue = 0;
          countdownTimer = 0.55;
        } else {
          showCountdown = false;
          showingGo = false;
          countdownFinished = true;
        }
      }
    }

    if (gameOverAnimating) {
      gameOverTimer += dt;
      _slowMotionTarget = max(0.08, 1.0 - gameOverTimer / GameConfig.gameOverSlowdownDuration);
      if (gameOverTimer >= GameConfig.gameOverSlowdownDuration) {
        gameOverAnimating = false;
        gameOverReadyForOverlay = true;
        _slowMotionTarget = 1.0;
        slowMotionScale = 1.0;
      }
    }

    empOverlayAlpha *= 0.94;
    if (slowTimeOverlayAlpha > 0.01) {
      // hold while active; decay handled by game
    }
  }

  void setSlowTimeVisual(bool active) {
    slowTimeOverlayAlpha = active ? 0.14 : slowTimeOverlayAlpha * 0.9;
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
    empShockwave = 0;
    showCountdown = false;
    countdownFinished = false;
    showingGo = false;
    gameOverAnimating = false;
    gameOverTimer = 0;
    gameOverReadyForOverlay = false;
    pausing = false;
    pauseSlowdown = 1.0;
    bannerText = '';
    bannerTimer = 0;
    restartFade = 0;
    restartingVisual = false;
  }
}
