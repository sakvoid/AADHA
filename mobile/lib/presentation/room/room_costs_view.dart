import 'package:flutter/material.dart';
import 'package:shared_living/contracts/room_ui.dart';

import '../components/aadha_primitives.dart';
import '../theme/aadha_theme.dart';

enum _CostTab { monthly, upfront }

/// M1 expense breakdown screen separating recurring monthly items from one-time
/// move-in cash, with animated segmented tabs, expandable sections, and null safety.
class RoomCostsView extends StatefulWidget {
  const RoomCostsView({
    super.key,
    required this.state,
    required this.onAction,
  });

  final RoomUi state;
  final ValueChanged<RoomAction> onAction;

  @override
  State<RoomCostsView> createState() => _RoomCostsViewState();
}

class _RoomCostsViewState extends State<RoomCostsView> {
  _CostTab _activeTab = _CostTab.monthly;
  bool _monthlyOpen = true;
  bool _upfrontOpen = true;

  void _selectTab(_CostTab tab) {
    setState(() {
      _activeTab = tab;
      if (tab == _CostTab.monthly) {
        _monthlyOpen = true;
      } else {
        _upfrontOpen = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);
    final state = widget.state;

    final monthlySection = _CostGroupSection(
      title: 'Monthly recurring',
      subtitle: 'Expected every month per person',
      accentColor: _activeTab == _CostTab.monthly ? palette.accent : palette.sage,
      items: state.monthlyItems,
      total: state.monthly,
      totalLabel: 'Monthly total',
      open: _monthlyOpen,
      onToggle: () => setState(() => _monthlyOpen = !_monthlyOpen),
      showShareBars: _activeTab == _CostTab.monthly,
    );

    final upfrontSection = _CostGroupSection(
      title: 'Cash to move in',
      subtitle: 'Paid once before or on move-in',
      accentColor: _activeTab == _CostTab.upfront ? palette.accent : palette.sage,
      items: state.upfrontItems,
      total: state.moveIn,
      totalLabel: 'Move-in total',
      open: _upfrontOpen,
      onToggle: () => setState(() => _upfrontOpen = !_upfrontOpen),
      showShareBars: _activeTab == _CostTab.upfront,
      footnote: 'First month is already included above — never counted twice.',
    );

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
                  '${state.place} · PER PERSON'.toUpperCase(),
                  style: AadhaTypography.eyebrow(palette),
                ),
                const SizedBox(height: 6),
                Text(
                  'Cost breakdown',
                  style: AadhaTypography.displaySerif(palette, size: 30),
                ),
                const SizedBox(height: 6),
                Text(
                  'Recurring monthly bills and one-time move-in cash, kept separate.',
                  style: AadhaTypography.body(palette),
                ),
                const SizedBox(height: 20),

                // Segmented switcher
                _SegmentedCostTabs(
                  activeTab: _activeTab,
                  monthlyTotal: state.monthly,
                  moveInTotal: state.moveIn,
                  onSelect: _selectTab,
                ),
                const SizedBox(height: 20),

                // Put active tab's section first while keeping both expandable
                if (_activeTab == _CostTab.monthly) ...[
                  monthlySection,
                  const SizedBox(height: 18),
                  upfrontSection,
                ] else ...[
                  upfrontSection,
                  const SizedBox(height: 18),
                  monthlySection,
                ],
                const SizedBox(height: 18),

                // Transparent unknown-item notice
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: state.moveIn == null
                        ? palette.warningBackground
                        : palette.sageTint,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 1),
                        child: Icon(
                          Icons.info_outline_rounded,
                          size: 16,
                          color: state.moveIn == null
                              ? palette.warningInk
                              : palette.sageInk,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          state.moveIn == null
                              ? 'One or more move-in items are unconfirmed. Both the missing item and move-in total display “Ask resident” until confirmed — never ₹0.'
                              : 'All amounts shown are per person in INR rupees. Genuine ₹0 charges are displayed explicitly as ₹0.',
                          style: AadhaTypography.caption(
                            palette,
                            color: state.moveIn == null
                                ? palette.warningInk
                                : palette.sageInk,
                          ),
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

        AadhaActionDock(
          children: [
            if (state.canInvite)
              AadhaButton(
                label: 'Invite a flatmate',
                variant: AadhaButtonVariant.primary,
                onPressed: () => widget.onAction(RoomAction.reviewInvite),
              )
            else
              AadhaButton(
                label: 'Back to summary',
                variant: AadhaButtonVariant.secondary,
                onPressed: () => widget.onAction(RoomAction.back),
              ),
          ],
        ),
      ],
    );
  }
}

