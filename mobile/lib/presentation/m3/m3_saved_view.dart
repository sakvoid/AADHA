import 'package:flutter/material.dart';
import 'package:shared_living/contracts/m3_discovery.dart';

import '../components/aadha_primitives.dart';
import '../theme/aadha_theme.dart';
import 'm3_formatting.dart';
import 'm3_listing_card.dart';

/// Saved rooms view with dignified unavailable rows (hiding raw IDs),
/// duplicate-tap save guards, and safe two-room local comparison.
class M3SavedView extends StatefulWidget {
  const M3SavedView({
    super.key,
    required this.state,
    required this.onAction,
  });

  final M3UiState state;
  final ValueChanged<M3ActionEvent> onAction;

  @override
  State<M3SavedView> createState() => _M3SavedViewState();
}

class _M3SavedViewState extends State<M3SavedView> {
  final List<String> _selectedIds = [];
  bool _compareMode = false;
  bool _showingComparison = false;

  @override
  void didUpdateWidget(covariant M3SavedView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final availableIds = widget.state.savedListings.map((e) => e.id).toSet();
    _selectedIds.removeWhere((id) => !availableIds.contains(id));
    if (_selectedIds.length < 2) {
      _showingComparison = false;
    }
    if (widget.state.savedListings.length < 2) {
      _compareMode = false;
    }
  }

