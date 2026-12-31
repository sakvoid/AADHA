import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/aadha_theme.dart';

enum AadhaMarkTone { brand, mono, sage }

/// Signature AADHA geometric emblem: two complementary halves coming together.
/// Represents shared space, mutual agreement, and two individuals meeting halfway.
class AadhaMark extends StatelessWidget {
  const AadhaMark({
    super.key,
    this.size = 24,
    this.gap = 2,
    this.tone = AadhaMarkTone.brand,
  });

  final double size;
  final double gap;
  final AadhaMarkTone tone;

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);
    final leftColor = palette.ink;
    final rightColor = switch (tone) {
      AadhaMarkTone.brand => palette.accent,
      AadhaMarkTone.sage => palette.sage,
      AadhaMarkTone.mono => palette.ink.withValues(alpha: 0.35),
    };

    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _AadhaMarkPainter(
            leftColor: leftColor,
            rightColor: rightColor,
            gapRatio: gap / 32.0,
            offsetPx: 0,
          ),
        ),
      ),
    );
  }
}

/// Subtle loading animation where the two complementary halves draw together
/// and breathe apart. Respects reduced-motion settings.
class AadhaLoadingMark extends StatefulWidget {
  const AadhaLoadingMark({
    super.key,
    this.label = 'Loading',
    this.size = 32,
  });

  final String label;
  final double size;

  @override
  State<AadhaLoadingMark> createState() => _AadhaLoadingMarkState();
}

class _AadhaLoadingMarkState extends State<AadhaLoadingMark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations) {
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

    return Semantics(
      label: widget.label,
      child: SizedBox(
        width: widget.size + 12,
        height: widget.size,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final curved = Curves.easeInOut.transform(_controller.value);
            final spread = (1.0 - curved) * 3.8;
            return CustomPaint(
              painter: _AadhaMarkPainter(
                leftColor: palette.ink,
                rightColor: palette.accent,
                gapRatio: 2 / 32.0,
                offsetPx: spread,
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Quiet horizontal editorial divider punctuated by a centered two-halves dot.
class AadhaHalvesRule extends StatelessWidget {
  const AadhaHalvesRule({super.key, this.width});

  final double? width;

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        child: Row(
          children: [
            Expanded(child: Container(height: 1, color: palette.border)),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: AadhaMark(size: 10, gap: 1.5, tone: AadhaMarkTone.sage),
            ),
            Expanded(child: Container(height: 1, color: palette.border)),
          ],
        ),
      ),
    );
  }
}

class _AadhaMarkPainter extends CustomPainter {
  _AadhaMarkPainter({
    required this.leftColor,
    required this.rightColor,
    required this.gapRatio,
    required this.offsetPx,
  });

  final Color leftColor;
  final Color rightColor;
  final double gapRatio;
  final double offsetPx;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.375;
    final halfGap = (size.width * gapRatio) / 2 + offsetPx;

    final leftRect = Rect.fromCircle(
      center: Offset(center.dx - halfGap, center.dy),
      radius: radius,
    );
    final rightRect = Rect.fromCircle(
      center: Offset(center.dx + halfGap, center.dy),
      radius: radius,
    );

    canvas.drawArc(
      leftRect,
      math.pi / 2,
      math.pi,
      true,
      Paint()..color = leftColor,
    );
    canvas.drawArc(
      rightRect,
      -math.pi / 2,
      math.pi,
      true,
      Paint()..color = rightColor,
    );
  }

  @override
  bool shouldRepaint(_AadhaMarkPainter oldDelegate) {
    return oldDelegate.leftColor != leftColor ||
        oldDelegate.rightColor != rightColor ||
        oldDelegate.gapRatio != gapRatio ||
        oldDelegate.offsetPx != offsetPx;
  }
}