class _SegmentedCostTabs extends StatelessWidget {
  const _SegmentedCostTabs({
    required this.activeTab,
    required this.monthlyTotal,
    required this.moveInTotal,
    required this.onSelect,
  });

  final _CostTab activeTab;
  final String? monthlyTotal;
  final String? moveInTotal;
  final ValueChanged<_CostTab> onSelect;

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    final textScale = MediaQuery.textScalerOf(context).scale(1);

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: palette.surfaceSubtle,
        borderRadius: BorderRadius.circular(16),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stack = constraints.maxWidth < 280 || textScale > 1.55;
          final monthlyTile = _SegmentTile(
            label: 'MONTHLY',
            amount: monthlyTotal,
            selected: activeTab == _CostTab.monthly,
            palette: palette,
            disableAnimations: disableAnimations,
            onTap: () => onSelect(_CostTab.monthly),
          );
          final moveInTile = _SegmentTile(
            label: 'MOVE-IN',
            amount: moveInTotal,
            selected: activeTab == _CostTab.upfront,
            palette: palette,
            disableAnimations: disableAnimations,
            onTap: () => onSelect(_CostTab.upfront),
          );
          if (stack) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                monthlyTile,
                const SizedBox(height: 4),
                moveInTile,
              ],
            );
          }
          return Row(
            children: [
              Expanded(child: monthlyTile),
              const SizedBox(width: 4),
              Expanded(child: moveInTile),
            ],
          );
        },
      ),
    );
  }
}

class _SegmentTile extends StatelessWidget {
  const _SegmentTile({
    required this.label,
    required this.amount,
    required this.selected,
    required this.palette,
    required this.disableAnimations,
    required this.onTap,
  });

  final String label;
  final String? amount;
  final bool selected;
  final AadhaPalette palette;
  final bool disableAnimations;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isUnknown = amount == null;
    return Semantics(
      button: true,
      selected: selected,
      label: '$label: ${amount ?? 'Ask resident'}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: AnimatedContainer(
            duration:
                disableAnimations ? Duration.zero : AadhaTokens.standardDuration,
            curve: AadhaTokens.easeOutEditorial,
            constraints:
                const BoxConstraints(minHeight: AadhaTokens.minTouchTarget),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? palette.surfaceElevated : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected ? palette.border : Colors.transparent,
              ),
            ),
            child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AadhaTypography.monoMeta(
                  palette,
                  size: 10.5,
                  color: selected ? palette.ink : palette.inkMuted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                amount ?? 'Ask resident',
                textAlign: TextAlign.center,
                style: AadhaTypography.amount(
                  palette,
                  size: 15,
                  isUnknown: isUnknown,
                  color: isUnknown
                      ? palette.inkMuted
                      : (selected ? palette.ink : palette.inkSecondary),
                ),
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}

class _CostGroupSection extends StatelessWidget {
  const _CostGroupSection({
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.items,
    required this.total,
    required this.totalLabel,
    required this.open,
    required this.onToggle,
    required this.showShareBars,
    this.footnote,
  });

  final String title;
  final String subtitle;
  final Color accentColor;
  final List<CostLine> items;
  final String? total;
  final String totalLabel;
  final bool open;
  final VoidCallback onToggle;
  final bool showShareBars;
  final String? footnote;