  void _toggleSelection(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else if (_selectedIds.length < 2) {
        _selectedIds.add(id);
      } else {
        _selectedIds
          ..removeAt(0)
          ..add(id);
      }
    });
  }

  List<M3ListingCard> get _selectedCards {
    final byId = {for (final c in widget.state.savedListings) c.id: c};
    return [
      for (final id in _selectedIds)
        if (byId[id] != null) byId[id]!,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);
    final saved = widget.state.savedListings;
    final unavailableIds = widget.state.unavailableSavedIds;
    final selectedCards = _selectedCards;

    if (_showingComparison && selectedCards.length == 2) {
      return _SavedComparisonView(
        left: selectedCards[0],
        right: selectedCards[1],
        onClose: () => setState(() => _showingComparison = false),
        onOpenListing: (id) => widget.onAction(
          M3ActionEvent(M3Action.openListing, listingId: id),
        ),
      );
    }

    final nothingSavedAtAll = saved.isEmpty && unavailableIds.isEmpty;
    if (widget.state.status == M3Status.empty && nothingSavedAtAll ||
        nothingSavedAtAll) {
      return LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight:
                    (constraints.maxHeight - 64).clamp(0, double.infinity),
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
                        const M3HomeMotif(size: 64),
                        const SizedBox(height: 22),
                        Text(
                          'YOUR SHORTLIST',
                          style: AadhaTypography.eyebrow(palette),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          M3Strings.emptySavedTitle,
                          style: AadhaTypography.displaySerif(
                            palette,
                            size: 30,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          widget.state.feedback ??
                              'Bookmark rooms in Discover to keep them here and compare two side by side.',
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
                      label: 'Back to Discover',
                      variant: AadhaButtonVariant.secondary,
                      onPressed: () => widget.onAction(
                        const M3ActionEvent(M3Action.back),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    }

    final headerLabel = saved.isNotEmpty
        ? '${saved.length} SAVED ${saved.length == 1 ? 'ROOM' : 'ROOMS'}'
        : '${unavailableIds.length} UNAVAILABLE ${unavailableIds.length == 1 ? 'ROOM' : 'ROOMS'}';

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AadhaTokens.pagePadding,
            4,
            AadhaTokens.pagePadding,
            10,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  headerLabel,
                  style: AadhaTypography.eyebrow(palette),
                ),
              ),
              if (saved.length >= 2)
                TextButton(
                  onPressed: () => setState(() {
                    _compareMode = !_compareMode;
                    if (!_compareMode) _selectedIds.clear();
                  }),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 44),
                    foregroundColor: palette.accent,
                  ),
                  child: Text(
                    _compareMode ? 'Done' : 'Compare 2',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (widget.state.feedback != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AadhaTokens.pagePadding,
              0,
              AadhaTokens.pagePadding,
              10,
            ),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
              decoration: BoxDecoration(
                color: palette.surfaceSubtle,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                widget.state.feedback!,
                style: AadhaTypography.caption(
                  palette,
                  color: palette.inkSecondary,
                ),
              ),
            ),
          ),
        if (_compareMode)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AadhaTokens.pagePadding,
              0,
              AadhaTokens.pagePadding,
              10,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                _selectedIds.length == 2
                    ? 'Two rooms selected — ready to compare.'
                    : 'Choose 2 rooms (${_selectedIds.length}/2 selected).',
                style: AadhaTypography.caption(
                  palette,
                  color: palette.inkSecondary,
                ),
              ),
            ),
          ),
        Expanded(
          child: ListView(
            key: const PageStorageKey('aadha_m3_saved_feed'),
            padding: EdgeInsets.fromLTRB(
              AadhaTokens.pagePadding,
              2,
              AadhaTokens.pagePadding,
              24 + (_compareMode ? 0 : MediaQuery.paddingOf(context).bottom),
            ),
            children: [
              for (final card in saved) ...[
                Builder(
                  builder: (context) {
                    final isSelected = _selectedIds.contains(card.id);
                    final isSaving = widget.state.savingIds.contains(card.id);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: M3ListingCardTile(
                        card: card,
                        isSaved: true,
                        isSaving: isSaving,
                        selectionMode: _compareMode,
                        isSelectedForCompare: isSelected,
                        onToggleCompare: () => _toggleSelection(card.id),
                        onOpen: () => widget.onAction(
                          M3ActionEvent(
                            M3Action.openListing,
                            listingId: card.id,
                          ),
                        ),
                        onToggleSave: () {
                          if (isSaving) return;
                          widget.onAction(
                            M3ActionEvent(
                              M3Action.unsaveListing,
                              listingId: card.id,
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ],
              if (unavailableIds.isNotEmpty) ...[
                if (saved.isNotEmpty) const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    'NO LONGER AVAILABLE',
                    style: AadhaTypography.eyebrow(palette),
                  ),
                ),
                for (final id in unavailableIds) ...[
                  _UnavailableSavedRow(
                    isRemoving: widget.state.savingIds.contains(id),
                    palette: palette,
                    onRemove: () {
                      if (widget.state.savingIds.contains(id)) return;
                      widget.onAction(
                        M3ActionEvent(M3Action.unsaveListing, listingId: id),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ],
          ),
        ),
        if (_compareMode)
          AadhaActionDock(
            children: [
              AadhaButton(
                label: _selectedIds.length == 2
                    ? 'Compare these 2 rooms'
                    : 'Select ${2 - _selectedIds.length} more to compare',
                variant: AadhaButtonVariant.primary,
                onPressed: _selectedIds.length == 2
                    ? () => setState(() => _showingComparison = true)
                    : null,
              ),
            ],
          ),
      ],
    );
  }
}

class _UnavailableSavedRow extends StatelessWidget {
  const _UnavailableSavedRow({
    required this.isRemoving,
    required this.palette,
    required this.onRemove,
  });

  final bool isRemoving;
  final AadhaPalette palette;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: palette.surfaceSubtle,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final textScale = MediaQuery.textScalerOf(context).scale(1);
          final stack = constraints.maxWidth < 280 || textScale > 1.5;
          final icon = Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: palette.background,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.visibility_off_outlined,
              size: 18,
              color: palette.inkMuted,
            ),
          );
          final message = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Saved room unavailable',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: palette.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'This listing was closed or is no longer visible.',
                style: AadhaTypography.caption(palette),
              ),
            ],
          );
          final action = isRemoving
              ? Padding(
                  padding: const EdgeInsets.all(10),
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(palette.inkSecondary),
                    ),
                  ),
                )
              : TextButton(
                  onPressed: onRemove,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 44),
                    foregroundColor: palette.accent,
                  ),
                  child: const Text(
                    'Remove',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
          if (stack) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    icon,
                    const SizedBox(width: 12),
                    Expanded(child: message),
                  ],
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: action,
                ),
              ],
            );
          }
          return Row(
            children: [
              icon,
              const SizedBox(width: 12),
              Expanded(child: message),
              const SizedBox(width: 8),
              action,
            ],
          );
        },
      ),
    );
  }
}

