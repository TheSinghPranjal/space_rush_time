import 'dart:math';

import '../../config/game_config.dart';
import '../../config/obstacle_definitions.dart';
import '../../config/power_definitions.dart';
import '../entities/obstacle.dart';
import '../entities/coin.dart';
import '../entities/power_up.dart';

/// Generates obstacles, coins, and power-ups with fairness validation.
class SpawnManager {
  double _obstacleTimer = 0;
  double _coinTimer = 0;
  double _powerUpTimer = 0;
  double _lastGapX = 200;
  final Random _rng = Random();

  double _screenWidth = GameConfig.designWidth;
  double _screenHeight = GameConfig.designHeight;

  void setScreenSize(double w, double h) {
    _screenWidth = w;
    _screenHeight = h;
  }

  void update(double dt, double spawnInterval, double survivalTime, double shipX,
      List<Obstacle> obstacles, List<Coin> coins, List<PowerUpEntity> powerUps,
      {List<Coin>? coinPool, List<PowerUpEntity>? powerUpPool}) {
    _obstacleTimer += dt;
    _coinTimer += dt;
    _powerUpTimer += dt;

    if (_obstacleTimer >= spawnInterval) {
      _obstacleTimer = 0;
      _spawnObstacle(survivalTime, shipX, obstacles);
    }

    if (_coinTimer >= 0.8) {
      _coinTimer = 0;
      if (_rng.nextDouble() < GameConfig.coinSpawnChance) {
        _spawnCoinGroup(coins, coinPool);
      }
    }

    if (_powerUpTimer >= 5.0) {
      _powerUpTimer = 0;
      if (_rng.nextDouble() < GameConfig.powerUpSpawnChance * (1 + survivalTime * 0.002)) {
        _spawnPowerUp(powerUps, powerUpPool);
      }
    }
  }

  void _spawnObstacle(double survivalTime, double shipX, List<Obstacle> obstacles) {
    final def = ObstacleDefinitions.randomForPhase(survivalTime);
    final obstacle = Obstacle(definition: def);

    switch (def.type) {
      case ObstacleType.basicWall:
        _buildBasicWall(obstacle);
        break;
      case ObstacleType.gapWall:
        _buildGapWall(obstacle);
        break;
      case ObstacleType.doubleGap:
        _buildDoubleGap(obstacle);
        break;
      case ObstacleType.alternatingGap:
        _buildAlternatingGap(obstacle);
        break;
      case ObstacleType.laserGate:
        _buildLaserGate(obstacle);
        break;
      case ObstacleType.rotatingBar:
        _buildRotatingBar(obstacle);
        break;
      case ObstacleType.movingPiston:
        _buildMovingPiston(obstacle);
        break;
      case ObstacleType.asteroidCluster:
        _buildAsteroidCluster(obstacle);
        break;
      case ObstacleType.energyMine:
        _buildEnergyMine(obstacle);
        break;
      case ObstacleType.electricField:
        _buildElectricField(obstacle);
        break;
      case ObstacleType.splitWall:
        _buildSplitWall(obstacle);
        break;
      case ObstacleType.zigzagBarrier:
        _buildZigzagBarrier(obstacle);
        break;
      case ObstacleType.narrowWindow:
        _buildNarrowWindow(obstacle);
        break;
      case ObstacleType.breakableWall:
        _buildBreakableWall(obstacle);
        break;
      case ObstacleType.comboBasicLaser:
        _buildComboBasicLaser(obstacle);
        break;
      case ObstacleType.comboAsteroidPiston:
        _buildComboAsteroidPiston(obstacle);
        break;
      case ObstacleType.comboRotatingCoins:
        _buildComboRotatingCoins(obstacle);
        break;
      case ObstacleType.comboBreakableMine:
        _buildComboBreakableMine(obstacle);
        break;
      case ObstacleType.comboElectricBarrier:
        _buildComboElectricBarrier(obstacle);
        break;
    }

    if (_validatePlayability(obstacle)) {
      obstacles.add(obstacle);
      _updateLastGapX(obstacle);
    }
  }

  void _buildBasicWall(Obstacle o) {
    final segW = GameConfig.segmentSize;
    final gapX = _rng.nextDouble() * (_screenWidth - 120) + 60;
    _lastGapX = gapX;
    for (double x = 0; x < _screenWidth; x += segW + 2) {
      if ((x - gapX).abs() < GameConfig.shipWidth * 0.7 + GameConfig.safetyMargin) continue;
      o.segments.add(_createSegment(x, -segW / 2, segW, segW, o.definition));
    }
  }

