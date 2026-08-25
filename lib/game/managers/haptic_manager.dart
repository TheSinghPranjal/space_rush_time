import 'package:flutter/services.dart';

/// Haptic feedback manager with configurable patterns.
class HapticManager {
  static final HapticManager _instance = HapticManager._();
  factory HapticManager() => _instance;
  HapticManager._();

  bool enabled = true;

  void lightTap() {
    if (!enabled) return;
    HapticFeedback.lightImpact();
  }

  void mediumPulse() {
    if (!enabled) return;
    HapticFeedback.mediumImpact();
  }

  void strongPulse() {
    if (!enabled) return;
    HapticFeedback.heavyImpact();
  }

  void lightDoublePulse() {
    if (!enabled) return;
    HapticFeedback.lightImpact();
    Future.delayed(const Duration(milliseconds: 50), () {
      if (enabled) HapticFeedback.lightImpact();
    });
  }

  void strongShortPulse() {
    if (!enabled) return;
    HapticFeedback.heavyImpact();
  }

  void toggle() {
    enabled = !enabled;
  }
}
