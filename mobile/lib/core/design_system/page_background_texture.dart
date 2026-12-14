import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Selectable page backdrop styles for home / services.
enum PageTextureKind {
  /// Soft paper-like micro-speckle (home).
  noise,

  /// Faint regular dot lattice (services).
  geometric,
}

/// Non-interactive, static texture painted behind page content.
class PageBackgroundTexture extends StatelessWidget {
  const PageBackgroundTexture({super.key, required this.kind});

  final PageTextureKind kind;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = scheme.onSurface.withValues(alpha: dark ? .055 : .04);

    return IgnorePointer(
      child: CustomPaint(
        painter: switch (kind) {
          PageTextureKind.noise => _NoiseTexturePainter(ink),
          PageTextureKind.geometric => _GeometricTexturePainter(ink),
        },
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _NoiseTexturePainter extends CustomPainter {
  _NoiseTexturePainter(this.ink);
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = ink;
    // Deterministic grid of jittered speckles — stable across rebuilds.
    const step = 7.0;
    final cols = (size.width / step).ceil() + 1;
    final rows = (size.height / step).ceil() + 1;
    for (var row = 0; row < rows; row++) {
      for (var col = 0; col < cols; col++) {
        final seed = row * 73856093 ^ col * 19349663;
        final t = _unit(seed);
        if (t > 0.42) continue;
        final jx = (_unit(seed ^ 0x9e3779b9) - 0.5) * step;
        final jy = (_unit(seed ^ 0x85ebca6b) - 0.5) * step;
        final r = 0.45 + _unit(seed ^ 0xc2b2ae35) * 0.85;
        canvas.drawCircle(
          Offset(col * step + jx, row * step + jy),
          r,
          paint,
        );
      }
    }
  }

  static double _unit(int seed) {
    final x = math.sin(seed.toDouble() * 12.9898) * 43758.5453;
    return x - x.floorToDouble();
  }

  @override
  bool shouldRepaint(covariant _NoiseTexturePainter oldDelegate) =>
      oldDelegate.ink != ink;
}

class _GeometricTexturePainter extends CustomPainter {
  _GeometricTexturePainter(this.ink);
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = ink;
    const step = 18.0;
    const radius = 1.15;
    final cols = (size.width / step).ceil() + 1;
    final rows = (size.height / step).ceil() + 1;
    for (var row = 0; row < rows; row++) {
      final y = row * step + step * 0.5;
      final offsetX = row.isOdd ? step * 0.5 : 0.0;
      for (var col = 0; col < cols; col++) {
        final x = col * step + step * 0.5 + offsetX;
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GeometricTexturePainter oldDelegate) =>
      oldDelegate.ink != ink;
}
