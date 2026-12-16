import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../localization/catalog.dart';

enum AssistantPresenceState { idle, thinking }

/// Orange clay squircle character (Grok-studio style) used as the assistant's face.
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
  static const _fidgetPx = 4.0;

  late final AnimationController _move;
  late final AnimationController _blink;
  late final Listenable _tick;
  final _rng = math.Random();

  Timer? _blinkWait;
  Timer? _fidgetWait;
  /// Extra blinks queued after the current one (1 = double, 2 = triple).
  var _blinksRemaining = 0;

  Offset _fromOffset = Offset.zero;
  Offset _toOffset = Offset.zero;
  double _fromAngle = 0;
  double _toAngle = 0;

  @override
  void initState() {
    super.initState();
    _move = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    )..addStatusListener(_onMoveStatus);
    _blink = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    )..addStatusListener(_onBlinkStatus);
    _tick = Listenable.merge([_move, _blink]);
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
      _syncMotion();
    }
  }

  void _onMoveStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || !mounted) return;
    _fromOffset = _toOffset;
    _fromAngle = _toAngle;
    _move.value = 0;
    _scheduleNextFidget();
  }

  void _onBlinkStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || !mounted) return;
    _blink.value = 0;
    if (_blinksRemaining > 0) {
      _blinksRemaining--;
      _blinkWait?.cancel();
      _blinkWait = Timer(const Duration(milliseconds: 90), () {
        if (!mounted || MediaQuery.disableAnimationsOf(context)) return;
        _blink.forward(from: 0);
      });
      return;
    }
    _scheduleNextBlink();
  }

  void _syncMotion() {
    final disable = MediaQuery.disableAnimationsOf(context) ||
        !TickerMode.valuesOf(context).enabled;
    _blinkWait?.cancel();
    _blinkWait = null;
    _fidgetWait?.cancel();
    _fidgetWait = null;
    if (disable) {
      _move.stop();
      _move.value = 0;
      _blink.stop();
      _blink.value = 0;
      _blinksRemaining = 0;
      _fromOffset = Offset.zero;
      _toOffset = Offset.zero;
      _fromAngle = 0;
      _toAngle = 0;
      return;
    }
    if (!_move.isAnimating && _fidgetWait == null) {
      _scheduleNextFidget(initial: true);
    }
    if (!_blink.isAnimating) {
      _scheduleNextBlink();
    }
  }

  void _scheduleNextFidget({bool initial = false}) {
    _fidgetWait?.cancel();
    if (!mounted ||
        MediaQuery.disableAnimationsOf(context) ||
        !TickerMode.valuesOf(context).enabled) {
      return;
    }
    // Sparse fidget so shell chrome does not compete with scroll frames on Android.
    final gapMs = initial
        ? 800 + _rng.nextInt(900)
        : 7000 + _rng.nextInt(5001);
    _fidgetWait = Timer(Duration(milliseconds: gapMs), _startFidget);
  }

  void _startFidget() {
    if (!mounted ||
        MediaQuery.disableAnimationsOf(context) ||
        !TickerMode.valuesOf(context).enabled) {
      return;
    }
    _fromOffset = _currentOffset;
    _fromAngle = _currentAngle;

    final dir = _rng.nextDouble() * math.pi * 2;
    _toOffset = Offset(math.cos(dir) * _fidgetPx, math.sin(dir) * _fidgetPx);

    if (_rng.nextDouble() < 1 / 3) {
      final deg = 4.0 + _rng.nextDouble() * 4.0; // 4°–8°
      _toAngle = (_rng.nextBool() ? 1 : -1) * deg * math.pi / 180;
    } else {
      _toAngle = 0;
    }

    _move
      ..duration = Duration(milliseconds: 420 + _rng.nextInt(181))
      ..forward(from: 0);
  }

  double get _moveT => Curves.easeInOut.transform(_move.value);

  Offset get _currentOffset => Offset.lerp(_fromOffset, _toOffset, _moveT)!;

  double get _currentAngle =>
      ui.lerpDouble(_fromAngle, _toAngle, _moveT) ?? 0;

  void _scheduleNextBlink() {
    _blinkWait?.cancel();
    if (!mounted ||
        MediaQuery.disableAnimationsOf(context) ||
        !TickerMode.valuesOf(context).enabled) {
      return;
    }
    final thinking = widget.state == AssistantPresenceState.thinking;
    // Idle 2.5–4.5s; thinking 1.5–3.0s — fewer blinks while scrolling.
    final gapMs = thinking
        ? 1500 + _rng.nextInt(1501)
        : 2500 + _rng.nextInt(2001);
    _blinkWait = Timer(Duration(milliseconds: gapMs), () {
      if (!mounted || MediaQuery.disableAnimationsOf(context)) return;
      final roll = _rng.nextDouble();
      // ~12% triple, ~40% double, else single.
      _blinksRemaining = roll < 0.12 ? 2 : (roll < 0.52 ? 1 : 0);
      _blink.forward(from: 0);
    });
  }

  /// 1 = fully open, ~0.02 = deep closed lid line.
  double get _eyeOpen {
    final v = _blink.value;
    if (v <= 0) return 1;
    // Longer closed dwell in the middle of the curve.
    if (v <= 0.35) {
      final t = Curves.easeInCubic.transform(v / 0.35);
      return 1 - t * 0.98;
    }
    if (v <= 0.55) {
      return 0.02;
    }
    final t = Curves.easeOutCubic.transform((v - 0.55) / 0.45);
    return 0.02 + t * 0.98;
  }

  @override
  void dispose() {
    _blinkWait?.cancel();
    _fidgetWait?.cancel();
    _move.removeStatusListener(_onMoveStatus);
    _blink.removeStatusListener(_onBlinkStatus);
    _move.dispose();
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final body = RepaintBoundary(
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: AnimatedBuilder(
          animation: _tick,
          builder: (context, _) {
            return CustomPaint(
              painter: _PresencePainter(
                drift: _currentOffset,
                angle: _currentAngle,
                eyeOpen: _eyeOpen,
              ),
            );
          },
        ),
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
    required this.drift,
    required this.angle,
    required this.eyeOpen,
  });

  final Offset drift;
  final double angle;
  final double eyeOpen;

  // Matte orange clay — matched to the studio squircle sample.
  static const _clayLight = Color(0xFFF6C98A);
  static const _clayMid = Color(0xFFE89A4A);
  static const _clayDeep = Color(0xFFC56E2E);
  static const _eye = Color(0xFF141414);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2;

    canvas.save();
    canvas.translate(center.dx + drift.dx, center.dy + drift.dy);
    canvas.rotate(angle);

    final bodyPath = _squirclePath(radius);

    // Soft oval cast instead of MaskFilter.blur — same depth cue, cheaper on Android.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(0, radius * 0.12),
        width: radius * 1.55,
        height: radius * 0.55,
      ),
      Paint()..color = const Color(0xFF8B4510).withValues(alpha: 0.18),
    );

    canvas.drawPath(
      bodyPath,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(-radius * 0.32, -radius * 0.38),
          radius * 1.45,
          const [_clayLight, _clayMid, _clayDeep],
          const [0.0, 0.48, 1.0],
        ),
    );

    canvas.save();
    canvas.clipPath(bodyPath);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(-radius * 0.22, -radius * 0.3),
        width: radius * 0.75,
        height: radius * 0.42,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.28),
    );
    canvas.restore();

    _paintEyes(canvas, radius);
    canvas.restore();
  }

  Path _squirclePath(double radius) {
    final side = radius * 2 * 0.9;
    final corner = side * 0.38;
    return Path()..addRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: side, height: side),
        Radius.circular(corner),
      ),
    );
  }

  void _paintEyes(Canvas canvas, double radius) {
    final eyePaint = Paint()..color = _eye;
    // Focused almond: mid spacing, open height, light tilt — alert, not vacant.
    final eyeW = radius * 0.155;
    final eyeH = radius * 0.36;
    final eyeY = -radius * 0.06;
    final eyeSpread = radius * 0.26;
    final open = eyeOpen.clamp(0.02, 1.0);
    const tilt = 0.16;

    for (final side in [-1.0, 1.0]) {
      final c = Offset(side * eyeSpread, eyeY);
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(side * tilt);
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
      oldDelegate.drift != drift ||
      oldDelegate.angle != angle ||
      oldDelegate.eyeOpen != eyeOpen;
}
