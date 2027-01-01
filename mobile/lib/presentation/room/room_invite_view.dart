import 'package:flutter/material.dart';
import 'package:shared_living/contracts/room_ui.dart';

import '../components/aadha_mark.dart';
import '../components/aadha_primitives.dart';
import '../theme/aadha_theme.dart';

/// M1 private invite review screen.
/// Security contract: never renders any private URL, token, or phone number.
class RoomInviteView extends StatelessWidget {
  const RoomInviteView({
    super.key,
    required this.state,
    required this.onAction,
  });

  final RoomUi state;
  final ValueChanged<RoomAction> onAction;

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    if (!state.canInvite) {
      return _HostAccessOnlyView(
        palette: palette,
        onBack: () => onAction(RoomAction.back),
      );
    }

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
                  'PRIVATE INVITATION',
                  style: AadhaTypography.eyebrow(
                    palette,
                    color: palette.accent,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Meet halfway, privately.',
                  style: AadhaTypography.displaySerif(palette, size: 30),
                ),
                const SizedBox(height: 6),
                Text(
                  'Share a single-use link directly with someone you are considering.',
                  style: AadhaTypography.body(palette),
                ),
                const SizedBox(height: 22),

                // Editorial invite preview card — zero URLs, tokens, or phones
                _InvitePreviewCard(state: state, palette: palette),
                const SizedBox(height: 22),

                // Privacy & expiry safeguards
                _SafeguardRow(
                  icon: Icons.schedule_rounded,
                  title: 'Valid for 48 hours',
                  description:
                      'Unused links expire automatically and can only be opened once.',
                  palette: palette,
                ),
                const SizedBox(height: 14),
                _SafeguardRow(
                  icon: Icons.language_rounded,
                  title: 'Opens in any mobile browser',
                  description:
                      'Your guest doesn’t need to install the app or build a public profile first.',
                  palette: palette,
                ),
                const SizedBox(height: 14),
                _SafeguardRow(
                  icon: Icons.verified_user_outlined,
                  title: 'You approve access',
                  description:
                      'No private address, phone number, or token is exposed on this screen.',
                  palette: palette,
                  highlightSage: true,
                ),
                const SizedBox(height: 14),

