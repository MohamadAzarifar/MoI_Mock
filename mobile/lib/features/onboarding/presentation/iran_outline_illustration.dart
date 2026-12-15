import 'package:flutter/material.dart';

import '../../../core/design_system/theme.dart';
import '../../../core/localization/catalog.dart';

/// Neon outline of Iran for the welcome hero — drawn, not a bitmap asset.
class IranOutlineIllustration extends StatelessWidget {
  const IranOutlineIllustration({
    super.key,
    this.color = Brand.sky,
  });

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: L.message697,
      image: true,
      child: CustomPaint(
        painter: _IranOutlinePainter(color),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _IranOutlinePainter extends CustomPainter {
  _IranOutlinePainter(this.color);

  final Color color;

  // Simplified country outline from Natural Earth geometry (normalized 0–1).
  static const _norm = <Offset>[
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

  Path _pathFor(Size size) {
    const pad = 0.06;
    final usable = size.shortestSide * (1 - pad * 2);
    final ox = (size.width - usable) / 2;
    final oy = (size.height - usable) / 2;
    final path = Path()
      ..moveTo(ox + _norm.first.dx * usable, oy + _norm.first.dy * usable);
    for (final p in _norm.skip(1)) {
      path.lineTo(ox + p.dx * usable, oy + p.dy * usable);
    }
    path.close();
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final path = _pathFor(size);

    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..color = color.withValues(alpha: .2)
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..color = color.withValues(alpha: .45)
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..color = color
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..isAntiAlias = true,
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Brand.sky
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..blendMode = BlendMode.plus,
    );
  }

  @override
  bool shouldRepaint(covariant _IranOutlinePainter oldDelegate) =>
      oldDelegate.color != color;
}
