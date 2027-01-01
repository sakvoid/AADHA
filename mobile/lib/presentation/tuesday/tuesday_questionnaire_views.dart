import 'package:flutter/material.dart';
import 'package:shared_living/contracts/tuesday_test.dart';

import '../components/aadha_primitives.dart';
import '../theme/aadha_theme.dart';
import 'tuesday_halves_motion.dart';
import 'tuesday_labels.dart';

/// One immersive everyday scenario per screen with approaching two-halves
/// progress, expressive illustration, swipe + button navigation, and clear
/// distinction between skipping a topic and marking a firm boundary.
class TuesdayAnsweringView extends StatefulWidget {
  const TuesdayAnsweringView({
    super.key,
    required this.questions,
    required this.drafts,
    required this.currentIndex,
    required this.onChangeIndex,
    required this.onUpdateAnswer,
    required this.onOpenReview,
    required this.onSubmit,
    this.feedback,
  });

  final List<TuesdayQuestion> questions;
  final Map<String, TuesdayAnswer> drafts;
  final int currentIndex;
  final ValueChanged<int> onChangeIndex;
  final ValueChanged<TuesdayAnswer> onUpdateAnswer;
  final VoidCallback onOpenReview;
  final VoidCallback onSubmit;
  final String? feedback;

  @override
  State<TuesdayAnsweringView> createState() => _TuesdayAnsweringViewState();
}

class _TuesdayAnsweringViewState extends State<TuesdayAnsweringView> {
  final TextEditingController _lastTimeController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  bool _detailsExpanded = false;
  String? _syncedTopicKey;

