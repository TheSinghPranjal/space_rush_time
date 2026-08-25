import 'package:flutter/material.dart';

/// Central game configuration - all tunable values live here.
/// No magic numbers scattered through gameplay code.
class GameConfig {
  GameConfig._();

  // ── Viewport ──
  static const double designWidth = 400.0;
  static const double designHeight = 890.0;
  static const double aspectRatio = 9.0 / 20.0;

  // ── Ship ──
  static const double shipWidth = 40.0;
  static const double shipHeight = 48.0;
  static const double shipYRatio = 0.72;
  static const double shipSmoothing = 12.0;
  static const double shipEdgeBuffer = 20.0;
  static const double shipHitboxShrink = 6.0;
  static const double shipTiltAngle = 0.15;
  static const double shipTiltSmoothing = 8.0;
  static const double shipIdleBobAmplitude = 2.0;
  static const double shipIdleBobFrequency = 1.5;
  static const double shipHighSpeedFlameScale = 1.3;

  // ── Speed ──
  static const double baseSpeed = 250.0;
  static const double speedIncreasePercent = 0.10;
  static const double speedIncreaseInterval = 60.0;
  static const double speedTransitionDuration = 1.5;
  static const double maxSpeedMultiplier = 5.0;
  static const double slowTimeMultiplier = 0.5;
  static const double empMultiplier = 0.0;
  static const double phaseDashSpeedBonus = 1.3;

  // ── Scoring ──
  static const int survivalScorePerSecond = 1;
  static const int coinScore = 1;
  static const int doubleScoreMultiplier = 2;
  static const int coinMultiplierValue = 3;

  // ── Coins ──
  static const double coinRadius = 8.0;
  static const double coinSpawnChance = 0.7;
  static const int maxCoinsPerWave = 8;
  static const double coinMagnetRadius = 180.0;
  static const double coinMagnetSpeed = 400.0;
  static const double coinTurboCollectRadius = 120.0;
  static const double coinBobFrequency = 2.0;

  // ── Obstacles ──
  static const double obstacleMinGap = 60.0;
  static const double obstacleMaxGap = 140.0;
  static const double obstacleSpawnIntervalBase = 1.8;
  static const double obstacleSpawnIntervalMin = 0.7;
  static const double safetyMargin = 10.0;
  static const int maxDestructibleHealth = 3;
  static const double segmentSize = 30.0;
  static const double laserWidth = 4.0;
  static const double rotatingBarLength = 100.0;
  static const double pistonStroke = 50.0;
  static const double pistonCycleTime = 1.5;
  static const double asteroidMinSize = 10.0;
  static const double asteroidMaxSize = 25.0;
  static const double mineRadius = 12.0;
  static const double electricFieldWidth = 60.0;
  static const double zigzagSpacing = 80.0;
  static const double narrowWindowMinGap = 50.0;

  // ── Difficulty Phases ──
  static const double phase1End = 20.0;
  static const double phase2End = 60.0;
  static const double phase3End = 120.0;
  static const double phase4End = 240.0;

  // ── Power-ups ──
  static const double powerUpRadius = 16.0;
  static const double powerUpBobAmplitude = 4.0;
  static const double powerUpBobFrequency = 2.0;
  static const double powerUpSpawnChance = 0.08;
  static const double powerUpDuration = 6.0;
  static const double empDuration = 3.0;
  static const double phaseDashDuration = 2.5;
  static const double powerUpWarningTime = 2.0;
  static const double powerUpAnimationDuration = 0.3;
  static const double powerUpSpawnAnimationDuration = 0.25;

  // ── Rarity Weights ──
  static const Map<String, double> rarityWeights = {
    'common': 50.0,
    'uncommon': 30.0,
    'rare': 15.0,
    'very_rare': 5.0,
  };

  // ── Gun / Bullets ──
  static const double bulletSpeed = 600.0;
  static const double bulletWidth = 4.0;
  static const double bulletHeight = 12.0;
  static const double gunFireInterval = 0.3;
  static const int maxBullets = 20;

  // ── Particles ──
  static const int maxParticles = 150;
  static const double particleLifetime = 0.8;

  // ── Pause / Lifecycle ──
  static const double pauseSlowdownDuration = 0.2;
  static const double countdownInterval = 1.0;
  static const double gameOverSlowdownDuration = 0.4;
  static const double restartTransitionDuration = 0.5;

  // ── Near Miss ──
  static const double nearMissThreshold = 15.0;
  static const double nearMissDisplayDuration = 0.5;

  // ── Visual ──
  static const double parallaxLayer1Speed = 0.1;
  static const double parallaxLayer2Speed = 0.25;
  static const double parallaxLayer3Speed = 0.5;
  static const double hudTopPadding = 60.0;

  // ── Colors (semantic palette) ──
  static const Color colorMagnet = Color(0xFF00E5FF);
  static const Color colorGun = Color(0xFFFF6D00);
  static const Color colorInvisibility = Color(0xFF00E676);
  static const Color colorSlowTime = Color(0xFF7C4DFF);
  static const Color colorShield = Color(0xFF00BFA5);
  static const Color colorDoubleScore = Color(0xFFFFD600);
  static const Color colorCoinMultiplier = Color(0xFFFFAB00);
  static const Color colorEmp = Color(0xFFD500F9);
  static const Color colorPhaseDash = Color(0xFFB3E5FC);
  static const Color colorTurboCollect = Color(0xFFFF6E40);

  static const Color colorCoin = Color(0xFFFFD740);
  static const Color colorCoinGlow = Color(0x80FFD740);
  static const Color colorShip = Color(0xFFE0E0E0);
  static const Color colorShipEngine = Color(0xFFFF6D00);
  static const Color colorShipEngineInner = Color(0xFFFFAB00);
  static const Color colorBgDeep = Color(0xFF0A0E21);
  static const Color colorBgMid = Color(0xFF1A1E3A);
  static const Color colorHudText = Color(0xFFFFFFFF);
  static const Color colorHudDim = Color(0x99FFFFFF);

  // ── Obstacle Material Colors ──
  static const Color colorMetal = Color(0xFF90A4AE);
  static const Color colorEnergy = Color(0xFF448AFF);
  static const Color colorCrystal = Color(0xFF80DEEA);
  static const Color colorAsteroid = Color(0xFF6D4C41);
  static const Color colorLaser = Color(0xFFFF1744);
  static const Color colorElectric = Color(0xFF76FF03);
  static const Color colorBreakable = Color(0xFFBDBDBD);

  // ── Object Pool Sizes ──
  static const int poolBullets = 30;
  static const int poolObstacleSegments = 80;
  static const int poolCoins = 40;
  static const int poolPowerUps = 10;
  static const int poolParticles = 200;
  static const int poolVisualEffects = 30;
}
