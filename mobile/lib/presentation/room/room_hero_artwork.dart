import 'package:flutter/material.dart';

import '../theme/aadha_theme.dart';

/// Architectural editorial floor-plan illustration rendered with pure Flutter
/// [CustomPainter]. Used honestly when real room photographs are unavailable.
class RoomHeroArtwork extends StatefulWidget {
  const RoomHeroArtwork({
    super.key,
    required this.place,
    this.caption = 'Photos pending host upload',
    this.badgeLabel = 'FLOOR PLAN VIEW',
  });

  final String place;
  final String caption;
  final String badgeLabel;

  @override
  State<RoomHeroArtwork> createState() => _RoomHeroArtworkState();
}

class _RoomHeroArtworkState extends State<RoomHeroArtwork>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sunController;

  @override
  void initState() {
    super.initState();
    _sunController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _sunController.stop();
      _sunController.value = 0.5;
    } else if (!_sunController.isAnimating) {
      _sunController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _sunController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);
    final locality = widget.place.split(',').first.trim();
    final safeLocality = locality.isEmpty ? 'shared home' : locality;

    return Semantics(
      image: true,
      label:
          'Architectural floor plan illustration for a private room in $safeLocality. No photograph uploaded yet.',
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: palette.surfaceSubtle,
          borderRadius: BorderRadius.circular(AadhaTokens.radiusCard),
          border: Border.all(color: palette.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: AspectRatio(
          aspectRatio: 16 / 10.5,
          child: Stack(
            fit: StackFit.expand,
            children: [
              AnimatedBuilder(
                animation: _sunController,
                builder: (context, _) {
                  final pulse = 0.72 + (_sunController.value * 0.28);
                  return CustomPaint(
                    painter: _FloorPlanPainter(
                      palette: palette,
                      sunIntensity: pulse,
                    ),
                  );
                },
              ),
              Positioned(
                top: 12,
                left: 12,
                child: _ArtworkPlate(
                  label: widget.badgeLabel,
                  textColor: palette.inkSecondary,
                  palette: palette,
                ),
              ),
              Positioned(
                bottom: 10,
                left: 14,
                right: 14,
                child: Text(
                  widget.caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AadhaTypography.monoMeta(
                    palette,
                    size: 9.5,
                    color: palette.inkMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArtworkPlate extends StatelessWidget {
  const _ArtworkPlate({
    required this.label,
    required this.textColor,
    required this.palette,
  });

  final String label;
  final Color textColor;
  final AadhaPalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: palette.surfaceElevated,
        borderRadius: BorderRadius.circular(AadhaTokens.radiusPill),
        border: Border.all(color: palette.border),
      ),
      child: Text(
        label,
        style: AadhaTypography.monoMeta(palette, size: 9.5, color: textColor),
      ),
    );
  }
}

class _FloorPlanPainter extends CustomPainter {
  _FloorPlanPainter({
    required this.palette,
    required this.sunIntensity,
  });

  final AadhaPalette palette;
  final double sunIntensity;

  @override
  void paint(Canvas canvas, Size size) {
    const viewW = 400.0;
    const viewH = 262.0;
    final sx = size.width / viewW;
    final sy = size.height / viewH;

    canvas.save();
    canvas.scale(sx, sy);

    // Subtle architectural drafting grid
    final gridPaint = Paint()
      ..color = palette.ink.withValues(alpha: 0.045)
      ..strokeWidth = 0.8;
    for (double x = 0; x <= viewW; x += 24) {
      canvas.drawLine(Offset(x, 0), Offset(x, viewH), gridPaint);
    }
    for (double y = 0; y <= viewH; y += 24) {
      canvas.drawLine(Offset(0, y), Offset(viewW, y), gridPaint);
    }

    // Soft diagonal morning sunlight beam
    final beamPath = Path()
      ..moveTo(242, 32)
      ..lineTo(346, 32)
      ..lineTo(372, 226)
      ..lineTo(154, 226)
      ..close();
    final beamPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          palette.accent.withValues(alpha: 0.16 * sunIntensity),
          palette.accent.withValues(alpha: 0.04 * sunIntensity),
          palette.accent.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.65, 1.0],
      ).createShader(const Rect.fromLTWH(154, 32, 218, 194));
    canvas.drawPath(beamPath, beamPaint);

    // Outer room walls
    final roomRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(44, 32, 312, 194),
      const Radius.circular(4),
    );
    canvas.drawRRect(
      roomRect,
      Paint()..color = palette.surfaceElevated.withValues(alpha: 0.72),
    );
    canvas.drawRRect(
      roomRect,
      Paint()
        ..color = palette.ink.withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Accent window opening
    canvas.drawLine(
      const Offset(242, 32),
      const Offset(340, 32),
      Paint()
        ..color = palette.accent
        ..strokeWidth = 3.5,
    );
    _drawDashedLine(
      canvas,
      const Offset(242, 26),
      const Offset(340, 26),
      Paint()
        ..color = palette.ink.withValues(alpha: 0.28)
        ..strokeWidth = 0.8,
    );

    // Partition wall dividing private room and shared space
    canvas.drawLine(
      const Offset(196, 32),
      const Offset(196, 132),
      Paint()
        ..color = palette.ink.withValues(alpha: 0.2)
        ..strokeWidth = 1.5,
    );
    // Door leaf + swing arc
    canvas.drawLine(
      const Offset(196, 132),
      const Offset(232, 132),
      Paint()
        ..color = palette.ink.withValues(alpha: 0.45)
        ..strokeWidth = 1.6,
    );
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(196, 132), radius: 36),
      0,
      1.5708,
      false,
      Paint()
        ..color = palette.ink.withValues(alpha: 0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // Private bed silhouette
    final bedRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(64, 54, 102, 136),
      const Radius.circular(8),
    );
    canvas.drawRRect(bedRect, Paint()..color = palette.surfaceSubtle);
    canvas.drawRRect(
      bedRect,
      Paint()
        ..color = palette.ink.withValues(alpha: 0.18)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );

    // Pillows
    for (final left in const [74.0, 118.0]) {
      final pillow = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, 63, 38, 20),
        const Radius.circular(5),
      );
      canvas.drawRRect(pillow, Paint()..color = palette.surfaceElevated);
      canvas.drawRRect(
        pillow,
        Paint()
          ..color = palette.ink.withValues(alpha: 0.16)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9,
      );
    }

    // Burnt orange throw blanket (signature accent)
    final blanket = RRect.fromRectAndRadius(
      const Rect.fromLTWH(64, 132, 102, 58),
      const Radius.circular(6),
    );
    canvas.drawRRect(
      blanket,
      Paint()..color = palette.accent.withValues(alpha: 0.88),
    );
    canvas.drawLine(
      const Offset(64, 146),
      const Offset(166, 146),
      Paint()
        ..color = palette.accentInk.withValues(alpha: 0.35)
        ..strokeWidth = 1,
    );

    // Signature two-complementary-halves rug in shared living area
    const rugCenter = Offset(274, 152);
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(272, 152), radius: 42),
      1.5708,
      3.1416,
      true,
      Paint()..color = palette.sage.withValues(alpha: 0.58),
    );
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(276, 152), radius: 42),
      -1.5708,
      3.1416,
      true,
      Paint()..color = palette.ink.withValues(alpha: 0.09),
    );
    canvas.drawCircle(
      rugCenter,
      14,
      Paint()..color = palette.surfaceElevated,
    );
    canvas.drawCircle(
      rugCenter,
      14,
      Paint()
        ..color = palette.ink.withValues(alpha: 0.14)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    // Study desk under window
    final desk = RRect.fromRectAndRadius(
      const Rect.fromLTWH(236, 44, 98, 32),
      const Radius.circular(4),
    );
    canvas.drawRRect(desk, Paint()..color = palette.surfaceElevated);
    canvas.drawRRect(
      desk,
      Paint()
        ..color = palette.ink.withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );
    // Desk lamp accent dot
    canvas.drawCircle(
      const Offset(318, 59),
      5,
      Paint()..color = palette.accent.withValues(alpha: 0.85),
    );
    // Desk chair
    canvas.drawCircle(
      const Offset(282, 90),
      11,
      Paint()..color = palette.surfaceSubtle,
    );
    canvas.drawCircle(
      const Offset(282, 90),
      11,
      Paint()
        ..color = palette.ink.withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    // Sage balcony plant
    canvas.drawCircle(
      const Offset(334, 198),
      13,
      Paint()..color = palette.sage.withValues(alpha: 0.82),
    );
    canvas.drawCircle(
      const Offset(328, 193),
      7,
      Paint()..color = palette.sage,
    );
    canvas.drawCircle(
      const Offset(340, 202),
      6,
      Paint()..color = palette.sageInk.withValues(alpha: 0.22),
    );

    // Architectural dimension line ticks
    final tickPaint = Paint()
      ..color = palette.ink.withValues(alpha: 0.25)
      ..strokeWidth = 0.8;
    canvas.drawLine(const Offset(44, 240), const Offset(196, 240), tickPaint);
    canvas.drawLine(const Offset(44, 236), const Offset(44, 244), tickPaint);
    canvas.drawLine(const Offset(196, 236), const Offset(196, 244), tickPaint);

    _drawLabel(canvas, 'PRIVATE', const Offset(120, 246));
    _drawLabel(canvas, 'SHARED AREA', const Offset(276, 246));

    canvas.restore();
  }

  void _drawDashedLine(Canvas canvas, Offset start, Offset end, Paint paint) {
    const dash = 3.0;
    const gap = 3.0;
    double x = start.dx;
    while (x < end.dx) {
      final next = (x + dash).clamp(start.dx, end.dx);
      canvas.drawLine(Offset(x, start.dy), Offset(next, end.dy), paint);
      x += dash + gap;
    }
  }

  void _drawLabel(Canvas canvas, String text, Offset centerTop) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: palette.ink.withValues(alpha: 0.44),
          fontSize: 8,
          letterSpacing: 0.8,
          fontWeight: FontWeight.w500,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      Offset(centerTop.dx - painter.width / 2, centerTop.dy),
    );
  }

  @override
  bool shouldRepaint(_FloorPlanPainter oldDelegate) {
    return oldDelegate.palette != palette ||
        oldDelegate.sunIntensity != sunIntensity;
  }
}

