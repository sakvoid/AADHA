import 'package:flutter/material.dart';

import '../theme/aadha_theme.dart';
import 'aadha_mark.dart';
import 'aadha_primitives.dart';

/// Stable editorial loading skeleton mirroring the RoomSummary layout.
class AadhaRoomLoadingView extends StatelessWidget {
  const AadhaRoomLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading room details',
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AadhaTokens.pagePadding,
          12,
          AadhaTokens.pagePadding,
          36,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AadhaSkeletonBox(width: 40, height: 40, radius: 999),
                AadhaLoadingMark(label: 'Loading room'),
                SizedBox(width: 40),
              ],
            ),
            const SizedBox(height: 20),
            const AspectRatio(
              aspectRatio: 16 / 10.5,
              child: AadhaSkeletonBox(
                height: double.infinity,
                radius: AadhaTokens.radiusCard,
              ),
            ),
            const SizedBox(height: 22),
            const AadhaSkeletonBox(width: 96, height: 12, radius: 999),
            const SizedBox(height: 10),
            const AadhaSkeletonBox(width: 240, height: 30, radius: 10),
            const SizedBox(height: 10),
            const AadhaSkeletonBox(width: 170, height: 16, radius: 8),
            const SizedBox(height: 24),
            const Row(
              children: [
                Expanded(child: AadhaSkeletonBox(height: 86, radius: 16)),
                SizedBox(width: 12),
                Expanded(child: AadhaSkeletonBox(height: 86, radius: 16)),
              ],
            ),
            const SizedBox(height: 24),
            const AadhaSkeletonBox(height: 50, radius: 999),
            const SizedBox(height: 10),
            const AadhaSkeletonBox(height: 50, radius: 999),
          ],
        ),
      ),
    );
  }
}

/// Calm offline and unavailable views. Never reveals stale prices or invite actions.
class AadhaStateView extends StatelessWidget {
  const AadhaStateView({
    super.key,
    required this.isOffline,
    required this.title,
    required this.eyebrow,
    required this.message,
    this.primaryLabel,
    this.onPrimary,
    required this.backLabel,
    required this.onBack,
  });

  final bool isOffline;
  final String title;
  final String eyebrow;
  final String message;
  final String? primaryLabel;
  final VoidCallback? onPrimary;
  final String backLabel;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 28,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - 56).clamp(0, double.infinity),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: isOffline
                              ? palette.accentTint
                              : palette.surfaceSubtle,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Icon(
                          isOffline
                              ? Icons.wifi_off_rounded
                              : Icons.home_outlined,
                          size: 26,
                          color: isOffline
                              ? palette.accent
                              : palette.inkSecondary,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        eyebrow.toUpperCase(),
                        style: AadhaTypography.eyebrow(palette),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        title,
                        style: AadhaTypography.displaySerif(palette, size: 30),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        message,
                        style: AadhaTypography.body(palette),
                      ),
                      const SizedBox(height: 28),
                      const AadhaHalvesRule(width: 160),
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
                      if (primaryLabel != null && onPrimary != null) ...[
                        AadhaButton(
                          label: primaryLabel!,
                          variant: AadhaButtonVariant.primary,
                          onPressed: onPrimary,
                        ),
                        const SizedBox(height: 10),
                        AadhaButton(
                          label: backLabel,
                          variant: AadhaButtonVariant.outline,
                          onPressed: onBack,
                        ),
                      ] else
                        AadhaButton(
                          label: backLabel,
                          variant: AadhaButtonVariant.secondary,
                          onPressed: onBack,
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