  @override
  void dispose() {
    _lastTimeController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _syncControllersFor(TuesdayQuestion question) {
    if (_syncedTopicKey == question.topicKey) return;
    _syncedTopicKey = question.topicKey;
    final draft = widget.drafts[question.topicKey];
    _lastTimeController.text = draft?.lastTime ?? '';
    _noteController.text = draft?.note ?? '';
    _detailsExpanded = (draft?.lastTime?.isNotEmpty ?? false) ||
        (draft?.note?.isNotEmpty ?? false) ||
        draft?.acceptance != null;
  }

  TuesdayAnswer _currentAnswer(TuesdayQuestion q) {
    return widget.drafts[q.topicKey] ?? TuesdayAnswer(topicKey: q.topicKey);
  }

  void _emitPatch(
    TuesdayQuestion q, {
    String? choiceKey,
    bool clearChoice = false,
    String? lastTime,
    AnswerAcceptance? acceptance,
    bool clearAcceptance = false,
    String? note,
    bool? nonNegotiable,
  }) {
    final prev = _currentAnswer(q);
    final updated = TuesdayAnswer(
      topicKey: q.topicKey,
      choiceKey: clearChoice ? null : (choiceKey ?? prev.choiceKey),
      lastTime: lastTime ?? prev.lastTime,
      acceptance: clearAcceptance ? null : (acceptance ?? prev.acceptance),
      note: note ?? prev.note,
      nonNegotiable: nonNegotiable ?? prev.nonNegotiable,
    );
    widget.onUpdateAnswer(updated);
  }

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    if (widget.questions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'No scenarios are available for this round yet.',
            textAlign: TextAlign.center,
            style: AadhaTypography.body(palette),
          ),
        ),
      );
    }

    final safeIndex = widget.currentIndex.clamp(0, widget.questions.length - 1);
    final question = widget.questions[safeIndex];
    _syncControllersFor(question);

    final answer = _currentAnswer(question);
    final isSkipped = answer.choiceKey == null;
    final isLast = safeIndex == widget.questions.length - 1;
    final progress = (safeIndex + 1) / widget.questions.length;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragEnd: (details) {
        final velocity = details.primaryVelocity ?? 0;
        if (velocity < -260 && !isLast) {
          widget.onChangeIndex(safeIndex + 1);
        } else if (velocity > 260 && safeIndex > 0) {
          widget.onChangeIndex(safeIndex - 1);
        }
      },
      child: Column(
        children: [
          // Progress bar header with approaching two halves
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AadhaTokens.pagePadding,
              2,
              AadhaTokens.pagePadding,
              8,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${safeIndex + 1} OF ${widget.questions.length} · ${TuesdayLabels.topicShort(question.topicKey).toUpperCase()}',
                        style: AadhaTypography.eyebrow(
                          palette,
                          color: palette.inkSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius:
                            BorderRadius.circular(AadhaTokens.radiusPill),
                        child: Container(
                          height: 4,
                          color: palette.surfaceSubtle,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: AnimatedFractionallySizedBox(
                              duration: disableAnimations
                                  ? Duration.zero
                                  : AadhaTokens.slowDuration,
                              curve: AadhaTokens.easeOutEditorial,
                              widthFactor: progress,
                              child: Container(color: palette.accent),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                TuesdayHalvesProgress(
                  progress: progress,
                  size: 32,
                  semanticsLabel:
                      'Scenario ${safeIndex + 1} of ${widget.questions.length}',
                ),
              ],
            ),
          ),

          Expanded(
            child: AnimatedSwitcher(
              duration: disableAnimations
                  ? Duration.zero
                  : AadhaTokens.standardDuration,
              switchInCurve: AadhaTokens.easeOutEditorial,
              transitionBuilder: (child, anim) {
                if (disableAnimations) return child;
                return FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.04, 0),
                      end: Offset.zero,
                    ).animate(anim),
                    child: child,
                  ),
                );
              },
              child: SingleChildScrollView(
                key: ValueKey(question.topicKey),
                padding: const EdgeInsets.fromLTRB(
                  AadhaTokens.pagePadding,
                  8,
                  AadhaTokens.pagePadding,
                  24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TuesdayScenarioIllustration(topicKey: question.topicKey),
                    const SizedBox(height: 20),

                    Text(
                      TuesdayLabels.topicTitle(question.topicKey),
                      style: AadhaTypography.eyebrow(
                        palette,
                        color: palette.accent,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      question.prompt,
                      style: AadhaTypography.displaySerif(palette, size: 28),
                    ),
                    const SizedBox(height: 20),

                    // Interactive choice options preserving original choiceKey
                    for (final choiceKey in question.choices) ...[
                      _ChoiceTile(
                        choiceKey: choiceKey,
                        selected: answer.choiceKey == choiceKey,
                        palette: palette,
                        disableAnimations: disableAnimations,
                        onTap: () => _emitPatch(question, choiceKey: choiceKey),
                      ),
                      const SizedBox(height: 10),
                    ],

                    const SizedBox(height: 6),

                    // Distinct skip option (never conflated with firm boundary)
                    _SkipToggleRow(
                      skipped: isSkipped,
                      palette: palette,
                      onTap: () => _emitPatch(
                        question,
                        clearChoice: true,
                        clearAcceptance: true,
                        nonNegotiable: false,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Distinct firm boundary toggle
                    _BoundaryToggleRow(
                      enabled: answer.nonNegotiable,
                      disabled: isSkipped,
                      palette: palette,
                      onChanged: isSkipped
                          ? null
                          : (val) => _emitPatch(question, nonNegotiable: val),
                    ),
                    const SizedBox(height: 14),

                    // Lightweight optional context disclosure
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => setState(
                        () => _detailsExpanded = !_detailsExpanded,
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: AadhaTokens.minTouchTarget,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Add nuance (optional)',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: palette.inkSecondary,
                                ),
                              ),
                            ),
                            AnimatedRotation(
                              turns: _detailsExpanded ? 0.5 : 0.0,
                              duration: disableAnimations
                                  ? Duration.zero
                                  : AadhaTokens.standardDuration,
                              child: Icon(
                                Icons.keyboard_arrow_down_rounded,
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
                      child: !_detailsExpanded
                          ? const SizedBox.shrink()
                          : Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'WHAT I CAN ACCEPT',
                                    style: AadhaTypography.eyebrow(palette),
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      for (final acc in AnswerAcceptance.values)
                                        _AcceptanceChip(
                                          label: TuesdayLabels.acceptanceLabel(
                                            acc,
                                          ),
                                          selected: answer.acceptance == acc,
                                          palette: palette,
                                          onTap: () => _emitPatch(
                                            question,
                                            acceptance:
                                                answer.acceptance == acc
                                                    ? null
                                                    : acc,
                                            clearAcceptance:
                                                answer.acceptance == acc,
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  AadhaTextField(
                                    label: 'What I did last time',
                                    hintText: 'e.g. Cleared it the next morning',
                                    controller: _lastTimeController,
                                    onChanged: (v) => _emitPatch(
                                      question,
                                      lastTime:
                                          v.trim().isEmpty ? null : v.trim(),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  AadhaTextField(
                                    label: 'Short note',
                                    hintText: 'Context for your future flatmates',
                                    controller: _noteController,
                                    maxLines: 2,
                                    onChanged: (v) => _emitPatch(
                                      question,
                                      note: v.trim().isEmpty ? null : v.trim(),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                    ),

                    if (widget.feedback != null) ...[
                      const SizedBox(height: 14),
                      Text(
                        widget.feedback!,
                        style: AadhaTypography.caption(
                          palette,
                          color: palette.warningInk,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),

          // Thumb-friendly navigation dock with button alternatives to swipe
          AadhaActionDock(
            children: [
              Row(
                children: [
                  if (safeIndex > 0) ...[
                    Expanded(
                      flex: 2,
                      child: AadhaButton(
                        label: 'Previous',
                        variant: AadhaButtonVariant.outline,
                        onPressed: () => widget.onChangeIndex(safeIndex - 1),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    flex: 3,
                    child: AadhaButton(
                      label: isLast ? 'Review answers' : 'Next',
                      trailingIcon: isLast
                          ? Icons.checklist_rounded
                          : Icons.arrow_forward_rounded,
                      variant: AadhaButtonVariant.primary,
                      onPressed: isLast
                          ? widget.onOpenReview
                          : () => widget.onChangeIndex(safeIndex + 1),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Private answer review screen clearly separating submission from consent to reveal.
class TuesdayReviewView extends StatelessWidget {
  const TuesdayReviewView({
    super.key,
    required this.state,
    required this.drafts,
    required this.onJumpToQuestion,
    required this.onAction,
  });

  final TuesdayUiState state;
  final Map<String, TuesdayAnswer> drafts;
  final ValueChanged<int> onJumpToQuestion;
  final ValueChanged<TuesdayActionEvent> onAction;

  List<TuesdayAnswer> _collectOrderedAnswers() {
    return [
      for (final q in state.questions)
        drafts[q.topicKey] ?? TuesdayAnswer(topicKey: q.topicKey),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);
    final ordered = _collectOrderedAnswers();
    final skippedCount = ordered.where((a) => a.choiceKey == null).length;
    final boundaryCount = ordered.where((a) => a.nonNegotiable).length;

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
                Text(
                  'PRIVATE CHECK',
                  style: AadhaTypography.eyebrow(palette, color: palette.accent),
                ),
                const SizedBox(height: 6),
                Text(
                  'Only you can see this right now.',
                  style: AadhaTypography.displaySerif(palette, size: 30),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tap any topic to revisit your answer. Submitting locks your answers privately; revealing requires separate consent from everyone.',
                  style: AadhaTypography.body(palette),
                ),
                const SizedBox(height: 16),

                // Honest summary counters
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _MiniTag(
                      label:
                          '${ordered.length - skippedCount}/${ordered.length} answered',
                      bg: palette.sageTint,
                      fg: palette.sageInk,
                    ),
                    if (skippedCount > 0)
                      _MiniTag(
                        label: '$skippedCount skipped',
                        bg: palette.surfaceSubtle,
                        fg: palette.inkSecondary,
                      ),
                    if (boundaryCount > 0)
                      _MiniTag(
                        label: '$boundaryCount firm ${boundaryCount == 1 ? 'boundary' : 'boundaries'}',
                        bg: palette.warningBackground,
                        fg: palette.warningInk,
                      ),
                  ],
                ),
                const SizedBox(height: 20),

                for (var i = 0; i < state.questions.length; i++) ...[
                  _ReviewRow(
                    question: state.questions[i],
                    answer: ordered[i],
                    palette: palette,
                    onTap: () => onJumpToQuestion(i),
                  ),
                  if (i < state.questions.length - 1)
                    Divider(height: 1, color: palette.border),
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
                const SizedBox(height: 20),
                Center(
                  child: AadhaButton(
                    label: 'Withdraw from round',
                    variant: AadhaButtonVariant.ghost,
                    fullWidth: false,
                    onPressed: () => _confirmWithdraw(context, onAction),
                  ),
                ),
              ],
            ),
          ),
        ),

        AadhaActionDock(
          children: [
            AadhaButton(
              label: 'Submit privately',
              variant: AadhaButtonVariant.secondary,
              onPressed: () => onAction(
                TuesdayActionEvent(
                  TuesdayAction.submitAnswers,
                  answers: ordered,
                ),
              ),
            ),
            const SizedBox(height: 8),
            AadhaButton(
              label: 'Agree to reveal when ready',
              variant: AadhaButtonVariant.primary,
              onPressed: () => onAction(
                const TuesdayActionEvent(
                  TuesdayAction.consentToReveal,
                  consented: true,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

void _confirmWithdraw(
  BuildContext context,
  ValueChanged<TuesdayActionEvent> onAction,
) {
  showAadhaBottomSheet<void>(
    context: context,
    title: 'Withdraw from this round?',
    child: Builder(
      builder: (sheetContext) {
        final palette = AadhaPalette.of(sheetContext);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Declining or withdrawing closes this round as incomplete. Your private answers will stay hidden and never be revealed.',
              style: AadhaTypography.body(palette),
            ),
            const SizedBox(height: 20),
            AadhaButton(
              label: 'Yes, close round privately',
              variant: AadhaButtonVariant.secondary,
              onPressed: () {
                Navigator.of(sheetContext).pop();
                onAction(const TuesdayActionEvent(TuesdayAction.withdraw));
              },
            ),
            const SizedBox(height: 6),
            AadhaButton(
              label: 'Keep my answers',
              variant: AadhaButtonVariant.ghost,
              onPressed: () => Navigator.of(sheetContext).pop(),
            ),
          ],
        );
      },
    ),
  );
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.choiceKey,
    required this.selected,
    required this.palette,
    required this.disableAnimations,
    required this.onTap,
  });

  final String choiceKey;
  final bool selected;
  final AadhaPalette palette;
  final bool disableAnimations;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = TuesdayLabels.choiceLabel(choiceKey);
    final micro = TuesdayLabels.choiceMicrocopy(choiceKey);

    return Semantics(
      button: true,
      selected: selected,
      label: micro == null ? label : '$label. $micro',
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: AnimatedContainer(
          duration:
              disableAnimations ? Duration.zero : AadhaTokens.fastDuration,
          curve: AadhaTokens.easeOutEditorial,
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 58),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: selected ? palette.accentTint : palette.surfaceElevated,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? palette.accent : palette.border,
              width: selected ? 1.6 : 1.0,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.2,
                        color: palette.ink,
                      ),
                    ),
                    if (micro != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        micro,
                        style: AadhaTypography.caption(
                          palette,
                          color: selected
                              ? palette.inkSecondary
                              : palette.inkMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              AnimatedContainer(
                duration:
                    disableAnimations ? Duration.zero : AadhaTokens.fastDuration,
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? palette.accent : Colors.transparent,
                  border: Border.all(
                    color: selected ? palette.accent : palette.borderStrong,
                    width: 1.6,
                  ),
                ),
                child: selected
                    ? Icon(
                        Icons.check_rounded,
                        size: 14,
                        color: palette.accentInk,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkipToggleRow extends StatelessWidget {
  const _SkipToggleRow({
    required this.skipped,
    required this.palette,
    required this.onTap,
  });

  final bool skipped;
  final AadhaPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: skipped,
      label: 'Skip this question. It stays open for discussion.',
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          constraints:
              const BoxConstraints(minHeight: AadhaTokens.minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: skipped ? palette.surfaceSubtle : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: skipped ? palette.borderStrong : palette.border,
            ),
          ),
          child: Row(
            children: [
              Icon(
                skipped
                    ? Icons.radio_button_checked_rounded
                    : Icons.help_outline_rounded,
                size: 18,
                color: skipped ? palette.ink : palette.inkMuted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  skipped
                      ? 'Skipped — will stay open after reveal'
                      : 'Skip for now (leave open)',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: skipped ? palette.ink : palette.inkSecondary,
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

class _BoundaryToggleRow extends StatelessWidget {
  const _BoundaryToggleRow({
    required this.enabled,
    required this.disabled,
    required this.palette,
    required this.onChanged,
  });

  final bool enabled;
  final bool disabled;
  final AadhaPalette palette;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final handler = onChanged;
    return Semantics(
      toggled: enabled,
      enabled: !disabled,
      label: '${TuesdayStrings.firmBoundaryLabel}. Mark as non-negotiable for you.',
      child: Opacity(
        opacity: disabled ? 0.45 : 1.0,
        child: Material(
          color: enabled ? palette.warningBackground : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: enabled ? palette.accent : palette.border,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: (disabled || handler == null) ? null : () => handler(!enabled),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
              child: Row(
                children: [
                  Icon(
                    Icons.shield_outlined,
                    size: 18,
                    color: enabled ? palette.warningInk : palette.inkMuted,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          TuesdayStrings.firmBoundaryLabel,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: enabled ? palette.warningInk : palette.ink,
                          ),
                        ),
                        Text(
                          'Mark as non-negotiable for you.',
                          style: AadhaTypography.caption(
                            palette,
                            color: enabled
                                ? palette.warningInk
                                : palette.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ExcludeSemantics(
                    child: Switch.adaptive(
                      value: enabled,
                      activeTrackColor: palette.accent,
                      onChanged: disabled ? null : handler,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AcceptanceChip extends StatelessWidget {
  const _AcceptanceChip({
    required this.label,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final AadhaPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: BorderRadius.circular(AadhaTokens.radiusPill),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? palette.ink : palette.surfaceSubtle,
            borderRadius: BorderRadius.circular(AadhaTokens.radiusPill),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: selected ? palette.background : palette.inkSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({
    required this.question,
    required this.answer,
    required this.palette,
    required this.onTap,
  });

  final TuesdayQuestion question;
  final TuesdayAnswer answer;
  final AadhaPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final skipped = answer.choiceKey == null;
    final choiceDisplay = skipped
        ? TuesdayStrings.skippedLabel
        : TuesdayLabels.choiceLabel(answer.choiceKey!);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    TuesdayLabels.topicTitle(question.topicKey).toUpperCase(),
                    style: AadhaTypography.monoMeta(palette, size: 10),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    choiceDisplay,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                      fontStyle: skipped ? FontStyle.italic : FontStyle.normal,
                      color: skipped ? palette.inkMuted : palette.ink,
                    ),
                  ),
                  if (answer.nonNegotiable) ...[
                    const SizedBox(height: 6),
                    _MiniTag(
                      label: TuesdayStrings.firmBoundaryLabel,
                      bg: palette.warningBackground,
                      fg: palette.warningInk,
                    ),
                  ],
                  if (answer.acceptance != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      TuesdayLabels.acceptanceLabel(answer.acceptance!),
                      style: AadhaTypography.caption(palette),
                    ),
                  ],
                  if (answer.note != null && answer.note!.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      answer.note!,
                      style: AadhaTypography.caption(
                        palette,
                        color: palette.inkSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Icon(
                Icons.edit_outlined,
                size: 18,
                color: palette.inkMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniTag extends StatelessWidget {
  const _MiniTag({
    required this.label,
    required this.bg,
    required this.fg,
  });

  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AadhaTokens.radiusPill),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}
