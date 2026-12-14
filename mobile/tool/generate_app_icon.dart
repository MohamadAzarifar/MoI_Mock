// Generates launcher master PNGs from the splash Iran outline geometry.
// Run from mobile/: flutter test tool/generate_app_icon.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

const _sizePx = 1024;
const _bg = Color(0xFF05080F);
const _accent = Color(0xFF00E5FF);
const _highlight = Color(0xFFE6FFFF);
// Adaptive / iOS safe-zone inset (splash painter uses 0.06).
const _pad = 0.20;

// Same normalized outline as IranOutlineIllustration.
const _norm = <Offset>[
  Offset(0.041, 0.0089),
  Offset(0.0577, 0.0328),
  Offset(0.0732, 0.0514),
  Offset(0.1324, 0.0594),
  Offset(0.1599, 0.0315),
  Offset(0.224, 0.0267),
  Offset(0.2071, 0.0646),
  Offset(0.2467, 0.0902),
  Offset(0.3074, 0.1571),
  Offset(0.4185, 0.2154),
  Offset(0.5098, 0.2016),
  Offset(0.5511, 0.1586),
  Offset(0.5768, 0.1233),
  Offset(0.6376, 0.1108),
  Offset(0.6834, 0.102),
  Offset(0.7125, 0.1276),
  Offset(0.7505, 0.1423),
  Offset(0.7935, 0.1534),
  Offset(0.8069, 0.1794),
  Offset(0.8895, 0.2188),
  Offset(0.8901, 0.2522),
  Offset(0.8926, 0.2802),
  Offset(0.887, 0.3156),
  Offset(0.8738, 0.3506),
  Offset(0.8553, 0.4057),
  Offset(0.858, 0.4607),
  Offset(0.8863, 0.5657),
  Offset(0.9097, 0.6225),
  Offset(0.902, 0.7223),
  Offset(0.9342, 0.7671),
  Offset(0.9718, 0.8459),
  Offset(1.0, 0.8601),
  Offset(0.9707, 0.8923),
  Offset(0.947, 0.9034),
  Offset(0.9162, 0.9497),
  Offset(0.9061, 0.9913),
  Offset(0.8511, 0.9749),
  Offset(0.8385, 0.9788),
  Offset(0.7819, 0.9771),
  Offset(0.7398, 0.9644),
  Offset(0.7094, 0.9532),
  Offset(0.6815, 0.9282),
  Offset(0.6713, 0.8679),
  Offset(0.6584, 0.858),
  Offset(0.6148, 0.8668),
  Offset(0.5797, 0.8867),
  Offset(0.5261, 0.8881),
  Offset(0.465, 0.8581),
  Offset(0.4164, 0.8125),
  Offset(0.3766, 0.7837),
  Offset(0.3564, 0.7338),
  Offset(0.3454, 0.7156),
  Offset(0.3175, 0.6684),
  Offset(0.2833, 0.6539),
  Offset(0.2657, 0.6483),
  Offset(0.2696, 0.6322),
  Offset(0.2555, 0.6355),
  Offset(0.2406, 0.6606),
  Offset(0.2272, 0.6525),
  Offset(0.1898, 0.5685),
  Offset(0.1803, 0.5159),
  Offset(0.1625, 0.4973),
  Offset(0.1074, 0.4524),
  Offset(0.0976, 0.4279),
  Offset(0.0761, 0.3964),
  Offset(0.0769, 0.369),
  Offset(0.0858, 0.346),
  Offset(0.0962, 0.3215),
  Offset(0.1084, 0.3065),
  Offset(0.112, 0.2757),
  Offset(0.0976, 0.2678),
  Offset(0.0676, 0.2567),
  Offset(0.0531, 0.2237),
  Offset(0.0453, 0.1944),
  Offset(0.0406, 0.1707),
  Offset(0.0255, 0.1354),
  Offset(0.0115, 0.1208),
  Offset(0.0142, 0.0944),
  Offset(0.0083, 0.0567),
  Offset(0.0003, 0.0278),
  Offset(0.023, 0.005),
  Offset(0.041, 0.0089),
];

Path _iranPath(Size size) {
  final usable = size.shortestSide * (1 - _pad * 2);
  final ox = (size.width - usable) / 2;
  final oy = (size.height - usable) / 2;
  final path = Path()
    ..moveTo(ox + _norm.first.dx * usable, oy + _norm.first.dy * usable);
  for (final point in _norm.skip(1)) {
    path.lineTo(ox + point.dx * usable, oy + point.dy * usable);
  }
  path.close();
  return path;
}

void _paintOutline(Canvas canvas, Size size) {
  final path = _iranPath(size);
  // Scale strokes from the splash's ~220px canvas.
  final s = size.shortestSide / 220;

  canvas.drawPath(
    path,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14 * s
      ..color = _accent.withValues(alpha: .2)
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 12 * s),
  );
  canvas.drawPath(
    path,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6 * s
      ..color = _accent.withValues(alpha: .45)
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 5 * s),
  );
  canvas.drawPath(
    path,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4 * s
      ..color = _accent
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true,
  );
  canvas.drawPath(
    path,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1 * s
      ..color = _highlight
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..blendMode = BlendMode.plus,
  );
}

Future<ui.Image> _render({required bool withBackground}) async {
  final size = Size(_sizePx.toDouble(), _sizePx.toDouble());
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  if (withBackground) {
    canvas.drawRect(Offset.zero & size, Paint()..color = _bg);
  } else {
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0x00000000));
  }
  _paintOutline(canvas, size);
  final picture = recorder.endRecording();
  return picture.toImage(_sizePx, _sizePx);
}

Future<void> _writePng(ui.Image image, String path) async {
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  if (bytes == null) {
    fail('Failed to encode PNG for $path');
  }
  final file = File(path);
  await file.parent.create(recursive: true);
  await file.writeAsBytes(bytes.buffer.asUint8List());
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('generate app icon branding PNGs', () async {
    final root = Directory.current.path;
    final branding = p.join(root, 'assets', 'branding');

    final full = await _render(withBackground: true);
    await _writePng(full, p.join(branding, 'app_icon.png'));
    full.dispose();

    final foreground = await _render(withBackground: false);
    await _writePng(foreground, p.join(branding, 'app_icon_foreground.png'));
    foreground.dispose();

    expect(File(p.join(branding, 'app_icon.png')).existsSync(), isTrue);
    expect(
      File(p.join(branding, 'app_icon_foreground.png')).existsSync(),
      isTrue,
    );
  });
}
