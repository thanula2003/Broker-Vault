import 'package:flutter/material.dart';

/// Full Broker Vault badge (with the name). Use on login / loading screens.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 96});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/icon/app_logo.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      errorBuilder: (_, __, ___) => Icon(Icons.home_work_rounded, size: size),
    );
  }
}

/// Emblem only (house + folder), no text. Use at small sizes, e.g. app bars.
class AppMark extends StatelessWidget {
  const AppMark({super.key, this.size = 28});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/icon/app_mark.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      errorBuilder: (_, __, ___) => Icon(Icons.home_work_rounded, size: size),
    );
  }
}
