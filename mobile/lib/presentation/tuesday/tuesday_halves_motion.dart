import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/aadha_theme.dart';

/// Signature AADHA two-halves progress indicator.
/// As [progress] moves from 0.0 to 1.0, the two complementary semicircles
/// gradually draw together until they meet seamlessly.
class TuesdayHalvesProgress extends StatelessWidget {
  const TuesdayHalvesProgress({
    super.key,
    required this.progress,
    this.size = 44,
    this.semanticsLabel,
  });

  final double progress;
  final double size;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final clamped = progress.clamp(0.0, 1.0);

    return Semantics(
      label: semanticsLabel ?? '${(clamped * 100).round()}% complete',
      child: ExcludeSemantics(
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: clamped),
          duration:
              disableAnimations ? Duration.zero : AadhaTokens.slowDuration,
          curve: AadhaTokens.easeOutEditorial,
          builder: (context, value, _) {
            final gap = (1.0 - value) * (size * 0.24) + (value >= 0.99 ? 0.5 : 1.5);
            return SizedBox(
              width: size + 24,
              height: size,
              child: CustomPaint(
                painter: _HalvesPairPainter(
                  leftColor: palette.ink,
                  rightColor: value >= 0.99 ? palette.sage : palette.accent,
                  gap: gap,
                  glowOpacity: value >= 0.99 ? 0.22 : 0.0,
                  radiusFactor: 0.38,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Celebratory yet calm reveal emblem where the two complementary halves glide
/// together on unanimous consent.
class TuesdayHalvesReveal extends StatefulWidget {
  const TuesdayHalvesReveal({
    super.key,
    this.size = 68,
    this.revealed = true,
  });

  final double size;
  final bool revealed;

  @override
  State<TuesdayHalvesReveal> createState() => _TuesdayHalvesRevealState();
}

class _TuesdayHalvesRevealState extends State<TuesdayHalvesReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1.0;
    } else if (!_controller.isCompleted) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = Curves.easeOutBack.transform(_controller.value.clamp(0, 1));
          final gap = widget.revealed ? (1.0 - t) * 14.0 + 1.5 : 10.0;
          final aura = widget.revealed ? _controller.value * 0.24 : 0.0;
          return SizedBox(
            width: widget.size + 28,
            height: widget.size,
            child: CustomPaint(
              painter: _HalvesPairPainter(
                leftColor: palette.ink,
                rightColor: palette.accent,
                gap: gap,
                glowOpacity: aura,
                auraColor: palette.sage,
                radiusFactor: 0.36,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Pulsing halves emblem used while awaiting host approval or other participants.
class TuesdayHalvesPulse extends StatefulWidget {
  const TuesdayHalvesPulse({
    super.key,
    this.size = 64,
    this.rightSage = false,
  });

  final double size;
  final bool rightSage;

  @override
  State<TuesdayHalvesPulse> createState() => _TuesdayHalvesPulseState();
}

class _TuesdayHalvesPulseState extends State<TuesdayHalvesPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _controller.value = 0.5;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final wave = Curves.easeInOut.transform(_controller.value);
          return SizedBox(
            width: widget.size + 28,
            height: widget.size,
            child: CustomPaint(
              painter: _HalvesPairPainter(
                leftColor: palette.ink,
                rightColor: widget.rightSage ? palette.sage : palette.accent,
                gap: 4.5 + (1.0 - wave) * 6.5,
                glowOpacity: 0.1 + wave * 0.12,
                auraColor: palette.sage,
                radiusFactor: 0.36,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _HalvesPairPainter extends CustomPainter {
  _HalvesPairPainter({
    required this.leftColor,
    required this.rightColor,
    required this.gap,
    required this.glowOpacity,
    this.auraColor,
    required this.radiusFactor,
  });

  final Color leftColor;
  final Color rightColor;
  final double gap;
  final double glowOpacity;
  final Color? auraColor;
  final double radiusFactor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * radiusFactor;

    if (glowOpacity > 0.0) {
      canvas.drawCircle(
        center,
        radius * 1.48,
        Paint()..color = (auraColor ?? rightColor).withValues(alpha: glowOpacity),
      );
    }

    final halfGap = gap / 2;
    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(center.dx - halfGap, center.dy),
        radius: radius,
      ),
      math.pi / 2,
      math.pi,
      true,
      Paint()..color = leftColor,
    );
    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(center.dx + halfGap, center.dy),
        radius: radius,
      ),
      -math.pi / 2,
      math.pi,
      true,
      Paint()..color = rightColor,
    );
  }

  @override
  bool shouldRepaint(_HalvesPairPainter oldDelegate) {
    return oldDelegate.leftColor != leftColor ||
        oldDelegate.rightColor != rightColor ||
        oldDelegate.gap != gap ||
        oldDelegate.glowOpacity != glowOpacity ||
        oldDelegate.auraColor != auraColor;
  }
}

/// Expressive minimal architectural illustration for each Tuesday Test topic.
/// Pure Flutter [CustomPainter] matching the M1 monograph style.
class TuesdayScenarioIllustration extends StatelessWidget {
  const TuesdayScenarioIllustration({
    super.key,
    required this.topicKey,
  });

  final String topicKey;

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);
    return ExcludeSemantics(
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: palette.surfaceSubtle,
          borderRadius: BorderRadius.circular(AadhaTokens.radiusCard),
          border: Border.all(color: palette.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: AspectRatio(
          aspectRatio: 16 / 7.2,
          child: CustomPaint(
            painter: _ScenarioPainter(topicKey: topicKey, palette: palette),
          ),
        ),
      ),
    );
  }
}

class _ScenarioPainter extends CustomPainter {
  _ScenarioPainter({required this.topicKey, required this.palette});

  final String topicKey;
  final AadhaPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    const viewW = 360.0;
    const viewH = 162.0;
    canvas.save();
    canvas.scale(size.width / viewW, size.height / viewH);

    // Subtle drafting lines shared with M1 hero
    final gridPaint = Paint()
      ..color = palette.ink.withValues(alpha: 0.04)
      ..strokeWidth = 0.8;
    for (double x = 0; x <= viewW; x += 28) {
      canvas.drawLine(Offset(x, 0), Offset(x, viewH), gridPaint);
    }
    for (double y = 0; y <= viewH; y += 28) {
      canvas.drawLine(Offset(0, y), Offset(viewW, y), gridPaint);
    }

    switch (topicKey) {
      case 'dishes':
        _paintDishes(canvas);
      case 'guests':
        _paintGuests(canvas);
      case 'noise':
        _paintNoise(canvas);
      case 'chores':
        _paintChores(canvas);
      case 'money':
        _paintMoney(canvas);
      default:
        _paintGenericHalves(canvas);
    }

    canvas.restore();
  }

  void _paintDishes(Canvas canvas) {
    // Sink basin + warm lamp arc
    final counter = RRect.fromRectAndRadius(
      const Rect.fromLTWH(56, 78, 248, 56),
      const Radius.circular(10),
    );
    canvas.drawRRect(counter, Paint()..color = palette.surfaceElevated);
    canvas.drawRRect(counter, _stroke(palette.ink.withValues(alpha: 0.18), 1.4));

    // Stacked ceramic plates echoing two halves
    for (var i = 0; i < 3; i++) {
      final y = 96.0 - i * 11;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(108 + i * 3.0, y, 76 - i * 6.0, 9),
          const Radius.circular(5),
        ),
        Paint()..color = i == 2 ? palette.accent.withValues(alpha: 0.9) : palette.sage.withValues(alpha: 0.72),
      );
    }

    // Minimal curved tap silhouette
    final tapPath = Path()
      ..moveTo(234, 78)
      ..lineTo(234, 48)
      ..quadraticBezierTo(234, 30, 212, 30)
      ..quadraticBezierTo(194, 30, 194, 48);
    canvas.drawPath(tapPath, _stroke(palette.ink.withValues(alpha: 0.55), 3.0));
    canvas.drawCircle(const Offset(194, 58), 3.5, Paint()..color = palette.accent);

    // Subtle late-night clock dial
    canvas.drawCircle(const Offset(276, 46), 16, Paint()..color = palette.surfaceElevated);
    canvas.drawCircle(const Offset(276, 46), 16, _stroke(palette.ink.withValues(alpha: 0.2), 1.2));
    canvas.drawLine(const Offset(276, 46), const Offset(276, 36), _stroke(palette.ink, 1.5));
    canvas.drawLine(const Offset(276, 46), const Offset(267, 50), _stroke(palette.accent, 1.5));
  }

  void _paintGuests(Canvas canvas) {
    // Cozy sofa silhouette + warm door light
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(180, 126), radius: 92),
      math.pi,
      math.pi,
      true,
      Paint()..color = palette.accent.withValues(alpha: 0.14),
    );
    final sofaBack = RRect.fromRectAndRadius(
      const Rect.fromLTWH(82, 56, 196, 54),
      const Radius.circular(14),
    );
    canvas.drawRRect(sofaBack, Paint()..color = palette.sage.withValues(alpha: 0.65));
    canvas.drawRRect(sofaBack, _stroke(palette.ink.withValues(alpha: 0.15), 1.2));