                // Privacy details sheet trigger
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => _showPrivacySheet(context),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: AadhaTokens.minTouchTarget,
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'How privacy & expiry work',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          color: palette.inkSecondary,
                          decoration: TextDecoration.underline,
                          decorationColor: palette.inkMuted,
                        ),
                      ),
                    ),
                  ),
                ),

                // Feedback confirmation (never exposes private links or tokens)
                AnimatedSwitcher(
                  duration: disableAnimations
                      ? Duration.zero
                      : AadhaTokens.standardDuration,
                  switchInCurve: AadhaTokens.easeOutEditorial,
                  child: state.feedback == null
                      ? const SizedBox.shrink()
                      : Padding(
                          key: ValueKey(state.feedback),
                          padding: const EdgeInsets.only(top: 14),
                          child: Semantics(
                            liveRegion: true,
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: palette.sageTint,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: palette.sage),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.check_circle_outline_rounded,
                                    size: 18,
                                    color: palette.sageInk,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      state.feedback!,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        height: 1.45,
                                        fontWeight: FontWeight.w600,
                                        color: palette.sageInk,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),

        AadhaActionDock(
          children: [
            AadhaButton(
              label: state.sharing
                  ? 'Preparing invite…'
                  : 'Share private invite',
              leadingIcon: state.sharing ? null : Icons.share_outlined,
              loading: state.sharing,
              variant: AadhaButtonVariant.primary,
              onPressed: state.sharing
                  ? null
                  : () => onAction(RoomAction.shareInvite),
            ),
            const SizedBox(height: 6),
            AadhaButton(
              label: 'Back to costs',
              variant: AadhaButtonVariant.ghost,
              onPressed: () => onAction(RoomAction.back),
            ),
          ],
        ),
      ],
    );
  }

  void _showPrivacySheet(BuildContext context) {
    showAadhaBottomSheet<void>(
      context: context,
      title: 'How private invites work',
      child: Builder(
        builder: (sheetContext) {
          final palette = AadhaPalette.of(sheetContext);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'When you tap Share private invite, the server rechecks your host permission and room revision in one step.',
                style: AadhaTypography.body(palette),
              ),
              const SizedBox(height: 12),
              Text(
                'Only a cryptographic digest of the link is stored — the secret itself is never logged or shown on this screen.',
                style: AadhaTypography.body(palette),
              ),
              const SizedBox(height: 12),
              Text(
                'If the room’s costs change before your guest opens the link, the invite stops working until you issue a fresh one.',
                style: AadhaTypography.body(palette),
              ),
              const SizedBox(height: 20),
              AadhaButton(
                label: 'Got it',
                variant: AadhaButtonVariant.secondary,
                onPressed: () => Navigator.of(sheetContext).pop(),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _InvitePreviewCard extends StatelessWidget {
  const _InvitePreviewCard({
    required this.state,
    required this.palette,
  });

  final RoomUi state;
  final AadhaPalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: palette.surfaceElevated,
        borderRadius: BorderRadius.circular(AadhaTokens.radiusCard),
        border: Border.all(color: palette.borderStrong),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Subtle decorative corner circle echoing brand identity
          Positioned(
            top: -42,
            right: -42,
            child: IgnorePointer(
              child: Container(
                width: 118,
                height: 118,
                decoration: BoxDecoration(
                  color: palette.accent.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const AadhaMark(size: 20, gap: 2),
                        const SizedBox(width: 8),
                        Text(
                          'AADHA',
                          style: AadhaTypography.monoMeta(
                            palette,
                            size: 11,
                            color: palette.ink,
                          ).copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '48H · SINGLE-USE',
                      style: AadhaTypography.monoMeta(palette, size: 10),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  state.roomType,
                  style: AadhaTypography.displaySerif(palette, size: 22),
                ),
                const SizedBox(height: 4),
                Text(
                  '${state.place} · ${state.residents}',
                  style: AadhaTypography.caption(
                    palette,
                    color: palette.inkSecondary,
                  ).copyWith(fontSize: 13.5),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.only(top: 14),
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: palette.border)),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final stack = constraints.maxWidth < 250 ||
                          MediaQuery.textScalerOf(context).scale(1) > 1.45;
                      final monthlyCol = Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'MONTHLY',
                            style: AadhaTypography.monoMeta(palette, size: 10),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            state.monthly ?? 'Ask resident',
                            style: AadhaTypography.amount(
                              palette,
                              size: 16,
                              isUnknown: state.monthly == null,
                            ),
                          ),
                        ],
                      );
                      final moveInCol = Column(
                        crossAxisAlignment: stack
                            ? CrossAxisAlignment.start
                            : CrossAxisAlignment.end,
                        children: [
                          Text(
                            'MOVE-IN',
                            style: AadhaTypography.monoMeta(palette, size: 10),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            state.moveIn ?? 'Ask resident',
                            textAlign: stack ? TextAlign.left : TextAlign.right,
                            style: AadhaTypography.amount(
                              palette,
                              size: 16,
                              isUnknown: state.moveIn == null,
                            ),
                          ),
                        ],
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
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: monthlyCol),
                          const SizedBox(width: 12),
                          Expanded(child: moveInCol),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SafeguardRow extends StatelessWidget {
  const _SafeguardRow({
    required this.icon,
    required this.title,
    required this.description,
    required this.palette,
    this.highlightSage = false,
  });

  final IconData icon;
  final String title;
  final String description;
  final AadhaPalette palette;
  final bool highlightSage;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: highlightSage ? palette.sageTint : palette.surfaceSubtle,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(
            icon,
            size: 17,
            color: highlightSage ? palette.sageInk : palette.ink,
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
                description,
                style: AadhaTypography.caption(
                  palette,
                  color: palette.inkSecondary,
                ).copyWith(fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HostAccessOnlyView extends StatelessWidget {
  const _HostAccessOnlyView({
    required this.palette,
    required this.onBack,
  });

  final AadhaPalette palette;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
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
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: palette.surfaceSubtle,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          Icons.lock_outline_rounded,
                          size: 22,
                          color: palette.inkSecondary,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'HOST ACCESS ONLY',
                        style: AadhaTypography.eyebrow(palette),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Only the host can invite a flatmate.',
                        style: AadhaTypography.displaySerif(palette, size: 28),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'To protect the household’s privacy, private single-use links can only be generated by an authorised resident host.',
                        style: AadhaTypography.body(palette),
                      ),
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
                    onPressed: onBack,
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