class _SavedComparisonView extends StatelessWidget {
  const _SavedComparisonView({
    required this.left,
    required this.right,
    required this.onClose,
    required this.onOpenListing,
  });

  final M3ListingCard left;
  final M3ListingCard right;
  final VoidCallback onClose;
  final ValueChanged<String> onOpenListing;

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final monthlyDiff =
        M3Formatting.formatDifference(left.monthlyPaise, right.monthlyPaise);
    final moveInDiff =
        M3Formatting.formatDifference(left.moveInPaise, right.moveInPaise);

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
            child: LayoutBuilder(
              builder: (context, constraints) {
                final stacked =
                    constraints.maxWidth < 340 || textScale > 1.35;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SIDE-BY-SIDE CHECK',
                      style: AadhaTypography.eyebrow(
                        palette,
                        color: palette.accent,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Compare before you decide.',
                      style: AadhaTypography.displaySerif(palette, size: 28),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Differences are calculated only when both amounts are known. No room is ranked above another.',
                      style: AadhaTypography.caption(
                        palette,
                        color: palette.inkSecondary,
                      ),
                    ),
                    const SizedBox(height: 20),

                    _ComparisonRow(
                      label: 'ROOM',
                      stacked: stacked,
                      palette: palette,
                      leftWidget: _RoomTitleCell(
                        card: left,
                        palette: palette,
                        onOpen: () => onOpenListing(left.id),
                      ),
                      rightWidget: _RoomTitleCell(
                        card: right,
                        palette: palette,
                        onOpen: () => onOpenListing(right.id),
                      ),
                    ),
                    _ComparisonRow(
                      label: M3Strings.eachMonth.toUpperCase(),
                      stacked: stacked,
                      palette: palette,
                      diffNote: monthlyDiff,
                      leftWidget: _AmountCell(
                        paise: left.monthlyPaise,
                        palette: palette,
                      ),
                      rightWidget: _AmountCell(
                        paise: right.monthlyPaise,
                        palette: palette,
                      ),
                    ),
                    _ComparisonRow(
                      label: M3Strings.toMoveIn.toUpperCase(),
                      stacked: stacked,
                      palette: palette,
                      diffNote: moveInDiff,
                      leftWidget: _AmountCell(
                        paise: left.moveInPaise,
                        palette: palette,
                      ),
                      rightWidget: _AmountCell(
                        paise: right.moveInPaise,
                        palette: palette,
                      ),
                    ),
                    _ComparisonRow(
                      label: 'MOVE-IN DATE',
                      stacked: stacked,
                      palette: palette,
                      leftWidget: Text(
                        M3Formatting.formatDate(left.availableFrom),
                        style: AadhaTypography.body(palette, color: palette.ink),
                      ),
                      rightWidget: Text(
                        M3Formatting.formatDate(right.availableFrom),
                        style: AadhaTypography.body(palette, color: palette.ink),
                      ),
                    ),
                    _ComparisonRow(
                      label: 'HOUSEHOLD',
                      stacked: stacked,
                      palette: palette,
                      leftWidget: Text(
                        '${M3Formatting.residentsSummary(left.residents)}\nBy ${left.ownerAlias}',
                        style: AadhaTypography.caption(
                          palette,
                          color: palette.ink,
                        ),
                      ),
                      rightWidget: Text(
                        '${M3Formatting.residentsSummary(right.residents)}\nBy ${right.ownerAlias}',
                        style: AadhaTypography.caption(
                          palette,
                          color: palette.ink,
                        ),
                      ),
                    ),
                    _ComparisonRow(
                      label: 'DETAILS STATUS',
                      stacked: stacked,
                      palette: palette,
                      leftWidget: _StatusCell(
                        matchStatus: left.matchStatus,
                        palette: palette,
                      ),
                      rightWidget: _StatusCell(
                        matchStatus: right.matchStatus,
                        palette: palette,
                      ),
                    ),
                    _ComparisonRow(
                      label: 'DISCUSSION TOPICS',
                      stacked: stacked,
                      palette: palette,
                      showDivider: false,
                      leftWidget: _ReasonsCell(
                        reasons: left.matchReasons,
                        palette: palette,
                      ),
                      rightWidget: _ReasonsCell(
                        reasons: right.matchReasons,
                        palette: palette,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        AadhaActionDock(
          children: [
            AadhaButton(
              label: 'Back to saved rooms',
              variant: AadhaButtonVariant.secondary,
              onPressed: onClose,
            ),
          ],
        ),
      ],
    );
  }
}

class _ComparisonRow extends StatelessWidget {
  const _ComparisonRow({
    required this.label,
    required this.stacked,
    required this.palette,
    required this.leftWidget,
    required this.rightWidget,
    this.diffNote,
    this.showDivider = true,
  });

