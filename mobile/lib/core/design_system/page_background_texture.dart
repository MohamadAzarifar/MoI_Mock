import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Selectable page backdrop styles for home / services.
enum PageTextureKind {
  /// Soft paper-like micro-speckle (home).
  noise,

  /// Faint regular dot lattice (services).
  geometric,
}

/// Non-interactive, static texture painted behind page content.
///
/// Speckles are recorded once per size/color into a [ui.Picture] so scroll
/// frames do not re-issue thousands of drawCircle calls.
class PageBackgroundTexture extends StatefulWidget {
  const PageBackgroundTexture({super.key, required this.kind});

  final PageTextureKind kind;

  @override
  State<PageBackgroundTexture> createState() => _PageBackgroundTextureState();
}

class _PageBackgroundTextureState extends State<PageBackgroundTexture> {
  ui.Picture? _picture;
  Size? _pictureSize;
  Color? _pictureInk;
  PageTextureKind? _pictureKind;

  @override
  void dispose() {
    _picture?.dispose();
    super.dispose();
  }

  void _ensurePicture(Size size, Color ink) {
    if (_picture != null &&
        _pictureSize == size &&
        _pictureInk == ink &&
        _pictureKind == widget.kind) {
      return;
    }
    _picture?.dispose();
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    switch (widget.kind) {
      case PageTextureKind.noise:
        _paintNoise(canvas, size, ink);
      case PageTextureKind.geometric:
        _paintGeometric(canvas, size, ink);
    }
    _picture = recorder.endRecording();
    _pictureSize = size;
    _pictureInk = ink;
    _pictureKind = widget.kind;
  }

  static void _paintNoise(Canvas canvas, Size size, Color ink) {
    final paint = Paint()..color = ink;
    // Slightly coarser than the original 7px grid — same look, fewer dots.
    const step = 10.0;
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

  static void _paintGeometric(Canvas canvas, Size size, Color ink) {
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

  static double _unit(int seed) {
    final x = math.sin(seed.toDouble() * 12.9898) * 43758.5453;
    return x - x.floorToDouble();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = scheme.onSurface.withValues(alpha: dark ? .055 : .04);

    return IgnorePointer(
      child: RepaintBoundary(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final size = Size(constraints.maxWidth, constraints.maxHeight);
            if (!size.isEmpty && size.isFinite) {
              _ensurePicture(size, ink);
            }
            return CustomPaint(
              painter: _CachedPicturePainter(_picture),
              size: size,
            );
          },
        ),
      ),
    );
  }
}

class _CachedPicturePainter extends CustomPainter {
  _CachedPicturePainter(this.picture);

  final ui.Picture? picture;

  @override
  void paint(Canvas canvas, Size size) {
    final picture = this.picture;
    if (picture != null) canvas.drawPicture(picture);
  }

  @override
  bool shouldRepaint(covariant _CachedPicturePainter oldDelegate) =>
      oldDelegate.picture != picture;
}