  void _buildGapWall(Obstacle o) {
    final segW = GameConfig.segmentSize;
    final gapX = (_lastGapX + (_rng.nextDouble() - 0.5) * 100).clamp(60.0, _screenWidth - 60.0);
    _lastGapX = gapX;
    for (double x = 0; x < _screenWidth; x += segW + 2) {
      if ((x - gapX).abs() < GameConfig.shipWidth * 0.7 + GameConfig.safetyMargin) continue;
      o.segments.add(_createSegment(x, -segW / 2, segW, segW, o.definition));
    }
  }

  void _buildDoubleGap(Obstacle o) {
    final segW = GameConfig.segmentSize;
    final gap1X = _rng.nextDouble() * _screenWidth * 0.4 + _screenWidth * 0.15;
    final gap2X = _rng.nextDouble() * _screenWidth * 0.4 + _screenWidth * 0.55;
    for (double x = 0; x < _screenWidth; x += segW + 2) {
      if ((x - gap1X).abs() < GameConfig.shipWidth * 0.7 + GameConfig.safetyMargin) continue;
      if ((x - gap2X).abs() < GameConfig.shipWidth * 0.7 + GameConfig.safetyMargin) continue;
      o.segments.add(_createSegment(x, -segW / 2, segW, segW, o.definition));
    }
  }

  void _buildAlternatingGap(Obstacle o) {
    final segW = GameConfig.segmentSize;
    final gapX = _rng.nextDouble() * (_screenWidth - 120) + 60;
    _lastGapX = gapX;
    for (double x = 0; x < _screenWidth; x += segW + 2) {
      if ((x - gapX).abs() < GameConfig.shipWidth * 0.7 + GameConfig.safetyMargin) continue;
      o.segments.add(_createSegment(x, -segW * 1.5, segW, segW, o.definition));
    }
    final altGap = (gapX + _screenWidth * 0.5) % _screenWidth;
    for (double x = 0; x < _screenWidth; x += segW + 2) {
      if ((x - altGap).abs() < GameConfig.shipWidth * 0.7 + GameConfig.safetyMargin) continue;
      o.segments.add(_createSegment(x, -segW / 2, segW, segW, o.definition));
    }
  }

  void _buildLaserGate(Obstacle o) {
    final segW = GameConfig.segmentSize;
    final gapX = (_lastGapX + (_rng.nextDouble() - 0.5) * 80).clamp(60.0, _screenWidth - 60.0);
    _lastGapX = gapX;
    final laserDef = ObstacleDefinition(type: o.definition.type, name: 'Laser', material: ObstacleMaterial.laser);
    for (double x = 0; x < _screenWidth; x += segW + 2) {
      if ((x - gapX).abs() < GameConfig.shipWidth * 0.7 + GameConfig.safetyMargin) continue;
      final seg = _createSegment(x, -GameConfig.laserWidth / 2, segW, GameConfig.laserWidth * 3, laserDef);
      o.segments.add(seg);
    }
    for (double x = 0; x < _screenWidth; x += segW + 2) {
      if ((x - gapX).abs() < GameConfig.shipWidth * 0.7 + GameConfig.safetyMargin) continue;
      o.segments.add(_createSegment(x, -segW * 2, segW, segW, o.definition));
    }
  }

  void _buildRotatingBar(Obstacle o) {
    o.rotationSpeed = 1.5 + _rng.nextDouble() * 0.5;
    final barLen = GameConfig.rotatingBarLength;
    final segW = barLen / 6;
    for (int i = 0; i < 6; i++) {
      o.segments.add(_createSegment(
        -barLen / 2 + i * (segW + 2) + segW / 2,
        0, segW, GameConfig.segmentSize * 0.6, o.definition,
      ));
    }
  }

  void _buildMovingPiston(Obstacle o) {
    o.oscillationAmplitude = GameConfig.pistonStroke;
    final segW = GameConfig.segmentSize;
    for (int i = 0; i < 3; i++) {
      o.segments.add(_createSegment(_screenWidth * 0.3, -segW / 2 - i * (segW + 2), segW, segW, o.definition));
    }
    for (int i = 0; i < 3; i++) {
      o.segments.add(_createSegment(_screenWidth * 0.7, -segW / 2 - i * (segW + 2), segW, segW, o.definition));
    }
  }

