import 'package:flutter/material.dart';

import '../theme/aadha_theme.dart';
import 'aadha_mark.dart';

enum AadhaButtonVariant { primary, secondary, outline, ghost }

/// Responsive pill button with tactile spring press feedback and 50dp touch target.
class AadhaButton extends StatefulWidget {
  const AadhaButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AadhaButtonVariant.primary,
    this.leadingIcon,
    this.trailingIcon,
    this.loading = false,
    this.fullWidth = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final AadhaButtonVariant variant;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final bool loading;
  final bool fullWidth;

  @override
  State<AadhaButton> createState() => _AadhaButtonState();
}

class _AadhaButtonState extends State<AadhaButton> {
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null && !widget.loading;

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    final (bg, fg, borderColor) = switch (widget.variant) {
      AadhaButtonVariant.primary => (
          palette.accent,
          palette.accentInk,
          Colors.transparent,
        ),
      AadhaButtonVariant.secondary => (
          palette.ink,
          palette.background,
          Colors.transparent,
        ),
      AadhaButtonVariant.outline => (
          Colors.transparent,
          palette.ink,
          palette.borderStrong,
        ),
      AadhaButtonVariant.ghost => (
          Colors.transparent,
          palette.inkSecondary,
          Colors.transparent,
        ),
    };

    final child = AnimatedScale(
      scale: (_pressed && _enabled && !disableAnimations) ? 0.98 : 1.0,
      duration: disableAnimations ? Duration.zero : AadhaTokens.fastDuration,
      curve: AadhaTokens.easeOutEditorial,
      child: AnimatedOpacity(
        opacity: _enabled ? 1.0 : 0.62,
        duration: disableAnimations ? Duration.zero : AadhaTokens.fastDuration,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AadhaTokens.buttonHeight),
          child: Material(
            color: bg,
            shape: StadiumBorder(
              side: borderColor == Colors.transparent
                  ? BorderSide.none
                  : BorderSide(color: borderColor, width: 1),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: _enabled ? widget.onPressed : null,
              onHighlightChanged: (value) {
                if (_pressed != value) setState(() => _pressed = value);
              },
              splashColor: fg.withValues(alpha: 0.12),
              highlightColor: fg.withValues(alpha: 0.06),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                child: Row(
                  mainAxisSize:
                      widget.fullWidth ? MainAxisSize.max : MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.loading) ...[
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(fg),
                        ),
                      ),
                      const SizedBox(width: 10),
                    ] else if (widget.leadingIcon != null) ...[
                      Icon(widget.leadingIcon, size: 17, color: fg),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: Text(
                        widget.label,
                        textAlign: TextAlign.center,
                        style: AadhaTypography.buttonLabel(fg),
                      ),
                    ),
                    if (widget.trailingIcon != null && !widget.loading) ...[
                      const SizedBox(width: 8),
                      Icon(widget.trailingIcon, size: 17, color: fg),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    return widget.fullWidth ? SizedBox(width: double.infinity, child: child) : child;
  }
}

/// Editorial rounded bottom sheet following AADHA surface tokens.
Future<T?> showAadhaBottomSheet<T>({
  required BuildContext context,
  required String title,
  required Widget child,
}) {
  final palette = AadhaPalette.of(context);
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: palette.surfaceElevated,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AadhaTokens.radiusSheet),
      ),
    ),
    builder: (sheetContext) {
      final sheetPalette = AadhaPalette.of(sheetContext);
      return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          24 + MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: sheetPalette.borderStrong,
                  borderRadius: BorderRadius.circular(AadhaTokens.radiusPill),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: AadhaTypography.sectionTitle(sheetPalette)
                        .copyWith(fontSize: 17.5),
                  ),
                ),
                const SizedBox(width: 12),
                Semantics(
                  button: true,
                  label: 'Close',
                  child: Material(
                    color: sheetPalette.surfaceSubtle,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => Navigator.of(sheetContext).pop(),
                      child: SizedBox(
                        width: 44,
                        height: 44,
                        child: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: sheetPalette.ink,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      );
    },
  );
}

/// Reusable text field styled with AADHA design tokens for upcoming M2/M3 forms.
class AadhaTextField extends StatelessWidget {
  const AadhaTextField({
    super.key,
    required this.label,
    this.hintText,
    this.controller,
    this.onChanged,
    this.keyboardType,
    this.maxLines = 1,
    this.enabled = true,
  });

  final String label;
  final String? hintText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboardType;
  final int maxLines;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: AadhaTypography.eyebrow(palette),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          onChanged: onChanged,
          keyboardType: keyboardType,
          maxLines: maxLines,
          enabled: enabled,
          style: AadhaTypography.body(palette, color: palette.ink),
          cursorColor: palette.accent,
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: AadhaTypography.body(palette, color: palette.inkMuted),
            filled: true,
            fillColor: palette.surfaceElevated,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AadhaTokens.radiusControl),
              borderSide: BorderSide(color: palette.borderStrong),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AadhaTokens.radiusControl),
              borderSide: BorderSide(color: palette.accent, width: 1.5),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AadhaTokens.radiusControl),
              borderSide: BorderSide(color: palette.border),
            ),
          ),
        ),
      ],
    );
  }
}

