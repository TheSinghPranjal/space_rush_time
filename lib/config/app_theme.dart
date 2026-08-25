import 'package:flutter/material.dart';
import 'game_config.dart';

/// Shared visual language for gameplay UI, home, pause, game over, settings.
class AppTheme {
  AppTheme._();

  static const Color bg = GameConfig.colorBgDeep;
  static const Color panel = Color(0xCC12162A);
  static const Color stroke = Color(0x33FFFFFF);
  static const Color text = Colors.white;
  static const Color dim = GameConfig.colorHudDim;
  static const Color accent = GameConfig.colorShipEngine;

  static const TextStyle display = TextStyle(
    fontSize: 56,
    fontWeight: FontWeight.w900,
    color: text,
    letterSpacing: 10,
    height: 1.05,
  );

  static const TextStyle heading = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w800,
    color: text,
    letterSpacing: 4,
  );

  static const TextStyle hud = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w800,
    color: GameConfig.colorHudText,
  );

  static const TextStyle body = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w500,
    color: dim,
    height: 1.4,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: dim,
    letterSpacing: 1.4,
  );

  static const TextStyle button = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: text,
    letterSpacing: 2.4,
  );

  static BoxDecoration panelDecoration({Color? color, Color? border}) {
    return BoxDecoration(
      color: color ?? panel,
      borderRadius: BorderRadius.circular(GameConfig.buttonRadius),
      border: Border.all(color: border ?? stroke),
    );
  }
}
