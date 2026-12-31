import 'package:flutter/material.dart';
import 'package:shared_living/contracts/tuesday_test.dart';

import '../components/aadha_mark.dart';
import '../components/aadha_primitives.dart';
import '../theme/aadha_theme.dart';
import 'tuesday_halves_motion.dart';
import 'tuesday_labels.dart';

/// Safe invite preview screen. Never displays tokens, URLs, or unrevealed answers.
class TuesdayInvitePreviewView extends StatelessWidget {
  const TuesdayInvitePreviewView({
    super.key,
    required this.state,
    required this.onAction,
  });

  final TuesdayUiState state;
  final ValueChanged<TuesdayActionEvent> onAction;

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);
    final expiry = state.inviteExpiresAt;
    final expiryLabel = expiry == null
        ? null
        : MaterialLocalizations.of(context).formatMediumDate(expiry.toLocal());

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
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: TuesdayHalvesPulse(size: 62, rightSage: false),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'PRIVATE TUESDAY TEST',
                  style: AadhaTypography.eyebrow(palette, color: palette.accent),
                ),
                const SizedBox(height: 8),
                Text(
                  'See how you’d actually live together.',
                  style: AadhaTypography.displaySerif(palette, size: 32),
                ),
                const SizedBox(height: 12),
                Text(
                  'Answer five everyday household scenarios separately. Nothing is shared until every participant submits and agrees to reveal.',
                  style: AadhaTypography.body(palette),
                ),
                const SizedBox(height: 24),

                // Honest metadata-light preview container
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: palette.surfaceElevated,
                    borderRadius: BorderRadius.circular(AadhaTokens.radiusCard),
                    border: Border.all(color: palette.borderStrong),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const AadhaMark(size: 18, gap: 1.5),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'SAFE PREVIEW',
                              style: AadhaTypography.monoMeta(
                                palette,
                                size: 10.5,
                                color: palette.ink,
                              ),
                            ),
                          ),
                          if (state.questions.isNotEmpty)
                            Text(
                              '${state.questions.length} TOPICS',
                              style: AadhaTypography.monoMeta(palette, size: 10),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _PrivacyPoint(
                        icon: Icons.visibility_off_outlined,
                        title: 'Previewing does not consume this invite',
                        subtitle: expiryLabel == null
                            ? 'No answers, phone numbers, or addresses are shown here.'
                            : 'Expires $expiryLabel. No answers, phone numbers, or addresses are shown here.',
                        palette: palette,
                      ),
                      const SizedBox(height: 14),
                      _PrivacyPoint(
                        icon: Icons.verified_user_outlined,
                        title: state.requiresHostApproval == true
                            ? 'Host approval required'
                            : 'Private invite',
                        subtitle:
                            'Joining creates a restricted pending session until the host approves you.',
                        palette: palette,
                      ),
                      const SizedBox(height: 14),
                      _PrivacyPoint(
                        icon: Icons.handshake_outlined,
                        title: 'Consent before reveal',
                        subtitle:
                            'If anyone declines, the round closes privately as incomplete.',
                        palette: palette,
                        sage: true,
                      ),
                    ],
                  ),
                ),

                if (state.feedback != null) ...[
                  const SizedBox(height: 16),
                  _FeedbackStrip(message: state.feedback!, palette: palette),
                ],
              ],
            ),
          ),
        ),
        AadhaActionDock(
          children: [
            AadhaButton(
              label: 'Accept & join round',
              trailingIcon: Icons.arrow_forward_rounded,
              variant: AadhaButtonVariant.primary,
              onPressed: () =>
                  onAction(const TuesdayActionEvent(TuesdayAction.joinInvite)),
            ),
            const SizedBox(height: 8),
            AadhaButton(
              label: 'Refresh preview',
              variant: AadhaButtonVariant.outline,
              onPressed: () => onAction(
                const TuesdayActionEvent(TuesdayAction.previewInvite),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Guest joining confirmation step explaining atomic single-use redemption.
class TuesdayJoinView extends StatelessWidget {
  const TuesdayJoinView({
    super.key,
    required this.state,
    required this.onAction,
  });

  final TuesdayUiState state;
  final ValueChanged<TuesdayActionEvent> onAction;

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);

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
                Text(
                  'GUEST ENTRY · 18+',
                  style: AadhaTypography.eyebrow(palette, color: palette.accent),
                ),
                const SizedBox(height: 8),
                Text(
                  'Ready to meet halfway?',
                  style: AadhaTypography.displaySerif(palette, size: 32),
                ),
                const SizedBox(height: 12),
                Text(
                  'When you join, this private single-use invite is claimed once. You’ll stay in a waiting state until the host approves your access.',
                  style: AadhaTypography.body(palette),
                ),
                const SizedBox(height: 26),
                const AadhaHalvesRule(),
                const SizedBox(height: 24),
                _StepBullet(
                  index: '01',
                  title: 'Join privately',
                  text: 'No public profile or app install required to begin.',
                  palette: palette,
                ),
                const SizedBox(height: 16),
                _StepBullet(
                  index: '02',
                  title: 'Host confirms you',
                  text: 'Only an approved adult joins a fresh comparison round.',
                  palette: palette,
                ),
                const SizedBox(height: 16),
                _StepBullet(
                  index: '03',
                  title: 'Answer independently',
                  text: 'Everyone’s responses stay locked until unanimous consent.',
                  palette: palette,
                ),
                if (state.feedback != null) ...[
                  const SizedBox(height: 20),
                  _FeedbackStrip(message: state.feedback!, palette: palette),
                ],
              ],
            ),
          ),
        ),
        AadhaActionDock(
          children: [
            AadhaButton(
              label: 'Join privately',
              variant: AadhaButtonVariant.primary,
              onPressed: () =>
                  onAction(const TuesdayActionEvent(TuesdayAction.joinInvite)),
            ),
            const SizedBox(height: 6),
            AadhaButton(
              label: 'Back',
              variant: AadhaButtonVariant.ghost,
              onPressed: () =>
                  onAction(const TuesdayActionEvent(TuesdayAction.back)),
            ),
          ],
        ),
      ],
    );
  }
}