/// Top navigation chrome with centered AADHA mark, title, 48dp back control,
/// and subtle 3-step progress indicator.
class AadhaNavHeader extends StatelessWidget {
  const AadhaNavHeader({
    super.key,
    required this.title,
    required this.onBack,
    this.stepIndex,
    this.totalSteps = 3,
    this.trailing,
  });

  final String title;
  final VoidCallback onBack;
  final int? stepIndex;
  final int totalSteps;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: 'Back',
            child: InkWell(
              borderRadius: BorderRadius.circular(AadhaTokens.radiusPill),
              onTap: onBack,
              child: SizedBox(
                width: AadhaTokens.minTouchTarget,
                height: AadhaTokens.minTouchTarget,
                child: Icon(
                  Icons.chevron_left_rounded,
                  size: 26,
                  color: palette.ink,
                ),
              ),
            ),
          ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const AadhaMark(size: 16, gap: 1.5),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        title,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.15,
                          color: palette.ink,
                        ),
                      ),
                    ),
                  ],
                ),
                if (stepIndex != null) ...[
                  const SizedBox(height: 5),
                  Semantics(
                    label: 'Step ${stepIndex! + 1} of $totalSteps',
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < totalSteps; i++) ...[
                          if (i > 0) const SizedBox(width: 4),
                          AnimatedContainer(
                            duration: disableAnimations
                                ? Duration.zero
                                : AadhaTokens.standardDuration,
                            curve: AadhaTokens.easeOutEditorial,
                            width: i == stepIndex ? 18 : 5,
                            height: 4,
                            decoration: BoxDecoration(
                              color: i <= stepIndex!
                                  ? palette.accent
                                  : palette.borderStrong,
                              borderRadius: BorderRadius.circular(
                                AadhaTokens.radiusPill,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(
            width: AadhaTokens.minTouchTarget,
            height: AadhaTokens.minTouchTarget,
            child: Center(child: trailing),
          ),
        ],
      ),
    );
  }
}

/// Animated shimmer skeleton rectangle respecting reduced motion.
class AadhaSkeletonBox extends StatefulWidget {
  const AadhaSkeletonBox({
    super.key,
    required this.height,
    this.width,
    this.radius = 12,
  });

  final double height;
  final double? width;
  final double radius;

  @override
  State<AadhaSkeletonBox> createState() => _AadhaSkeletonBoxState();
}

class _AadhaSkeletonBoxState extends State<AadhaSkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _controller.value = 0.5;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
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
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          if (disableAnimations) {
            return Container(
              width: widget.width,
              height: widget.height,
              decoration: BoxDecoration(
                color: palette.skeletonBase,
                borderRadius: BorderRadius.circular(widget.radius),
              ),
            );
          }

          final shift = _controller.value * 2.0 - 0.5;
          return Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.radius),
              gradient: LinearGradient(
                begin: Alignment(-1.5 + shift * 2, 0),
                end: Alignment(-0.5 + shift * 2, 0),
                colors: [
                  palette.skeletonBase,
                  palette.skeletonHighlight,
                  palette.skeletonBase,
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Smoothly displays formatted INR strings with tabular figures.
/// A null value immediately renders "Ask resident" — never zero.
class AadhaAnimatedAmount extends StatelessWidget {
  const AadhaAnimatedAmount({
    super.key,
    required this.amount,
    required this.semanticsLabel,
    this.fontSize = 24,
    this.color,
    this.unknownColor,
    this.unknownFallback = 'Ask resident',
  });

  final String? amount;
  final String semanticsLabel;
  final double fontSize;
  final Color? color;
  final Color? unknownColor;
  final String unknownFallback;

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);
    final isUnknown = amount == null;
    final display = amount ?? unknownFallback;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return Semantics(
      label: '$semanticsLabel: $display',
      child: ExcludeSemantics(
        child: AnimatedSwitcher(
          duration:
              disableAnimations ? Duration.zero : AadhaTokens.standardDuration,
          switchInCurve: AadhaTokens.easeOutEditorial,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.14),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          child: Text(
            display,
            key: ValueKey(display),
            style: AadhaTypography.amount(
              palette,
              size: fontSize,
              isUnknown: isUnknown,
              color: isUnknown ? (unknownColor ?? palette.inkMuted) : color,
            ),
          ),
        ),
      ),
    );
  }
}

/// Sticky bottom action dock with hairline divider and safe-area padding.
class AadhaActionDock extends StatelessWidget {
  const AadhaActionDock({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: palette.background.withValues(alpha: 0.94),
        border: Border(top: BorderSide(color: palette.border)),
      ),
      padding: EdgeInsets.fromLTRB(
        AadhaTokens.pagePadding,
        14,
        AadhaTokens.pagePadding,
        16 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
  }
}

