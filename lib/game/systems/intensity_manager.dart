import 'dart:math';

/// Session rhythm / intensity independent of the cumulative speed multiplier.
class IntensityManager {
  double intensity = 0.25;
  double _phase = 0;
  double _peakTimer = 0;
  double _restTimer = 0;
  bool inPeak = false;
  bool inRecovery = false;
  final Random _rng;

  IntensityManager({Random? rng}) : _rng = rng ?? Random();

  void update(double dt, double survivalTime) {
    _phase += dt;
    final wave = 0.5 + 0.5 * sin(_phase * 0.22);
    final phaseBoost = (survivalTime / 240.0).clamp(0.0, 0.45);

    _peakTimer -= dt;
    _restTimer -= dt;

    if (!inPeak && !inRecovery && _peakTimer <= 0 && _rng.nextDouble() < 0.008) {
      inPeak = true;
      _peakTimer = 2.5 + _rng.nextDouble() * 2.0;
    }
    if (inPeak && _peakTimer <= 0) {
      inPeak = false;
      inRecovery = true;
      _restTimer = 1.4 + _rng.nextDouble() * 1.4;
    }
    if (inRecovery && _restTimer <= 0) {
      inRecovery = false;
      _peakTimer = 8 + _rng.nextDouble() * 10;
    }

    var target = 0.2 + wave * 0.35 + phaseBoost;
    if (inPeak) target = (target + 0.35).clamp(0.0, 1.15);
    if (inRecovery) target = (target * 0.45).clamp(0.08, 0.45);
    intensity += (target - intensity) * dt * 2.2;
  }

  double get spawnIntervalScale {
    if (inRecovery) return 1.35;
    if (inPeak) return 0.82;
    return 1.0;
  }

  bool get preferSimplePatterns => inRecovery || intensity < 0.28;

  void reset() {
    intensity = 0.25;
    _phase = 0;
    _peakTimer = 10;
    _restTimer = 0;
    inPeak = false;
    inRecovery = false;
  }
}