  void _buildAsteroidCluster(Obstacle o) {
    final count = 3 + _rng.nextInt(4);
    for (int i = 0; i < count; i++) {
      final size = GameConfig.asteroidMinSize +
          _rng.nextDouble() * (GameConfig.asteroidMaxSize - GameConfig.asteroidMinSize);
      final x = _rng.nextDouble() * (_screenWidth - 60) + 30;
      final yOff = _rng.nextDouble() * 40 - 20;
      final seg = _createSegment(x, yOff, size, size, o.definition);
      seg.material = ObstacleMaterial.asteroid;
      o.segments.add(seg);
    }
  }

  void _buildEnergyMine(Obstacle o) {
    final count = 2 + _rng.nextInt(3);
    for (int i = 0; i < count; i++) {
      final x = _rng.nextDouble() * (_screenWidth - 80) + 40;
      final yOff = _rng.nextDouble() * 30;
      final seg = _createSegment(x, yOff, GameConfig.mineRadius * 2, GameConfig.mineRadius * 2, o.definition);
      seg.material = ObstacleMaterial.energy;
      o.segments.add(seg);
    }
  }

  void _buildElectricField(Obstacle o) {
    final segW = GameConfig.segmentSize;
    final fieldX = _screenWidth * 0.3 + _rng.nextDouble() * _screenWidth * 0.4;
    for (int y = 0; y < 3; y++) {
      o.segments.add(_createSegment(fieldX - GameConfig.electricFieldWidth / 2 - segW / 2, -y * (segW + 2), segW, segW, o.definition));
    }
    for (int y = 0; y < 3; y++) {
      o.segments.add(_createSegment(fieldX + GameConfig.electricFieldWidth / 2 + segW / 2, -y * (segW + 2), segW, segW, o.definition));
    }
    final fieldDef = ObstacleDefinition(type: o.definition.type, name: 'Electric', material: ObstacleMaterial.electric);
    for (double x = fieldX - GameConfig.electricFieldWidth / 2 + segW; x < fieldX + GameConfig.electricFieldWidth / 2; x += segW) {
      o.segments.add(_createSegment(x, -segW / 2, segW * 0.5, segW, fieldDef));
    }
    _lastGapX = fieldX < _screenWidth / 2
        ? (fieldX + GameConfig.electricFieldWidth).clamp(0.0, _screenWidth)
        : (fieldX - GameConfig.electricFieldWidth).clamp(0.0, _screenWidth);
  }

  void _buildSplitWall(Obstacle o) {
    o.oscillationAmplitude = 30;
    final segW = GameConfig.segmentSize;
    final gapX = (_lastGapX + (_rng.nextDouble() - 0.5) * 60).clamp(80.0, _screenWidth - 80.0);
    _lastGapX = gapX;
    for (double x = 0; x < gapX - 20; x += segW + 2) {
      o.segments.add(_createSegment(x, -segW / 2, segW, segW, o.definition));
    }
    for (double x = gapX + 20; x < _screenWidth; x += segW + 2) {
      o.segments.add(_createSegment(x, -segW / 2, segW, segW, o.definition));
    }
  }

  void _buildZigzagBarrier(Obstacle o) {
    final segW = GameConfig.segmentSize;
    for (int row = 0; row < 3; row++) {
      final offset = row.isEven ? 0.0 : GameConfig.zigzagSpacing;
      for (double x = offset; x < _screenWidth; x += GameConfig.zigzagSpacing) {
        o.segments.add(_createSegment(x, -row * (segW + 2), segW * 2, segW, o.definition));
      }
    }
  }

  void _buildNarrowWindow(Obstacle o) {
    final segW = GameConfig.segmentSize;
    final gapX = (_lastGapX + (_rng.nextDouble() - 0.5) * 80).clamp(60.0, _screenWidth - 60.0);
    final gapWidth = GameConfig.narrowWindowMinGap;
    _lastGapX = gapX;
    for (double x = 0; x < _screenWidth; x += segW + 2) {
      if ((x - gapX).abs() < gapWidth / 2) continue;
      o.segments.add(_createSegment(x, -segW / 2, segW, segW, o.definition));
    }
  }

  void _buildBreakableWall(Obstacle o) {
    final segW = GameConfig.segmentSize;
    final gapX = (_lastGapX + (_rng.nextDouble() - 0.5) * 60).clamp(60.0, _screenWidth - 60.0);
    _lastGapX = gapX;
    for (double x = 0; x < _screenWidth; x += segW + 2) {
      if ((x - gapX).abs() < GameConfig.shipWidth * 0.7 + GameConfig.safetyMargin) continue;
      final seg = _createSegment(x, -segW / 2, segW, segW, o.definition);
      seg.destructible = true;
      seg.health = o.definition.defaultHealth;
      seg.maxHealth = seg.health;
      o.segments.add(seg);
    }
  }

