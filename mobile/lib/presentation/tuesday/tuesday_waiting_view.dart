import 'package:flutter/material.dart';
import 'package:shared_living/contracts/tuesday_test.dart';

import '../components/aadha_primitives.dart';
import '../theme/aadha_theme.dart';
import 'tuesday_halves_motion.dart';
import 'tuesday_labels.dart';

/// Privacy-first waiting room shown before unanimous reveal.
/// Displays ONLY aggregate progress counts and the caller's own answers —
/// never reveals, previews, or implies another participant's choices.
class TuesdayWaitingView extends StatelessWidget {
  const TuesdayWaitingView({
    super.key,
    required this.state,
    required this.onAction,
  });

  final TuesdayUiState state;
  final ValueChanged<TuesdayActionEvent> onAction;

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);
    final progress = state.progress;
    final submitted = progress?.submitted ?? 0;
    final requiredSubmissions = progress?.required ?? state.participants.length;
    final consented = progress?.consented ?? 0;
    final requiredConsent =
        progress?.requiredConsent ?? state.participants.length;

    final submitRatio = requiredSubmissions > 0
        ? (submitted / requiredSubmissions).clamp(0.0, 1.0)
        : 0.0;
    final consentRatio = requiredConsent > 0
        ? (consented / requiredConsent).clamp(0.0, 1.0)
        : 0.0;

    final allSubmitted =
        requiredSubmissions > 0 && submitted >= requiredSubmissions;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AadhaTokens.pagePadding,
              12,
              AadhaTokens.pagePadding,
              24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: TuesdayHalvesPulse(size: 66, rightSage: false),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  allSubmitted
                      ? 'WAITING FOR CONSENT'
                      : 'ANSWERS STAY LOCKED',
                  style: AadhaTypography.eyebrow(
                    palette,
                    color: palette.accent,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  allSubmitted
                      ? 'Ready when everyone says yes.'
                      : 'Everyone answers separately first.',
                  style: AadhaTypography.displaySerif(palette, size: 30),
                ),
                const SizedBox(height: 10),
                Text(
                  'To keep answers honest, nothing is revealed until every captured participant submits and consents.',
                  style: AadhaTypography.body(palette),
                ),
                const SizedBox(height: 24),

                // Aggregate progress only (never discloses who chose what)
                _ProgressMeter(
                  label: 'Answers submitted',
                  count: '$submitted of $requiredSubmissions',
                  ratio: submitRatio,
                  color: palette.ink,
                  palette: palette,
                ),
                const SizedBox(height: 18),
                _ProgressMeter(
                  label: 'Consent to reveal',
                  count: '$consented of $requiredConsent',
                  ratio: consentRatio,
                  color: palette.accent,
                  palette: palette,
                ),

                if (state.participants.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  Text(
                    'IN THIS ROUND',
                    style: AadhaTypography.eyebrow(palette),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final p in state.participants)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: p.isCurrentUser
                                ? palette.sageTint
                                : palette.surfaceSubtle,
                            borderRadius: BorderRadius.circular(
                              AadhaTokens.radiusPill,
                            ),
                          ),
                          child: Text(
                            p.isCurrentUser
                                ? '${p.displayName} (You)'
                                : p.displayName,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: p.isCurrentUser
                                  ? palette.sageInk
                                  : palette.inkSecondary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],

                // Caller's own answers ONLY
                if (state.ownAnswers.isNotEmpty) ...[
                  const SizedBox(height: 26),
                  Text(
                    'YOUR PRIVATE ANSWERS',
                    style: AadhaTypography.eyebrow(palette),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      border: Border(top: BorderSide(color: palette.border)),
                    ),
                    child: Column(
                      children: [
                        for (final answer in state.ownAnswers)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(color: palette.border),
                              ),
                            ),
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                final stack = constraints.maxWidth < 290 ||
                                    MediaQuery.textScalerOf(context).scale(1) >
                                        1.4;
                                final topicText = Text(
                                  TuesdayLabels.topicTitle(answer.topicKey),
                                  style: AadhaTypography.body(
                                    palette,
                                    color: palette.inkSecondary,
                                  ),
                                );
                                final choiceText = Text(
                                  answer.choiceKey == null
                                      ? TuesdayStrings.skippedLabel
                                      : TuesdayLabels.choiceLabel(
                                          answer.choiceKey!,
                                        ),
                                  textAlign:
                                      stack ? TextAlign.left : TextAlign.right,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    fontStyle: answer.choiceKey == null
                                        ? FontStyle.italic
                                        : FontStyle.normal,
                                    color: answer.nonNegotiable
                                        ? palette.warningInk
                                        : (answer.choiceKey == null
                                            ? palette.inkMuted
                                            : palette.ink),
                                  ),
                                );
                                if (stack) {
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      topicText,
                                      const SizedBox(height: 4),
                                      choiceText,
                                    ],
                                  );
                                }
                                return Row(
                                  crossAxisAlignment: CrossAxisAlignment.baseline,
                                  textBaseline: TextBaseline.alphabetic,
                                  children: [
                                    Expanded(child: topicText),
                                    const SizedBox(width: 12),
                                    Flexible(child: choiceText),
                                  ],
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 24),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: palette.surfaceSubtle,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      'Only aggregate progress is visible here. Your own submitted answers stay private until everyone agrees to reveal.',
                      style: AadhaTypography.caption(
                        palette,
                        color: palette.inkSecondary,
                      ),
                    ),
                  ),
                ],

                if (state.feedback != null) ...[
                  const SizedBox(height: 16),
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

        AadhaActionDock(
          children: [
            AadhaButton(
              label: 'Agree to reveal',
              variant: AadhaButtonVariant.primary,
              onPressed: () => onAction(
                const TuesdayActionEvent(
                  TuesdayAction.consentToReveal,
                  consented: true,
                ),
              ),
            ),
            const SizedBox(height: 8),
            LayoutBuilder(
              builder: (context, constraints) {
                final stackActions = constraints.maxWidth < 260 ||
                    MediaQuery.textScalerOf(context).scale(1) > 1.6;
                final refreshBtn = AadhaButton(
                  label: 'Refresh',
                  variant: AadhaButtonVariant.outline,
                  onPressed: () => onAction(
                    const TuesdayActionEvent(TuesdayAction.retry),
                  ),
                );
                final declineBtn = AadhaButton(
                  label: 'Decline',
                  variant: AadhaButtonVariant.ghost,
                  onPressed: () => _confirmDecline(context, onAction),
                );
                if (stackActions) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      refreshBtn,
                      const SizedBox(height: 4),
                      declineBtn,
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: refreshBtn),
                    const SizedBox(width: 10),
                    Expanded(child: declineBtn),
                  ],
                );
              },
            ),
          ],
        ),
      ],
    );
  }

  void _confirmDecline(
    BuildContext context,
    ValueChanged<TuesdayActionEvent> onAction,
  ) {
    showAadhaBottomSheet<void>(
      context: context,
      title: 'Decline to reveal?',
      child: Builder(
        builder: (sheetContext) {
          final palette = AadhaPalette.of(sheetContext);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Saying no keeps everyone’s answers locked and closes this round as incomplete. You can start a new round later.',
                style: AadhaTypography.body(palette),
              ),
              const SizedBox(height: 20),
              AadhaButton(
                label: 'Decline and close round',
                variant: AadhaButtonVariant.secondary,
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  onAction(
                    const TuesdayActionEvent(
                      TuesdayAction.consentToReveal,
                      consented: false,
                    ),
                  );
                },
              ),
              const SizedBox(height: 6),
              AadhaButton(
                label: 'Cancel',
                variant: AadhaButtonVariant.ghost,
                onPressed: () => Navigator.of(sheetContext).pop(),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ProgressMeter extends StatelessWidget {
  const _ProgressMeter({
    required this.label,
    required this.count,
    required this.ratio,
    required this.color,
    required this.palette,
  });

  final String label;
  final String count;
  final double ratio;
  final Color color;
  final AadhaPalette palette;

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: '$label: $count',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: palette.ink,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  count,
                  style: AadhaTypography.monoMeta(
                    palette,
                    size: 12,
                    color: palette.inkSecondary,
                  ).copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(AadhaTokens.radiusPill),
              child: Container(
                height: 7,
                width: double.infinity,
                color: palette.surfaceSubtle,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: AnimatedFractionallySizedBox(
                    duration: disableAnimations
                        ? Duration.zero
                        : AadhaTokens.slowDuration,
                    curve: AadhaTokens.easeOutEditorial,
                    widthFactor: ratio,
                    child: Container(color: color),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
