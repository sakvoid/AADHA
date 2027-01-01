import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_living/contracts/m3_discovery.dart';

import '../theme/aadha_theme.dart';
import 'm3_formatting.dart';

/// Small tasteful architectural motif echoing sunlight through a doorway and
/// AADHA's two complementary halves. Explicitly NOT a floor plan or photo.
class M3HomeMotif extends StatelessWidget {
  const M3HomeMotif({
    super.key,
    this.size = 54,
    this.accentTint = false,
  });

  final double size;
  final bool accentTint;

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);
    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _HomeMotifPainter(
            palette: palette,
            accentTint: accentTint,
          ),
        ),
      ),
    );
  }
}

class _HomeMotifPainter extends CustomPainter {
  _HomeMotifPainter({
    required this.palette,
    required this.accentTint,
  });

  final AadhaPalette palette;
  final bool accentTint;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bg = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, w, h),
      Radius.circular(w * 0.28),
    );
    canvas.drawRRect(
      bg,
      Paint()
        ..color = accentTint ? palette.accentTint : palette.surfaceSubtle,
    );
    canvas.drawRRect(
      bg,
      Paint()
        ..color = palette.border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    final archPath = Path()
      ..moveTo(w * 0.28, h * 0.82)
      ..lineTo(w * 0.28, h * 0.44)
      ..arcToPoint(
        Offset(w * 0.72, h * 0.44),
        radius: Radius.circular(w * 0.22),
      )
      ..lineTo(w * 0.72, h * 0.82)
      ..close();
    canvas.drawPath(
      archPath,
      Paint()..color = palette.surfaceElevated.withValues(alpha: 0.9),
    );

    final center = Offset(w * 0.5, h * 0.48);
    final r = w * 0.14;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(center.dx - 1, center.dy), radius: r),
      math.pi / 2,
      math.pi,
      true,
      Paint()..color = palette.ink.withValues(alpha: 0.82),
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset(center.dx + 1, center.dy), radius: r),
      -math.pi / 2,
      math.pi,
      true,
      Paint()..color = accentTint ? palette.accent : palette.sage,
    );

    canvas.drawLine(
      Offset(w * 0.22, h * 0.82),
      Offset(w * 0.78, h * 0.82),
      Paint()
        ..color = palette.ink.withValues(alpha: 0.22)
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_HomeMotifPainter oldDelegate) {
    return oldDelegate.palette != palette ||
        oldDelegate.accentTint != accentTint;
  }
}

/// Editorial discovery room card answering three questions in seconds:
/// monthly cost ("Each month"), move-in cash ("To move in"), and what to ask.
class M3ListingCardTile extends StatefulWidget {
  const M3ListingCardTile({
    super.key,
    required this.card,
    required this.isSaved,
    required this.onOpen,
    required this.onToggleSave,
    this.isSaving = false,
    this.isFeatured = false,
    this.selectionMode = false,
    this.isSelectedForCompare = false,
    this.onToggleCompare,
  });

  final M3ListingCard card;
  final bool isSaved;
  final bool isSaving;
  final VoidCallback onOpen;
  final VoidCallback onToggleSave;
  final bool isFeatured;
  final bool selectionMode;
  final bool isSelectedForCompare;
  final VoidCallback? onToggleCompare;

  @override
  State<M3ListingCardTile> createState() => _M3ListingCardTileState();
}

