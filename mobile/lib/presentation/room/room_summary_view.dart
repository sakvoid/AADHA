import 'package:flutter/material.dart';
import 'package:shared_living/contracts/room_ui.dart';

import '../components/aadha_primitives.dart';
import '../theme/aadha_theme.dart';
import 'room_hero_artwork.dart';

/// M1 room summary screen: editorial floor-plan hero, dual INR totals,
/// expandable quick cost preview, household note, and sticky actions.
class RoomSummaryView extends StatefulWidget {
  const RoomSummaryView({
    super.key,
    required this.state,
    required this.onAction,
  });

  final RoomUi state;
  final ValueChanged<RoomAction> onAction;

  @override
  State<RoomSummaryView> createState() => _RoomSummaryViewState();
}

class _RoomSummaryViewState extends State<RoomSummaryView> {
  bool _previewExpanded = false;

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);
    final state = widget.state;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final moveInUnknown = state.moveIn == null;
    final textScale = MediaQuery.textScalerOf(context).scale(1);

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AadhaTokens.pagePadding,
              8,
              AadhaTokens.pagePadding,
              24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RoomHeroArtwork(place: state.place),
                const SizedBox(height: 22),

                // Eyebrow locality
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: palette.accent,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        state.place.toUpperCase(),
                        style: AadhaTypography.eyebrow(
                          palette,
                          color: palette.inkSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Editorial headline
                Text(
                  state.roomType,
                  style: AadhaTypography.displaySerif(palette, size: 31),
                ),
                const SizedBox(height: 10),

                // Household indicator with overlapping two-halves dots
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _OccupantDots(palette: palette),
                    Text(
                      state.residents,
                      style: AadhaTypography.body(
                        palette,
                        color: palette.ink,
                        weight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '·',
                      style: AadhaTypography.body(
                        palette,
                        color: palette.inkMuted,
                      ),
                    ),
                    Text(
                      '1 room open',
                      style: AadhaTypography.body(
                        palette,
                        color: palette.inkMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Dual cost comparison — generous space, stacks cleanly at narrow widths or large text
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: palette.border),
                      bottom: BorderSide(color: palette.border),
                    ),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final stackVertically =
                          constraints.maxWidth < 300 || textScale > 1.45;

                      final monthlyUnknown = state.monthly == null;
                      final monthlyBlock = _CostHeadlineBlock(
                        label: 'MONTHLY TOTAL',
                        amount: state.monthly,
                        semanticsLabel: 'Monthly total',
                        footnote: monthlyUnknown
                            ? 'Confirm with resident'
                            : 'Per person, all bills',
                        footnoteColor: monthlyUnknown
                            ? palette.warningInk
                            : palette.inkMuted,
                        palette: palette,
                      );

                      final moveInBlock = _CostHeadlineBlock(
                        label: 'CASH TO MOVE IN',
                        amount: state.moveIn,
                        semanticsLabel: 'Cash to move in',
                        footnote: moveInUnknown
                            ? 'Deposit pending'
                            : 'Includes 1st month',
                        footnoteColor: moveInUnknown
                            ? palette.warningInk
                            : palette.inkMuted,
                        palette: palette,
                      );

                      if (stackVertically) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            monthlyBlock,
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              child: Divider(height: 1, color: palette.border),
                            ),
                            moveInBlock,
                          ],
                        );
                      }

                      return IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: monthlyBlock),
                            Container(
                              width: 1,
                              margin: const EdgeInsets.symmetric(horizontal: 18),
                              color: palette.border,
                            ),
                            Expanded(child: moveInBlock),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),

                // Quick expandable breakdown disclosure
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () =>
                      setState(() => _previewExpanded = !_previewExpanded),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: AadhaTokens.minTouchTarget,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Quick cost breakdown',
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: -0.15,
                                    color: palette.ink,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${state.monthlyItems.length} monthly · ${state.upfrontItems.length} move-in items',
                                  style: AadhaTypography.caption(palette),
                                ),
                              ],
                            ),
                          ),
                          AnimatedRotation(
                            turns: _previewExpanded ? 0.5 : 0.0,
                            duration: disableAnimations
                                ? Duration.zero
                                : AadhaTokens.standardDuration,
                            curve: AadhaTokens.easeOutEditorial,
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: palette.surfaceSubtle,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 20,
                                color: palette.inkSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                AnimatedSize(
                  duration: disableAnimations
                      ? Duration.zero
                      : AadhaTokens.standardDuration,
                  curve: AadhaTokens.easeOutEditorial,
                  alignment: Alignment.topCenter,
                  child: !_previewExpanded
                      ? const SizedBox.shrink()
                      : Padding(
                          padding: const EdgeInsets.only(top: 6, bottom: 8),
                          child: Column(
                            children: [
                              for (final item in state.monthlyItems)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Semantics(
                                    label:
                                        '${item.label}: ${item.amount ?? 'Ask resident'}',
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.baseline,
                                      textBaseline: TextBaseline.alphabetic,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            item.label,
                                            style: AadhaTypography.body(
                                              palette,
                                              color: palette.inkSecondary,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Text(
                                          item.amount ?? 'Ask resident',
                                          style: AadhaTypography.amount(
                                            palette,
                                            size: 14.5,
                                            weight: FontWeight.w500,
                                            isUnknown: item.amount == null,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 4),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: palette.sageTint,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.verified_user_outlined,
                                      size: 15,
                                      color: palette.sageInk,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'Unknown charges stay labelled “Ask resident” — never zero.',
                                        style: AadhaTypography.caption(
                                          palette,
                                          color: palette.sageInk,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                ),

                const SizedBox(height: 16),

                // Quiet household note
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: palette.surfaceSubtle,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Icon(
                          Icons.people_outline_rounded,
                          size: 17,
                          color: palette.inkSecondary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Two individuals, one shared pace',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: palette.ink,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              state.canInvite
                                  ? 'As host, review the cost sheet before sharing a private 48-hour invite.'
                                  : 'Review every monthly and one-time figure before asking about a visit.',
                              style: AadhaTypography.caption(
                                palette,
                                color: palette.inkSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                if (state.feedback != null) ...[
                  const SizedBox(height: 14),
                  Text(
                    state.feedback!,
                    style: AadhaTypography.caption(
                      palette,
                      color: palette.inkSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),

        // Sticky action dock
        AadhaActionDock(
          children: [
            AadhaButton(
              label: 'See costs',
              trailingIcon: Icons.arrow_forward_rounded,
              variant: AadhaButtonVariant.primary,
              onPressed: () => widget.onAction(RoomAction.openCosts),
            ),
            const SizedBox(height: 12),
            AadhaButton(
              label: 'Try the Tuesday Test',
              variant: AadhaButtonVariant.outline,
              onPressed: () => widget.onAction(RoomAction.openTuesday),
            ),
            if (state.canInvite) ...[
              const SizedBox(height: 10),
              AadhaButton(
                label: 'Invite a flatmate',
                variant: AadhaButtonVariant.outline,
                onPressed: () => widget.onAction(RoomAction.reviewInvite),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _CostHeadlineBlock extends StatelessWidget {
  const _CostHeadlineBlock({
    required this.label,
    required this.amount,
    required this.semanticsLabel,
    required this.footnote,
    required this.footnoteColor,
    required this.palette,
  });

  final String label;
  final String? amount;
  final String semanticsLabel;
  final String footnote;
  final Color footnoteColor;
  final AadhaPalette palette;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AadhaTypography.monoMeta(palette, size: 10.5),
        ),
        const SizedBox(height: 6),
        AadhaAnimatedAmount(
          amount: amount,
          semanticsLabel: semanticsLabel,
          fontSize: 24,
        ),
        const SizedBox(height: 4),
        Text(
          footnote,
          style: AadhaTypography.caption(palette, color: footnoteColor),
        ),
      ],
    );
  }
}

class _OccupantDots extends StatelessWidget {
  const _OccupantDots({required this.palette});

  final AadhaPalette palette;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: 48,
        height: 20,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              child: _dot(palette.ink, palette.background, false),
            ),
            Positioned(
              left: 14,
              child: _dot(palette.sage, palette.background, false),
            ),
            Positioned(
              left: 28,
              child: _dot(palette.accentTint, palette.accent, true),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dot(Color fill, Color border, bool thinAccent) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        border: Border.all(
          color: border,
          width: thinAccent ? 1.2 : 2,
        ),
      ),
    );
  }
}
