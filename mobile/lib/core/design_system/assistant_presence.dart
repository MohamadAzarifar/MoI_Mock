import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../localization/catalog.dart';

enum AssistantPresenceState { idle, thinking }

/// Clay cloud character (Grok-studio style) used as the assistant's face.
class AssistantPresence extends StatefulWidget {
  const AssistantPresence({
    super.key,
    required this.size,
    this.state = AssistantPresenceState.idle,
    this.excludeSemantics = false,
  });

  final double size;
  final AssistantPresenceState state;

  /// When true, parent chrome/tooltips own the accessible name.
  final bool excludeSemantics;

  @override
  State<AssistantPresence> createState() => _AssistantPresenceState();
}

class _AssistantPresenceState extends State<AssistantPresence>
    with TickerProviderStateMixin {
  late final AnimationController _breathe;
  late final AnimationController _blink;
  late final Listenable _tick;
  final _rng = math.Random();
  Timer? _blinkWait;
  var _doublePending = false;

  Duration get _breathePeriod =>
      widget.state == AssistantPresenceState.thinking
      ? const Duration(milliseconds: 900)
      : const Duration(milliseconds: 2400);

  @override
  void initState() {
    super.initState();
    _breathe = AnimationController(vsync: this, duration: _breathePeriod);
    // Full lid close + open in one shot (Grok-style).
    _blink = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    )..addStatusListener(_onBlinkStatus);
    _tick = Listenable.merge([_breathe, _blink]);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncMotion();
  }

  @override
  void didUpdateWidget(covariant AssistantPresence oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) {
      _breathe.duration = _breathePeriod;
      _syncMotion();
    }
  }

  void _onBlinkStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || !mounted) return;
    _blink.value = 0;
    if (_doublePending) {
      _doublePending = false;
      _blinkWait?.cancel();
      _blinkWait = Timer(const Duration(milliseconds: 110), () {
        if (!mounted || MediaQuery.disableAnimationsOf(context)) return;
        _blink.forward(from: 0);
      });
      return;
    }
    _scheduleNextBlink();
  }

  void _syncMotion() {
    final disable = MediaQuery.disableAnimationsOf(context);
    _blinkWait?.cancel();
    _blinkWait = null;
    if (disable) {
      _breathe.stop();
      _breathe.value = 0;
      _blink.stop();
      _blink.value = 0;
      _doublePending = false;
      return;
    }
    if (!_breathe.isAnimating) {
      _breathe.repeat();
    }
    if (!_blink.isAnimating) {
      _scheduleNextBlink();
    }
  }

  void _scheduleNextBlink() {
    _blinkWait?.cancel();
    if (!mounted || MediaQuery.disableAnimationsOf(context)) return;
    // Idle ~3–4.6s; thinking a bit more often. Rare double-blink.
    final thinking = widget.state == AssistantPresenceState.thinking;
    final gapMs = thinking
        ? 1800 + _rng.nextInt(1400)
        : 2800 + _rng.nextInt(1800);
    _blinkWait = Timer(Duration(milliseconds: gapMs), () {
      if (!mounted || MediaQuery.disableAnimationsOf(context)) return;
      _doublePending = _rng.nextDouble() < 0.22;
      _blink.forward(from: 0);
    });
  }

  /// 1 = fully open, ~0.06 = nearly closed lid line.
  double get _eyeOpen {
    final v = _blink.value;
    if (v <= 0) return 1;
    // Fast ease-in close, softer ease-out open (studio feel).
    if (v <= 0.4) {
      final t = Curves.easeInCubic.transform(v / 0.4);
      return 1 - t * 0.94;
    }
    final t = Curves.easeOutCubic.transform((v - 0.4) / 0.6);
    return 0.06 + t * 0.94;
  }

  @override
  void dispose() {
    _blinkWait?.cancel();
    _blink.removeStatusListener(_onBlinkStatus);
    _breathe.dispose();
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final body = SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _tick,
        builder: (context, _) {
          return CustomPaint(
            painter: _PresencePainter(
              t: _breathe.value,
              eyeOpen: _eyeOpen,
              thinking: widget.state == AssistantPresenceState.thinking,
              dark: dark,
              primary: scheme.primary,
              secondary: scheme.secondary,
            ),
          );
        },
      ),
    );
    if (widget.excludeSemantics) {
      return ExcludeSemantics(child: body);
    }
    return Semantics(label: L.message041, child: body);
  }
}