  final String label;
  final bool stacked;
  final AadhaPalette palette;
  final Widget leftWidget;
  final Widget rightWidget;
  final String? diffNote;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: showDivider
          ? BoxDecoration(
              border: Border(bottom: BorderSide(color: palette.border)),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: AadhaTypography.monoMeta(palette, size: 10),
                ),
              ),
              if (diffNote != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: palette.surfaceSubtle,
                    borderRadius: BorderRadius.circular(AadhaTokens.radiusPill),
                  ),
                  child: Text(
                    diffNote!,
                    style: AadhaTypography.monoMeta(
                      palette,
                      size: 9.5,
                      color: palette.inkSecondary,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (stacked)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                leftWidget,
                const SizedBox(height: 10),
                Divider(height: 1, color: palette.border),
                const SizedBox(height: 10),
                rightWidget,
              ],
            )
          else
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: leftWidget),
                  Container(
                    width: 1,
                    margin: const EdgeInsets.symmetric(horizontal: 12),
                    color: palette.border,
                  ),
                  Expanded(child: rightWidget),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _RoomTitleCell extends StatelessWidget {
  const _RoomTitleCell({
    required this.card,
    required this.palette,
    required this.onOpen,
  });

  final M3ListingCard card;
  final AadhaPalette palette;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            card.locality,
            style: AadhaTypography.sectionTitle(palette).copyWith(fontSize: 15),
          ),
          Text(
            M3Formatting.formatRoomType(card.roomType),
            style: AadhaTypography.caption(palette),
          ),
        ],
      ),
    );
  }
}

class _AmountCell extends StatelessWidget {
  const _AmountCell({required this.paise, required this.palette});

  final int? paise;
  final AadhaPalette palette;

  @override
  Widget build(BuildContext context) {
    final isUnknown = paise == null;
    return Text(
      M3Formatting.formatPaise(paise),
      style: AadhaTypography.amount(
        palette,
        size: 18,
        isUnknown: isUnknown,
        color: isUnknown ? palette.warningInk : palette.ink,
      ),
    );
  }
}

class _StatusCell extends StatelessWidget {
  const _StatusCell({required this.matchStatus, required this.palette});

  final String matchStatus;
  final AadhaPalette palette;

  @override
  Widget build(BuildContext context) {
    final needsDetails = matchStatus == 'needs_details';
    return Text(
      needsDetails ? M3Strings.worthAsking : 'Details supplied',
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: needsDetails ? palette.warningInk : palette.sageInk,
      ),
    );
  }
}

class _ReasonsCell extends StatelessWidget {
  const _ReasonsCell({required this.reasons, required this.palette});

  final List<String> reasons;
  final AadhaPalette palette;

  @override
  Widget build(BuildContext context) {
    if (reasons.isEmpty) {
      return Text(
        'None listed',
        style: AadhaTypography.caption(palette),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final r in reasons)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              '· ${M3Formatting.formatReason(r).label}',
              style: AadhaTypography.caption(
                palette,
                color: palette.inkSecondary,
              ),
            ),
          ),
      ],
    );
  }
}