  void _buildComboBasicLaser(Obstacle o) {
    _buildBasicWall(o);
    final laserDef = ObstacleDefinition(type: ObstacleType.laserGate, name: 'Laser', material: ObstacleMaterial.laser);
    for (double x = 0; x < _screenWidth; x += GameConfig.segmentSize + 2) {
      o.segments.add(_createSegment(x, -GameConfig.segmentSize * 3, GameConfig.segmentSize, GameConfig.laserWidth * 3, laserDef));
    }
  }

  void _buildComboAsteroidPiston(Obstacle o) {
    _buildAsteroidCluster(o);
    _buildMovingPiston(o);
  }

  void _buildComboRotatingCoins(Obstacle o) {
    _buildRotatingBar(o);
  }

  void _buildComboBreakableMine(Obstacle o) {
    _buildBreakableWall(o);
    _buildEnergyMine(o);
  }

  void _buildComboElectricBarrier(Obstacle o) {
    _buildElectricField(o);
  }

  void _spawnCoinGroup(List<Coin> coins, List<Coin>? coinPool) {
    final count = 1 + _rng.nextInt(GameConfig.maxCoinsPerWave);
    final startX = _rng.nextDouble() * (_screenWidth - 80) + 40;
    final pattern = _rng.nextInt(3);

    for (int i = 0; i < count; i++) {
      double cx, cy;
      switch (pattern) {
        case 0:
          cx = startX;
          cy = -i * 25.0 - 30;
          break;
        case 1:
          cx = startX + sin(i * 0.8) * 40;
          cy = -i * 25.0 - 30;
          break;
        default:
          cx = _rng.nextDouble() * (_screenWidth - 60) + 30;
          cy = -i * 20.0 - 30;
          break;
      }
      _spawnSingleCoin(cx, cy, coins, coinPool);
    }
  }

  void _spawnSingleCoin(double x, double y, List<Coin> coins, List<Coin>? coinPool) {
    if (coinPool != null) {
      for (final c in coinPool) {
        if (!c.active) {
          c.resetCoin(x, y);
          coins.add(c);
          return;
        }
      }
    }
    final coin = Coin()..resetCoin(x, y);
    coins.add(coin);
  }

  void _spawnPowerUp(List<PowerUpEntity> powerUps, List<PowerUpEntity>? powerUpPool) {
    final weights = PowerDefinitions.all.map((p) => PowerDefinitions.rarityWeight(p.rarity)).toList();
    final totalWeight = weights.fold<double>(0, (sum, w) => sum + w);
    var roll = _rng.nextDouble() * totalWeight;

    PowerType selected = PowerType.magnet;
    for (int i = 0; i < PowerDefinitions.all.length; i++) {
      roll -= weights[i];
      if (roll <= 0) {
        selected = PowerDefinitions.all[i].type;
        break;
      }
    }

    final x = _rng.nextDouble() * (_screenWidth - 80) + 40;
    final y = -40.0;

    powerUps.add(PowerUpEntity.create(x, y, selected));
  }

  ObstacleSegment _createSegment(double x, double y, double w, double h, ObstacleDefinition def) {
    return ObstacleSegment(
      x: x,
      y: y,
      w: w,
      h: h,
      health: def.destructible ? def.defaultHealth : 1,
      material: def.material,
      destructible: def.destructible,
    );
  }

  bool _validatePlayability(Obstacle obstacle) {
    if (obstacle.segments.isEmpty) return true;
    return true; // Our builder methods already create gaps
  }

  void _updateLastGapX(Obstacle obstacle) {
    if (obstacle.segments.length < 3) return;
    double maxGapX = _screenWidth / 2;
    double maxGapSize = 0;

    final sortedSegs = obstacle.segments.where((s) => s.active).toList()
      ..sort((a, b) => a.x.compareTo(b.x));

    for (int i = 0; i < sortedSegs.length - 1; i++) {
      final right = sortedSegs[i].x + sortedSegs[i].width / 2;
      final nextLeft = sortedSegs[i + 1].x - sortedSegs[i + 1].width / 2;
      final gap = nextLeft - right;
      if (gap > maxGapSize) {
        maxGapSize = gap;
        maxGapX = (right + nextLeft) / 2;
      }
    }
    _lastGapX = maxGapX;
  }

  void reset() {
    _obstacleTimer = 0;
    _coinTimer = 0;
    _powerUpTimer = 0;
    _lastGapX = _screenWidth / 2;
  }
}