    final sofaSeat = RRect.fromRectAndRadius(
      const Rect.fromLTWH(68, 86, 224, 38),
      const Radius.circular(12),
    );
    canvas.drawRRect(sofaSeat, Paint()..color = palette.surfaceElevated);
    canvas.drawRRect(sofaSeat, _stroke(palette.ink.withValues(alpha: 0.22), 1.3));

    // Accent cushion + overnight bag dot
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(96, 72, 42, 32), const Radius.circular(8)),
      Paint()..color = palette.accent.withValues(alpha: 0.9),
    );
    // Crescent moon
    canvas.drawCircle(const Offset(290, 38), 11, Paint()..color = palette.ink.withValues(alpha: 0.78));
    canvas.drawCircle(const Offset(295, 35), 10, Paint()..color = palette.surfaceSubtle);
  }

  void _paintNoise(Canvas canvas) {
    // Concentric sound waves colliding gently from left & right halves
    const leftOrigin = Offset(112, 82);
    const rightOrigin = Offset(248, 82);
    for (var i = 1; i <= 3; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: leftOrigin, radius: i * 18.0),
        -0.9,
        1.8,
        false,
        _stroke(palette.accent.withValues(alpha: 0.8 - i * 0.18), 2.2),
      );
      canvas.drawArc(
        Rect.fromCircle(center: rightOrigin, radius: i * 18.0),
        math.pi - 0.9,
        1.8,
        false,
        _stroke(palette.sage.withValues(alpha: 0.9 - i * 0.18), 2.2),
      );
    }
    canvas.drawCircle(leftOrigin, 12, Paint()..color = palette.accent);
    canvas.drawCircle(rightOrigin, 12, Paint()..color = palette.ink.withValues(alpha: 0.85));
    // Dividing quiet-hours hairline
    canvas.drawLine(
      const Offset(180, 26),
      const Offset(180, 136),
      _stroke(palette.ink.withValues(alpha: 0.18), 1.0),
    );
  }

  void _paintChores(Canvas canvas) {
    // Balanced calendar/rotation wheel inspired by two interlocking halves
    const center = Offset(180, 81);
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(177, 81), radius: 44),
      math.pi / 2,
      math.pi,
      true,
      Paint()..color = palette.sage.withValues(alpha: 0.65),
    );
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(183, 81), radius: 44),
      -math.pi / 2,
      math.pi,
      true,
      Paint()..color = palette.accent.withValues(alpha: 0.82),
    );
    canvas.drawCircle(center, 18, Paint()..color = palette.surfaceElevated);
    canvas.drawCircle(center, 18, _stroke(palette.ink.withValues(alpha: 0.2), 1.2));

    // Week dots flanking the wheel
    for (var i = 0; i < 3; i++) {
      canvas.drawCircle(
        Offset(82 + i * 18.0, 81),
        4,
        Paint()..color = i == 1 ? palette.ink.withValues(alpha: 0.45) : palette.ink.withValues(alpha: 0.18),
      );
      canvas.drawCircle(
        Offset(244 + i * 18.0, 81),
        4,
        Paint()..color = i == 1 ? palette.accent : palette.ink.withValues(alpha: 0.18),
      );
    }
  }

  void _paintMoney(Canvas canvas) {
    // Three ledger cards converging on a neutral handshake dot
    final cards = [
      (rect: const Rect.fromLTWH(58, 52, 92, 62), color: palette.surfaceElevated),
      (rect: const Rect.fromLTWH(210, 52, 92, 62), color: palette.sage.withValues(alpha: 0.55)),
    ];
    for (final c in cards) {
      final rrect = RRect.fromRectAndRadius(c.rect, const Radius.circular(12));
      canvas.drawRRect(rrect, Paint()..color = c.color);
      canvas.drawRRect(rrect, _stroke(palette.ink.withValues(alpha: 0.16), 1.2));
    }
    canvas.drawLine(const Offset(150, 83), const Offset(210, 83), _stroke(palette.ink.withValues(alpha: 0.28), 1.4));
    canvas.drawCircle(const Offset(180, 83), 13, Paint()..color = palette.accent);
    canvas.drawCircle(const Offset(180, 83), 5, Paint()..color = palette.accentInk);
    // Tiny ledger bar ticks
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(74, 70, 44, 6), const Radius.circular(3)),
      Paint()..color = palette.ink.withValues(alpha: 0.24),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(74, 84, 60, 6), const Radius.circular(3)),
      Paint()..color = palette.ink.withValues(alpha: 0.12),
    );
  }

  void _paintGenericHalves(Canvas canvas) {
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(174, 81), radius: 38),
      math.pi / 2,
      math.pi,
      true,
      Paint()..color = palette.ink.withValues(alpha: 0.8),
    );
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(186, 81), radius: 38),
      -math.pi / 2,
      math.pi,
      true,
      Paint()..color = palette.accent,
    );
  }

  Paint _stroke(Color color, double width) => Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round;

  @override
  bool shouldRepaint(_ScenarioPainter oldDelegate) {
    return oldDelegate.topicKey != topicKey || oldDelegate.palette != palette;
  }
}