class _M3ListingCardTileState extends State<M3ListingCardTile> {
  bool _costsExpanded = false;

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);
    final card = widget.card;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final needsDetails = card.matchStatus == 'needs_details';

    final hasBreakdown =
        card.monthlyItems.isNotEmpty || card.upfrontItems.isNotEmpty;

    return Semantics(
      container: true,
      child: Material(
        color: palette.surfaceElevated,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AadhaTokens.radiusCard),
          side: BorderSide(
            color: widget.isSelectedForCompare
                ? palette.accent
                : (widget.isFeatured ? palette.borderStrong : palette.border),
            width: widget.isSelectedForCompare ? 1.8 : 1.0,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.selectionMode && widget.onToggleCompare != null
              ? widget.onToggleCompare
              : widget.onOpen,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    M3HomeMotif(size: 50, accentTint: widget.isFeatured),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${card.locality} · ${M3Formatting.formatCityWithState(card.city, card.stateCode)}'
                                .toUpperCase(),
                            style: AadhaTypography.eyebrow(
                              palette,
                              color: widget.isFeatured
                                  ? palette.accent
                                  : palette.inkSecondary,
                            ).copyWith(fontSize: 10.5),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            M3Formatting.formatRoomType(card.roomType),
                            style: AadhaTypography.displaySerif(
                              palette,
                              size: widget.isFeatured ? 24 : 21,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    if (widget.selectionMode)
                      _CompareSelectButton(
                        selected: widget.isSelectedForCompare,
                        palette: palette,
                        onTap: widget.onToggleCompare,
                      )
                    else
                      _BookmarkButton(
                        isSaved: widget.isSaved,
                        isSaving: widget.isSaving,
                        palette: palette,
                        disableAnimations: disableAnimations,
                        onTap: widget.onToggleSave,
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  M3Formatting.storySentence(card),
                  style: AadhaTypography.body(
                    palette,
                    color: palette.inkSecondary,
                  ).copyWith(fontSize: 14),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _MetaLabel(
                      text:
                          'From ${M3Formatting.formatShortDate(card.availableFrom)}',
                      palette: palette,
                    ),
                    Text('·', style: AadhaTypography.caption(palette)),
                    _MetaLabel(
                      text: M3Formatting.residentsSummary(card.residents),
                      palette: palette,
                    ),
                    Text('·', style: AadhaTypography.caption(palette)),
                    _MetaLabel(
                      text: 'By ${card.ownerAlias}',
                      palette: palette,
                    ),
                  ],
                ),
                if (needsDetails) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: palette.warningBackground,
                      borderRadius:
                          BorderRadius.circular(AadhaTokens.radiusPill),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.help_outline_rounded,
                          size: 13.5,
                          color: palette.warningInk,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          M3Strings.worthAsking,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: palette.warningInk,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: palette.border),
                      bottom: BorderSide(color: palette.border),
                    ),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final stack =
                          constraints.maxWidth < 260 || textScale > 1.45;
                      final monthlyCol = _PriceColumn(
                        label: M3Strings.eachMonth,
                        paise: card.monthlyPaise,
                        palette: palette,
                      );
                      final moveInCol = _PriceColumn(
                        label: M3Strings.toMoveIn,
                        paise: card.moveInPaise,
                        palette: palette,
                      );

                      if (stack) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            monthlyCol,
                            const SizedBox(height: 12),
                            moveInCol,
                          ],
                        );
                      }

                      return IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: monthlyCol),
                            Container(
                              width: 1,
                              margin:
                                  const EdgeInsets.symmetric(horizontal: 14),
                              color: palette.border,
                            ),
                            Expanded(child: moveInCol),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                if (hasBreakdown) ...[
                  InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () =>
                        setState(() => _costsExpanded = !_costsExpanded),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: AadhaTokens.minTouchTarget,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              _costsExpanded
                                  ? 'Hide cost breakdown'
                                  : 'See cost breakdown',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: palette.inkSecondary,
                              ),
                            ),
                          ),
                          AnimatedRotation(
                            turns: _costsExpanded ? 0.5 : 0.0,
                            duration: disableAnimations
                                ? Duration.zero
                                : AadhaTokens.standardDuration,
                            curve: AadhaTokens.easeOutEditorial,
                            child: Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 20,
                              color: palette.inkSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  AnimatedSize(
                    duration: disableAnimations
                        ? Duration.zero
                        : AadhaTokens.standardDuration,
                    curve: AadhaTokens.easeOutEditorial,
                    alignment: Alignment.topCenter,
                    child: !_costsExpanded
                        ? const SizedBox.shrink()
                        : Padding(
                            padding: const EdgeInsets.only(top: 4, bottom: 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (card.monthlyItems.isNotEmpty) ...[
                                  Text(
                                    'MONTHLY ITEMS',
                                    style: AadhaTypography.monoMeta(
                                      palette,
                                      size: 9.5,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  for (final item in card.monthlyItems)
                                    _BreakdownRow(item: item, palette: palette),
                                ],
                                if (card.upfrontItems.isNotEmpty) ...[
                                  const SizedBox(height: 10),
                                  Text(
                                    'MOVE-IN ITEMS',
                                    style: AadhaTypography.monoMeta(
                                      palette,
                                      size: 9.5,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  for (final item in card.upfrontItems)
                                    _BreakdownRow(item: item, palette: palette),
                                ],
                              ],
                            ),
                          ),
                  ),
                ],
                if (card.matchReasons.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final raw in card.matchReasons)
                        _ReasonChip(raw: raw, palette: palette),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PriceColumn extends StatelessWidget {
  const _PriceColumn({
    required this.label,
    required this.paise,
    required this.palette,
  });

  final String label;
  final int? paise;
  final AadhaPalette palette;

  @override
  Widget build(BuildContext context) {
    final formatted = M3Formatting.formatPaise(paise);
    final isUnknown = paise == null;
    return Semantics(
      label: '$label: $formatted',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label.toUpperCase(),
              style: AadhaTypography.monoMeta(palette, size: 10),
            ),
            const SizedBox(height: 4),
            Text(
              formatted,
              style: AadhaTypography.amount(
                palette,
                size: 20,
                isUnknown: isUnknown,
                color: isUnknown ? palette.warningInk : palette.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    required this.item,
    required this.palette,
  });

  final Map<String, Object?> item;
  final AadhaPalette palette;

  @override
  Widget build(BuildContext context) {
    final label = M3Formatting.formatCostKey(M3Formatting.readItemKey(item));
    final paise = M3Formatting.readItemPaise(item);
    final formatted = M3Formatting.formatPaise(paise);
    final isUnknown = paise == null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Semantics(
        label: '$label: $formatted',
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Text(
                label,
                style: AadhaTypography.caption(
                  palette,
                  color: palette.inkSecondary,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              formatted,
              style: AadhaTypography.amount(
                palette,
                size: 13.5,
                weight: FontWeight.w500,
                isUnknown: isUnknown,
                color: isUnknown ? palette.warningInk : palette.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReasonChip extends StatelessWidget {
  const _ReasonChip({required this.raw, required this.palette});

  final String raw;
  final AadhaPalette palette;

  @override
  Widget build(BuildContext context) {
    final parsed = M3Formatting.formatReason(raw);
    final bg = parsed.isAligned
        ? palette.sageTint
        : (parsed.needsDiscussion
            ? palette.accentTint
            : palette.surfaceSubtle);
    final fg = parsed.isAligned
        ? palette.sageInk
        : (parsed.needsDiscussion ? palette.warningInk : palette.inkSecondary);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AadhaTokens.radiusPill),
      ),
      child: Text(
        parsed.label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: fg,
        ),
      ),
    );
  }
}

class _MetaLabel extends StatelessWidget {
  const _MetaLabel({required this.text, required this.palette});

  final String text;
  final AadhaPalette palette;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AadhaTypography.caption(palette, color: palette.inkMuted),
    );
  }
}

class _BookmarkButton extends StatelessWidget {
  const _BookmarkButton({
    required this.isSaved,
    required this.isSaving,
    required this.palette,
    required this.disableAnimations,
    required this.onTap,
  });

  final bool isSaved;
  final bool isSaving;
  final AadhaPalette palette;
  final bool disableAnimations;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSaved,
      enabled: !isSaving,
      label: isSaving
          ? 'Updating saved room'
          : (isSaved ? 'Remove from saved rooms' : 'Save room'),
      child: InkWell(
        borderRadius: BorderRadius.circular(AadhaTokens.radiusPill),
        onTap: isSaving ? null : onTap,
        child: SizedBox(
          width: AadhaTokens.minTouchTarget,
          height: AadhaTokens.minTouchTarget,
          child: Center(
            child: AnimatedScale(
              scale: isSaved ? 1.06 : 1.0,
              duration: disableAnimations
                  ? Duration.zero
                  : AadhaTokens.fastDuration,
              curve: AadhaTokens.easeOutEditorial,
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: isSaved ? palette.accentTint : palette.surfaceSubtle,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSaved ? palette.accent : palette.border,
                  ),
                ),
                child: isSaving
                    ? Padding(
                        padding: const EdgeInsets.all(10),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            isSaved ? palette.accent : palette.inkSecondary,
                          ),
                        ),
                      )
                    : Icon(
                        isSaved
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_outline_rounded,
                        size: 19,
                        color: isSaved ? palette.accent : palette.inkSecondary,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CompareSelectButton extends StatelessWidget {
  const _CompareSelectButton({
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  final bool selected;
  final AadhaPalette palette;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: selected ? 'Selected for comparison' : 'Select to compare',
      child: InkWell(
        borderRadius: BorderRadius.circular(AadhaTokens.radiusPill),
        onTap: onTap,
        child: SizedBox(
          width: AadhaTokens.minTouchTarget,
          height: AadhaTokens.minTouchTarget,
          child: Center(
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? palette.accent : Colors.transparent,
                border: Border.all(
                  color: selected ? palette.accent : palette.borderStrong,
                  width: 1.8,
                ),
              ),
              child: selected
                  ? Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: palette.accentInk,
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