/// Stable skeleton matching the single-scenario answering layout.
class TuesdayLoadingView extends StatelessWidget {
  const TuesdayLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading Tuesday Test',
      child: const SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AadhaTokens.pagePadding,
          14,
          AadhaTokens.pagePadding,
          36,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AadhaSkeletonBox(width: 40, height: 40, radius: 999),
                AadhaLoadingMark(label: 'Loading scenario'),
                SizedBox(width: 40),
              ],
            ),
            SizedBox(height: 22),
            AspectRatio(
              aspectRatio: 16 / 7.2,
              child: AadhaSkeletonBox(
                height: double.infinity,
                radius: AadhaTokens.radiusCard,
              ),
            ),
            SizedBox(height: 24),
            AadhaSkeletonBox(width: 110, height: 12, radius: 999),
            SizedBox(height: 12),
            AadhaSkeletonBox(width: 280, height: 32, radius: 10),
            SizedBox(height: 8),
            AadhaSkeletonBox(width: 210, height: 28, radius: 10),
            SizedBox(height: 28),
            AadhaSkeletonBox(height: 64, radius: 18),
            SizedBox(height: 12),
            AadhaSkeletonBox(height: 64, radius: 18),
            SizedBox(height: 12),
            AadhaSkeletonBox(height: 64, radius: 18),
          ],
        ),
      ),
    );
  }
}

/// Calm host-approval waiting state for restricted pending guest sessions.
class TuesdayPendingApprovalView extends StatelessWidget {
  const TuesdayPendingApprovalView({
    super.key,
    required this.feedback,
    required this.onAction,
  });

  final String? feedback;
  final ValueChanged<TuesdayActionEvent> onAction;

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - 56).clamp(0, double.infinity),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const TuesdayHalvesPulse(size: 68, rightSage: true),
                      const SizedBox(height: 26),
                      Text(
                        'RESTRICTED SESSION',
                        style: AadhaTypography.eyebrow(palette),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        TuesdayStrings.pendingApprovalTitle,
                        style: AadhaTypography.displaySerif(palette, size: 31),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        feedback ??
                            'Your request has been received. No household answers or room details are visible until the host approves you.',
                        style: AadhaTypography.body(palette),
                      ),
                      const SizedBox(height: 26),
                      const AadhaHalvesRule(width: 156),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(
                    top: 32,
                    bottom: MediaQuery.paddingOf(context).bottom,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AadhaButton(
                        label: 'Check status',
                        variant: AadhaButtonVariant.primary,
                        onPressed: () => onAction(
                          const TuesdayActionEvent(TuesdayAction.retry),
                        ),
                      ),
                      const SizedBox(height: 10),
                      AadhaButton(
                        label: 'Back',
                        variant: AadhaButtonVariant.outline,
                        onPressed: () => onAction(
                          const TuesdayActionEvent(TuesdayAction.back),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Dignified closed/incomplete round view after someone declines or withdraws.
class TuesdayIncompleteView extends StatelessWidget {
  const TuesdayIncompleteView({
    super.key,
    required this.feedback,
    required this.onAction,
  });

  final String? feedback;
  final ValueChanged<TuesdayActionEvent> onAction;

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - 56).clamp(0, double.infinity),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: palette.surfaceSubtle,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Icon(
                          Icons.do_not_disturb_alt_rounded,
                          size: 25,
                          color: palette.inkSecondary,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'COMPARISON INCOMPLETE',
                        style: AadhaTypography.eyebrow(palette),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        TuesdayStrings.incompleteTitle,
                        style: AadhaTypography.displaySerif(palette, size: 31),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        feedback ??
                            'A participant chose not to reveal answers, so this round is closed. Unrevealed answers stay private — start a new round to try again.',
                        style: AadhaTypography.body(palette),
                      ),
                      const SizedBox(height: 26),
                      const AadhaHalvesRule(width: 156),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(
                    top: 32,
                    bottom: MediaQuery.paddingOf(context).bottom,
                  ),
                  child: AadhaButton(
                    label: 'Back',
                    variant: AadhaButtonVariant.secondary,
                    onPressed: () =>
                        onAction(const TuesdayActionEvent(TuesdayAction.back)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PrivacyPoint extends StatelessWidget {
  const _PrivacyPoint({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.palette,
    this.sage = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final AadhaPalette palette;
  final bool sage;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: sage ? palette.sageTint : palette.surfaceSubtle,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(
            icon,
            size: 17,
            color: sage ? palette.sageInk : palette.ink,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: palette.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: AadhaTypography.caption(
                  palette,
                  color: palette.inkSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StepBullet extends StatelessWidget {
  const _StepBullet({
    required this.index,
    required this.title,
    required this.text,
    required this.palette,
  });

  final String index;
  final String title;
  final String text;
  final AadhaPalette palette;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          index,
          style: AadhaTypography.monoMeta(
            palette,
            size: 12,
            color: palette.accent,
          ).copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: palette.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(text, style: AadhaTypography.body(palette)),
            ],
          ),
        ),
      ],
    );
  }
}

class _FeedbackStrip extends StatelessWidget {
  const _FeedbackStrip({required this.message, required this.palette});

  final String message;
  final AadhaPalette palette;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: palette.surfaceSubtle,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: palette.border),
        ),
        child: Text(
          message,
          style: AadhaTypography.caption(palette, color: palette.ink),
        ),
      ),
    );
  }
}