class _PresencePainter extends CustomPainter {
  _PresencePainter({
    required this.t,
    required this.eyeOpen,
    required this.thinking,
    required this.dark,
    required this.primary,
    required this.secondary,
  });

  final double t;
  final double eyeOpen;
  final bool thinking;
  final bool dark;
  final Color primary;
  final Color secondary;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2;

    final breathe = math.sin(t * math.pi * 2);
    final scale = 1 + (thinking ? 0.04 : 0.025) * breathe;
    final bob = thinking ? breathe * radius * 0.05 : 0.0;

    canvas.save();
    canvas.translate(center.dx, center.dy + bob);
    canvas.scale(scale);

    final bodyPath = _cloudPath(radius, t, thinking);

    canvas.drawPath(
      bodyPath.shift(Offset(0, radius * 0.08)),
      Paint()
        ..color = (dark ? Colors.black : primary).withValues(alpha: 0.16)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.14),
    );

    final clayLight = dark
        ? Color.lerp(const Color(0xFF3A3F48), secondary, 0.12)!
        : const Color(0xFFF7F5F1);
    final clayMid = dark
        ? Color.lerp(const Color(0xFF2A3038), primary, 0.18)!
        : Color.lerp(const Color(0xFFE4E1DB), secondary, 0.08)!;
    final clayDeep = dark
        ? Color.lerp(const Color(0xFF171C24), primary, 0.22)!
        : Color.lerp(const Color(0xFFB8B4AD), primary, 0.12)!;

    canvas.drawPath(
      bodyPath,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(-radius * 0.28, -radius * 0.35),
          radius * 1.35,
          [clayLight, clayMid, clayDeep],
          const [0.0, 0.55, 1.0],
        ),
    );

    canvas.save();
    canvas.clipPath(bodyPath);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(-radius * 0.2, -radius * 0.28),
        width: radius * 0.7,
        height: radius * 0.38,
      ),
      Paint()..color = Colors.white.withValues(alpha: dark ? 0.1 : 0.22),
    );
    canvas.restore();

    _paintEyes(canvas, radius);
    canvas.restore();
  }

  Path _cloudPath(double radius, double t, bool thinking) {
    final wobble = (thinking ? 0.035 : 0.02) * math.sin(t * math.pi * 2);
    final r = radius * (0.92 + wobble);

    Path oval(Offset c, double w, double h) => Path()
      ..addOval(Rect.fromCenter(center: c, width: w, height: h));

    var path = oval(Offset(0, r * 0.18), r * 1.72, r * 1.05);
    path = Path.combine(
      PathOperation.union,
      path,
      oval(Offset(-r * 0.48, -r * 0.08), r * 0.98, r * 0.95),
    );
    path = Path.combine(
      PathOperation.union,
      path,
      oval(Offset(r * 0.42, -r * 0.12), r * 1.08, r * 1.02),
    );
    path = Path.combine(
      PathOperation.union,
      path,
      oval(Offset(0.02 * r, -r * 0.42), r * 0.92, r * 0.88),
    );
    return path;
  }

  void _paintEyes(Canvas canvas, double radius) {
    final eyePaint = Paint()
      ..color = dark ? const Color(0xFF0B0C0E) : const Color(0xFF1A1B1F);

    // Capsule eyes; lid blink = vertical scale (studio-style), not fade.
    final eyeW = radius * 0.2;
    final eyeH = radius * 0.26;
    final eyeY = -radius * 0.12;
    final eyeSpread = radius * 0.22;
    final open = eyeOpen.clamp(0.06, 1.0);

    for (final side in [-1.0, 1.0]) {
      final c = Offset(side * eyeSpread, eyeY);
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.scale(1.0, open);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: eyeW, height: eyeH),
          Radius.circular(eyeW / 2),
        ),
        eyePaint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _PresencePainter oldDelegate) =>
      oldDelegate.t != t ||
      oldDelegate.eyeOpen != eyeOpen ||
      oldDelegate.thinking != thinking ||
      oldDelegate.dark != dark ||
      oldDelegate.primary != primary ||
      oldDelegate.secondary != secondary;
}
