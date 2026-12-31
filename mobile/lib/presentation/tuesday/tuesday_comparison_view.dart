import 'package:flutter/material.dart';
import 'package:shared_living/contracts/tuesday_test.dart';

import '../components/aadha_mark.dart';
import '../components/aadha_primitives.dart';
import '../theme/aadha_theme.dart';
import 'tuesday_halves_motion.dart';
import 'tuesday_labels.dart';

/// Shared reveal comparison screen shown after unanimous consent.
/// Strictly renders server-provided compatibility, conflicts, answers, and
/// rules. Missing or empty scores always display "More answers needed".
class TuesdayComparisonView extends StatelessWidget {
  const TuesdayComparisonView({
    super.key,
    required this.state,
    required this.onAction,
  });

  final TuesdayUiState state;
  final ValueChanged<TuesdayActionEvent> onAction;

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);
    final compatibility = state.compatibility;
    final conflicts = compatibility?.conflicts ?? const <TuesdayConflict>[];
    final firmConflicts = conflicts
        .where((c) => c.severity == 'firm' || c.kind == 'dealbreaker')
        .toList(growable: false);
    final openConflicts = conflicts
        .where((c) => c.severity != 'firm' && c.kind != 'dealbreaker')
        .toList(growable: false);
    final skippedTopics = _collectSkippedTopics(state.revealedAnswers);

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AadhaTokens.pagePadding,
              10,
              AadhaTokens.pagePadding,
              24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Celebratory yet restrained halves reveal header
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: TuesdayHalvesReveal(size: 68, revealed: true),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'EVERYONE AGREED TO REVEAL',
                  style: AadhaTypography.eyebrow(
                    palette,
                    color: palette.sageInk,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Where you meet halfway.',
                  style: AadhaTypography.displaySerif(palette, size: 31),
                ),
                const SizedBox(height: 8),
                Text(
                  'Directional fit reflects your submitted answers only — never a prediction of a successful tenancy.',
                  style: AadhaTypography.caption(
                    palette,
                    color: palette.inkSecondary,
                  ),
                ),
                const SizedBox(height: 22),

                // Compatibility / directional pair scores section
                _CompatibilitySection(
                  compatibility: compatibility,
                  participants: state.participants,
                  palette: palette,
                ),
                const SizedBox(height: 26),

                // Firm conflicts / dealbreakers (distinct from ordinary differences)
                if (firmConflicts.isNotEmpty) ...[
                  _SectionHeader(
                    eyebrow: 'FIRM BOUNDARIES',
                    title: 'Dealbreakers to address first',
                    accent: palette.warningInk,
                    palette: palette,
                  ),
                  const SizedBox(height: 12),
                  for (final conflict in firmConflicts) ...[
                    _ConflictRow(
                      conflict: conflict,
                      participants: state.participants,
                      isFirm: true,
                      palette: palette,
                    ),
                    const SizedBox(height: 10),
                  ],
                  const SizedBox(height: 18),
                ],

                // Open differences (conversation prompts)
                if (openConflicts.isNotEmpty) ...[
                  _SectionHeader(
                    eyebrow: 'TALK ABOUT THIS',
                    title: 'Open differences',
                    accent: palette.accent,
                    palette: palette,
                  ),
                  const SizedBox(height: 12),
                  for (final conflict in openConflicts) ...[
                    _ConflictRow(
                      conflict: conflict,
                      participants: state.participants,
                      isFirm: false,
                      palette: palette,
                    ),
                    const SizedBox(height: 10),
                  ],
                  const SizedBox(height: 18),
                ],

                // Skipped topics remain open questions — never turned into conflicts
                if (skippedTopics.isNotEmpty) ...[
                  _SectionHeader(
                    eyebrow: 'LEFT OPEN',
                    title: 'Skipped questions to discuss',
                    accent: palette.inkMuted,
                    palette: palette,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final topic in skippedTopics)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: palette.surfaceSubtle,
                            borderRadius: BorderRadius.circular(
                              AadhaTokens.radiusPill,
                            ),
                            border: Border.all(color: palette.border),
                          ),
                          child: Text(
                            TuesdayLabels.topicTitle(topic),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: palette.inkSecondary,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 22),
                ],

                const AadhaHalvesRule(),
                const SizedBox(height: 22),

                // Revealed answers per topic (graceful when map is empty)
                _SectionHeader(
                  eyebrow: 'REVEALED ANSWERS',
                  title: 'Side by side',
                  accent: palette.sage,
                  palette: palette,
                ),
                const SizedBox(height: 12),
                if (state.revealedAnswers.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: palette.surfaceSubtle,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      'Individual answers are not included in this reveal yet.',
                      style: AadhaTypography.caption(
                        palette,
                        color: palette.inkSecondary,
                      ),
                    ),
                  )
                else
                  _RevealedAnswersList(
                    questions: state.questions,
                    participants: state.participants,
                    revealedAnswers: state.revealedAnswers,
                    palette: palette,
                  ),

                const SizedBox(height: 26),

                // House rules section with approval / pass / edit controls
                _SectionHeader(
                  eyebrow: 'HOUSE RULES',
                  title: 'Turn differences into agreements',
                  accent: palette.accent,
                  palette: palette,
                ),
                const SizedBox(height: 12),
                if (state.rules.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: palette.surfaceSubtle,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      'No rules drafted yet. Propose one agreed rule for any open difference above.',
                      style: AadhaTypography.caption(
                        palette,
                        color: palette.inkSecondary,
                      ),
                    ),
                  )
                else
                  for (final rule in state.rules) ...[
                    _HouseRuleTile(
                      rule: rule,
                      palette: palette,
                      onApprove: () => onAction(
                        TuesdayActionEvent(
                          TuesdayAction.approveRule,
                          ruleId: rule.id,
                          decision: 'approve',
                        ),
                      ),
                      onPass: () => _showPassReasonSheet(
                        context,
                        rule,
                        onAction,
                      ),
                      onEdit: () => _showRuleComposerSheet(
                        context,
                        existingRule: rule,
                        questions: state.questions,
                        onAction: onAction,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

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

        AadhaActionDock(
          children: [
            AadhaButton(
              label: 'Propose a house rule',
              leadingIcon: Icons.add_rounded,
              variant: AadhaButtonVariant.primary,
              onPressed: () => _showRuleComposerSheet(
                context,
                questions: state.questions,
                onAction: onAction,
              ),
            ),
            if (state.demoMode) ...[
              const SizedBox(height: 8),
              AadhaButton(
                label: 'Demo: housemate agrees',
                leadingIcon: Icons.fast_forward_rounded,
                variant: AadhaButtonVariant.secondary,
                onPressed: () => onAction(
                  const TuesdayActionEvent(TuesdayAction.advanceDemo),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  List<String> _collectSkippedTopics(
    Map<String, List<TuesdayAnswer>> revealed,
  ) {
    final topics = <String>{};
    for (final answers in revealed.values) {
      for (final a in answers) {
        if (a.choiceKey == null) topics.add(a.topicKey);
      }
    }
    return topics.toList(growable: false);
  }
}

class _CompatibilitySection extends StatelessWidget {
  const _CompatibilitySection({
    required this.compatibility,
    required this.participants,
    required this.palette,
  });

  final TuesdayCompatibility? compatibility;
  final List<TuesdayParticipant> participants;
  final AadhaPalette palette;

  @override
  Widget build(BuildContext context) {
    final comp = compatibility;
    if (comp == null ||
        comp.status == 'needs_more_answers' ||
        comp.pairScores.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: palette.surfaceElevated,
          borderRadius: BorderRadius.circular(AadhaTokens.radiusCard),
          border: Border.all(color: palette.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: palette.surfaceSubtle,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.hourglass_empty_rounded,
                size: 19,
                color: palette.inkSecondary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    TuesdayStrings.moreAnswersNeeded,
                    style: AadhaTypography.sectionTitle(palette),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Pair scores appear only when the server has at least 80% answer coverage. Open differences below are ready to discuss.',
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
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (comp.weakestPair != null) ...[
          _PairScoreBlock(
            pair: comp.weakestPair!,
            participants: participants,
            palette: palette,
            isWeakest: true,
          ),
          const SizedBox(height: 14),
        ],
        for (final pair in comp.pairScores)
          if (comp.weakestPair == null ||
              pair.leftParticipantId != comp.weakestPair!.leftParticipantId ||
              pair.rightParticipantId !=
                  comp.weakestPair!.rightParticipantId) ...[
            _PairScoreBlock(
              pair: pair,
              participants: participants,
              palette: palette,
              isWeakest: false,
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}

class _PairScoreBlock extends StatelessWidget {
  const _PairScoreBlock({
    required this.pair,
    required this.participants,
    required this.palette,
    required this.isWeakest,
  });

  final TuesdayPairScore pair;
  final List<TuesdayParticipant> participants;
  final AadhaPalette palette;
  final bool isWeakest;

  @override
  Widget build(BuildContext context) {
    final leftName =
        TuesdayLabels.participantName(participants, pair.leftParticipantId);
    final rightName =
        TuesdayLabels.participantName(participants, pair.rightParticipantId);
    final missingScore = pair.score == null || pair.needsMoreAnswers;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.surfaceElevated,
        borderRadius: BorderRadius.circular(AadhaTokens.radiusCard),
        border: Border.all(
          color: isWeakest ? palette.accent : palette.border,
          width: isWeakest ? 1.4 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '$leftName ↔ $rightName',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: palette.ink,
                  ),
                ),
              ),
              Text(
                '${pair.coverage}% covered',
                style: AadhaTypography.monoMeta(palette, size: 10),
              ),
            ],
          ),
          if (isWeakest) ...[
            const SizedBox(height: 4),
            Text(
              'Weakest pair · prioritise this conversation',
              style: AadhaTypography.caption(palette, color: palette.accent),
            ),
          ],
          const SizedBox(height: 14),
          if (missingScore)
            Text(
              TuesdayStrings.moreAnswersNeeded,
              style: AadhaTypography.amount(
                palette,
                size: 18,
                isUnknown: true,
                color: palette.inkMuted,
              ),
            )
          else ...[
            Text(
              '${pair.score}',
              style: AadhaTypography.amount(palette, size: 32),
            ),
            Text(
              'Lower directional fit score (not a tenancy guarantee)',
              style: AadhaTypography.caption(palette),
            ),
            const SizedBox(height: 14),
            _DirectionalBar(
              label: '$leftName fits $rightName',
              value: pair.leftToRight,
              color: palette.ink,
              palette: palette,
              disableAnimations: disableAnimations,
            ),
            const SizedBox(height: 10),
            _DirectionalBar(
              label: '$rightName fits $leftName',
              value: pair.rightToLeft,
              color: palette.accent,
              palette: palette,
              disableAnimations: disableAnimations,
            ),
          ],
        ],
      ),
    );
  }
}

class _DirectionalBar extends StatelessWidget {
  const _DirectionalBar({
    required this.label,
    required this.value,
    required this.color,
    required this.palette,
    required this.disableAnimations,
  });

  final String label;
  final int value;
  final Color color;
  final AadhaPalette palette;
  final bool disableAnimations;

  @override
  Widget build(BuildContext context) {
    final ratio = (value / 100.0).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(label, style: AadhaTypography.caption(palette)),
            ),
            const SizedBox(width: 8),
            Text(
              '$value',
              style: AadhaTypography.monoMeta(
                palette,
                size: 11,
                color: palette.ink,
              ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(AadhaTokens.radiusPill),
          child: Container(
            height: 6,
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
    );
  }
}

class _ConflictRow extends StatelessWidget {
  const _ConflictRow({
    required this.conflict,
    required this.participants,
    required this.isFirm,
    required this.palette,
  });

  final TuesdayConflict conflict;
  final List<TuesdayParticipant> participants;
  final bool isFirm;
  final AadhaPalette palette;

  @override
  Widget build(BuildContext context) {
    final left =
        TuesdayLabels.participantName(participants, conflict.leftParticipantId);
    final right =
        TuesdayLabels.participantName(participants, conflict.rightParticipantId);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isFirm ? palette.warningBackground : palette.surfaceSubtle,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isFirm ? palette.accent : palette.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isFirm
                    ? Icons.shield_outlined
                    : Icons.chat_bubble_outline_rounded,
                size: 16,
                color: isFirm ? palette.warningInk : palette.accent,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  TuesdayLabels.topicTitle(conflict.topicKey).toUpperCase(),
                  style: AadhaTypography.eyebrow(
                    palette,
                    color: isFirm ? palette.warningInk : palette.inkSecondary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: palette.surfaceElevated,
                  borderRadius: BorderRadius.circular(AadhaTokens.radiusPill),
                ),
                child: Text(
                  isFirm ? 'Firm' : 'Open',
                  style: AadhaTypography.monoMeta(
                    palette,
                    size: 9.5,
                    color: isFirm ? palette.warningInk : palette.inkSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            conflict.message,
            style: AadhaTypography.body(palette, color: palette.ink),
          ),
          const SizedBox(height: 6),
          Text(
            '$left & $right',
            style: AadhaTypography.caption(palette),
          ),
        ],
      ),
    );
  }
}

class _RevealedAnswersList extends StatelessWidget {
  const _RevealedAnswersList({
    required this.questions,
    required this.participants,
    required this.revealedAnswers,
    required this.palette,
  });

  final List<TuesdayQuestion> questions;
  final List<TuesdayParticipant> participants;
  final Map<String, List<TuesdayAnswer>> revealedAnswers;
  final AadhaPalette palette;

  @override
  Widget build(BuildContext context) {
    final topicOrder = questions.isNotEmpty
        ? questions.map((q) => q.topicKey).toList(growable: false)
        : revealedAnswers.values
            .expand((list) => list.map((a) => a.topicKey))
            .toSet()
            .toList(growable: false);

    return Column(
      children: [
        for (var i = 0; i < topicOrder.length; i++) ...[
          _TopicComparisonBand(
            topicKey: topicOrder[i],
            participants: participants,
            revealedAnswers: revealedAnswers,
            palette: palette,
          ),
          if (i < topicOrder.length - 1)
            Divider(height: 24, color: palette.border),
        ],
      ],
    );
  }
}

class _TopicComparisonBand extends StatelessWidget {
  const _TopicComparisonBand({
    required this.topicKey,
    required this.participants,
    required this.revealedAnswers,
    required this.palette,
  });

  final String topicKey;
  final List<TuesdayParticipant> participants;
  final Map<String, List<TuesdayAnswer>> revealedAnswers;
  final AadhaPalette palette;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          TuesdayLabels.topicTitle(topicKey).toUpperCase(),
          style: AadhaTypography.eyebrow(palette),
        ),
        const SizedBox(height: 8),
        for (final entry in revealedAnswers.entries) ...[
          for (final answer in entry.value)
            if (answer.topicKey == topicKey)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 96,
                      child: Text(
                        TuesdayLabels.participantName(participants, entry.key),
                        style: AadhaTypography.caption(
                          palette,
                          color: palette.inkSecondary,
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            answer.choiceKey == null
                                ? TuesdayStrings.skippedLabel
                                : TuesdayLabels.choiceLabel(answer.choiceKey!),
                            style: TextStyle(
                              fontSize: 14,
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
                          ),
                          if (answer.nonNegotiable)
                            Text(
                              TuesdayStrings.firmBoundaryLabel,
                              style: AadhaTypography.caption(
                                palette,
                                color: palette.warningInk,
                              ),
                            ),
                          if (answer.note != null && answer.note!.isNotEmpty)
                            Text(
                              answer.note!,
                              style: AadhaTypography.caption(palette),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ],
    );
  }
}

class _HouseRuleTile extends StatelessWidget {
  const _HouseRuleTile({
    required this.rule,
    required this.palette,
    required this.onApprove,
    required this.onPass,
    required this.onEdit,
  });

  final HouseRule rule;
  final AadhaPalette palette;
  final VoidCallback onApprove;
  final VoidCallback onPass;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final approved = rule.status == 'approved';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surfaceElevated,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: approved ? palette.sage : palette.borderStrong,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${TuesdayLabels.topicShort(rule.topicKey).toUpperCase()} · V${rule.version}',
                  style: AadhaTypography.monoMeta(palette, size: 10),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: approved ? palette.sageTint : palette.surfaceSubtle,
                  borderRadius: BorderRadius.circular(AadhaTokens.radiusPill),
                ),
                child: Text(
                  TuesdayLabels.ruleStatusLabel(rule.status),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: approved ? palette.sageInk : palette.inkSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            rule.text,
            style: AadhaTypography.body(
              palette,
              color: palette.ink,
              weight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${rule.approvals} of ${rule.requiredApprovals} approvals'
            '${rule.myDecision != null ? ' · You: ${rule.myDecision}' : ''}',
            style: AadhaTypography.caption(palette),
          ),
          if (rule.myPrivatePassReason != null &&
              rule.myPrivatePassReason!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: palette.surfaceSubtle,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Private note (only you see this): ${rule.myPrivatePassReason!}',
                style: AadhaTypography.caption(
                  palette,
                  color: palette.inkSecondary,
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              AadhaButton(
                label: 'Approve',
                variant: AadhaButtonVariant.primary,
                fullWidth: false,
                onPressed: onApprove,
              ),
              AadhaButton(
                label: 'Pass',
                variant: AadhaButtonVariant.outline,
                fullWidth: false,
                onPressed: onPass,
              ),
              AadhaButton(
                label: 'Edit',
                variant: AadhaButtonVariant.ghost,
                fullWidth: false,
                onPressed: onEdit,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.eyebrow,
    required this.title,
    required this.accent,
    required this.palette,
  });

  final String eyebrow;
  final String title;
  final Color accent;
  final AadhaPalette palette;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Text(eyebrow, style: AadhaTypography.eyebrow(palette)),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: AadhaTypography.sectionTitle(palette).copyWith(fontSize: 18),
        ),
      ],
    );
  }
}

void _showRuleComposerSheet(
  BuildContext context, {
  HouseRule? existingRule,
  required List<TuesdayQuestion> questions,
  required ValueChanged<TuesdayActionEvent> onAction,
}) {
  final controller = TextEditingController(text: existingRule?.text ?? '');
  final isEditing = existingRule != null;
  String? selectedTopicKey = existingRule?.topicKey;

  showAadhaBottomSheet<void>(
    context: context,
    title: isEditing ? 'Edit house rule' : 'Propose a house rule',
    child: StatefulBuilder(
      builder: (sheetContext, setSheetState) {
        final palette = AadhaPalette.of(sheetContext);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (existingRule != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: palette.warningBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Editing increments this rule to v${existingRule.version + 1} and resets all approvals to zero.',
                  style: AadhaTypography.caption(
                    palette,
                    color: palette.warningInk,
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ],
            if (!isEditing) ...[
              Text('Choose the difference this rule addresses', style: AadhaTypography.eyebrow(palette)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final question in questions)
                    ChoiceChip(
                      label: Text(TuesdayLabels.topicShort(question.topicKey)),
                      selected: selectedTopicKey == question.topicKey,
                      onSelected: (_) => setSheetState(
                        () => selectedTopicKey = question.topicKey,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
            ],
            AadhaTextField(
              label: 'Rule wording',
              hintText:
                  'e.g. Overnight guests on weekends only, after everyone agrees.',
              controller: controller,
              maxLines: 3,
            ),
            const SizedBox(height: 18),
            AadhaButton(
              label: isEditing ? 'Save & reset approvals' : 'Share draft rule',
              variant: AadhaButtonVariant.primary,
              onPressed: () {
                final text = controller.text.trim();
                if (text.isEmpty || selectedTopicKey == null) return;
                Navigator.of(sheetContext).pop();
                onAction(
                  TuesdayActionEvent(
                    isEditing
                        ? TuesdayAction.editRule
                        : TuesdayAction.createRule,
                    ruleId: existingRule?.id,
                    topicKey: selectedTopicKey,
                    text: text,
                  ),
                );
              },
            ),
          ],
        );
      },
    ),
  ).whenComplete(controller.dispose);
}

void _showPassReasonSheet(
  BuildContext context,
  HouseRule rule,
  ValueChanged<TuesdayActionEvent> onAction,
) {
  final controller = TextEditingController(text: rule.myPrivatePassReason ?? '');

  showAadhaBottomSheet<void>(
    context: context,
    title: 'Pass on this rule',
    child: Builder(
      builder: (sheetContext) {
        final palette = AadhaPalette.of(sheetContext);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Passing keeps this rule open for discussion. Any reason you write stays private to you.',
              style: AadhaTypography.body(palette),
            ),
            const SizedBox(height: 14),
            AadhaTextField(
              label: 'Private reason (required)',
              hintText: 'Only you will ever see this note.',
              controller: controller,
              maxLines: 2,
            ),
            const SizedBox(height: 18),
            AadhaButton(
              label: 'Confirm pass',
              variant: AadhaButtonVariant.secondary,
              onPressed: () {
                final reason = controller.text.trim();
                if (reason.isEmpty || reason.length > 500) return;
                Navigator.of(sheetContext).pop();
                onAction(
                  TuesdayActionEvent(
                    TuesdayAction.passRule,
                    ruleId: rule.id,
                    decision: 'pass',
                    reason: reason,
                  ),
                );
              },
            ),
          ],
        );
      },
    ),
  ).whenComplete(controller.dispose);
}


