import 'package:flutter/material.dart';

/// Broker Vault palette (matches the web CSS variables).
class AppColors {
  AppColors._();

  static const g = Color(0xFF1D6B42); // --g     primary green
  static const gdk = Color(0xFF145230); // --gdk   dark green
  static const glt = Color(0xFF27954D); // --glt   light green
  static const gpal = Color(0xFFE8F5EE); // --gpal  pale green
  static const gmid = Color(0xFFC2DECE); // --gmid  mid green
  static const gold = Color(0xFFD4A017); // --gold
  static const goldp = Color(0xFFFFF8E6); // --goldp pale gold
  static const txt = Color(0xFF16271E); // --txt
  static const soft = Color(0xFF4A6657); // --soft
  static const muted = Color(0xFF8AAA98); // --muted
  static const bdr = Color(0xFFD0E8D8); // --bdr
  static const bg = Color(0xFFF6FAF8); // --bg
  static const white = Color(0xFFFFFFFF); // --white
  static const danger = Color(0xFFC0392B); // --danger

  static const double radius = 14;

  /// --shadow: 0 3px 18px rgba(29,107,66,.10)
  static const shadow = [
    BoxShadow(color: Color(0x1A1D6B42), offset: Offset(0, 3), blurRadius: 18),
  ];

  /// --shadowH: 0 8px 30px rgba(29,107,66,.18)
  static const shadowH = [
    BoxShadow(color: Color(0x2E1D6B42), offset: Offset(0, 8), blurRadius: 30),
  ];
}