  /// Parses integer rupees solely for visual proportion bar widths.
  /// Displayed strings and totals always remain the exact contract values.
  double? _parseForVisualBar(String? formatted) {
    if (formatted == null) return null;
    final digits = formatted.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return null;
    return double.tryParse(digits);
  }

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final parsedTotal = _parseForVisualBar(total);

    return Container(
      padding: const EdgeInsets.only(top: 14),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: palette.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onToggle,
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(minHeight: AadhaTokens.minTouchTarget),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: accentColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: AadhaTypography.sectionTitle(palette),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            subtitle,
                            style: AadhaTypography.caption(palette),
                          ),
                        ],
                      ),
                    ),
                    AnimatedRotation(
                      turns: open ? 0.5 : 0.0,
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
            duration:
                disableAnimations ? Duration.zero : AadhaTokens.standardDuration,
            curve: AadhaTokens.easeOutEditorial,
            alignment: Alignment.topCenter,
            child: !open
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final item in items) ...[
                          _CostItemRow(
                            item: item,
                            palette: palette,
                            accentColor: accentColor,
                            ratio: (showShareBars &&
                                    parsedTotal != null &&
                                    parsedTotal > 0)
                                ? ((_parseForVisualBar(item.amount) ?? -1) >= 0
                                    ? ((_parseForVisualBar(item.amount)! /
                                            parsedTotal)
                                        .clamp(0.04, 1.0))
                                    : null)
                                : null,
                            disableAnimations: disableAnimations,
                          ),
                          const SizedBox(height: 14),
                        ],

                        // Authoritative total row
                        Container(
                          padding: const EdgeInsets.only(top: 14),
                          decoration: BoxDecoration(
                            border: Border(
                              top: BorderSide(color: palette.borderStrong),
                            ),
                          ),
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                final stackTotal = constraints.maxWidth < 260 ||
                                    MediaQuery.textScalerOf(context).scale(1) >
                                        1.65;
                                final labelText = Text(
                                  totalLabel,
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w600,
                                    color: palette.ink,
                                  ),
                                );
                                final amountText = AadhaAnimatedAmount(
                                  amount: total,
                                  semanticsLabel: totalLabel,
                                  fontSize: 21,
                                );
                                if (stackTotal) {
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      labelText,
                                      const SizedBox(height: 4),
                                      amountText,
                                    ],
                                  );
                                }
                                return Row(
                                  crossAxisAlignment: CrossAxisAlignment.baseline,
                                  textBaseline: TextBaseline.alphabetic,
                                  children: [
                                    Expanded(child: labelText),
                                    const SizedBox(width: 12),
                                    Flexible(child: amountText),
                                  ],
                                );
                              },
                            ),
                        ),

                        if (footnote != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            footnote!,
                            style: AadhaTypography.caption(palette),
                          ),
                        ],
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _CostItemRow extends StatelessWidget {
  const _CostItemRow({
    required this.item,
    required this.palette,
    required this.accentColor,
    required this.ratio,
    required this.disableAnimations,
  });

  final CostLine item;
  final AadhaPalette palette;
  final Color accentColor;
  final double? ratio;
  final bool disableAnimations;

  @override
  Widget build(BuildContext context) {
    final isUnknown = item.amount == null;
    final display = item.amount ?? 'Ask resident';

    return Semantics(
      label: '${item.label}: $display',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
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
                  display,
                  style: AadhaTypography.amount(
                    palette,
                    size: 15,
                    isUnknown: isUnknown,
                    color: isUnknown ? palette.warningInk : palette.ink,
                  ),
                ),
              ],
            ),
            if (ratio != null) ...[
              const SizedBox(height: 7),
              ClipRRect(
                borderRadius: BorderRadius.circular(AadhaTokens.radiusPill),
                child: Container(
                  height: 4,
                  width: double.infinity,
                  color: palette.surfaceSubtle,
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: ratio,
                    child: AnimatedContainer(
                      duration: disableAnimations
                          ? Duration.zero
                          : AadhaTokens.slowDuration,
                      curve: AadhaTokens.easeOutEditorial,
                      color: accentColor,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
