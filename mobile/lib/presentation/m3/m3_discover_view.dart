import 'package:flutter/material.dart';
import 'package:shared_living/contracts/m3_discovery.dart';

import '../components/aadha_mark.dart';
import '../components/aadha_primitives.dart';
import '../theme/aadha_theme.dart';
import 'm3_formatting.dart';
import 'm3_listing_card.dart';
import 'm3_sheets.dart';

/// Nationwide destination-based discovery feed.
/// Holds a live [ValueNotifier] so open destination picker sheets update
/// dynamically when server search results arrive via `searchDestinations`.
class M3DiscoverView extends StatefulWidget {
  const M3DiscoverView({
    super.key,
    required this.state,
    required this.onAction,
  });

  final M3UiState state;
  final ValueChanged<M3ActionEvent> onAction;

  @override
  State<M3DiscoverView> createState() => _M3DiscoverViewState();
}

class _M3DiscoverViewState extends State<M3DiscoverView> {
  late final ValueNotifier<M3DestinationSheetData> _destinationSheetData;

  @override
  void initState() {
    super.initState();
    _destinationSheetData = ValueNotifier(_buildSheetData());
  }

  @override
  void didUpdateWidget(covariant M3DiscoverView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _destinationSheetData.value = _buildSheetData();
  }

  @override
  void dispose() {
    _destinationSheetData.dispose();
    super.dispose();
  }

  M3DestinationSheetData _buildSheetData() {
    return M3DestinationSheetData(
      locations: widget.state.locations,
      searching: widget.state.searchingLocations,
      selectedCity: widget.state.filters.city,
      selectedStateCode: widget.state.filters.stateCode,
    );
  }

  M3LocationChoice? get _activeLocation {
    final city = widget.state.filters.city;
    if (city == null || city.isEmpty) return null;
    for (final loc in widget.state.locations) {
      if (loc.city.toLowerCase() == city.toLowerCase() &&
          (widget.state.filters.stateCode == null ||
              loc.stateCode == widget.state.filters.stateCode)) {
        return loc;
      }
    }
    return null;
  }

  String get _destinationLabel {
    final city = widget.state.filters.city;
    if (city == null || city.isEmpty) return 'Anywhere in India';
    final stateCode = widget.state.filters.stateCode;
    final base = (stateCode != null && stateCode.isNotEmpty)
        ? M3Formatting.formatCityWithState(city, stateCode)
        : city;
    final locality = widget.state.filters.locality;
    if (locality != null && locality.isNotEmpty) return '$locality · $base';
    return base;
  }

  void _openDestinationPicker() {
    _destinationSheetData.value = _buildSheetData();
    showM3DestinationSheet(
      context: context,
      dataListenable: _destinationSheetData,
      onSearch: (query) => widget.onAction(
        M3ActionEvent(M3Action.searchDestinations, query: query),
      ),
      onChoose: (loc) => widget.onAction(
        M3ActionEvent(M3Action.chooseDestination, location: loc),
      ),
    );
  }

  void _openFilterSheet() {
    showM3FilterSheet(
      context: context,
      initialFilters: widget.state.filters,
      locations: widget.state.locations,
      onApply: (next) => widget.onAction(
        M3ActionEvent(M3Action.applyFilters, filters: next),
      ),
    );
  }

  void _clearLimits() {
    widget.onAction(
      M3ActionEvent(
        M3Action.applyFilters,
        filters: M3Filters(
          city: widget.state.filters.city,
          stateCode: widget.state.filters.stateCode,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final palette = AadhaPalette.of(context);
    final activeLoc = _activeLocation;
    final filterCount = M3Formatting.countActiveFilters(state.filters);
    final savedIds = state.savedListings.map((e) => e.id).toSet();
    final isEmpty = state.status == M3Status.empty || state.listings.isEmpty;

    return Column(
      children: [
        // Compact destination & filters header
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
                child: Semantics(
                  button: true,
                  label: 'Destination: $_destinationLabel. Tap to change.',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AadhaTokens.radiusPill),
                    onTap: _openDestinationPicker,
                    child: Container(
                      constraints: const BoxConstraints(
                        minHeight: AadhaTokens.minTouchTarget,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: palette.surfaceElevated,
                        borderRadius:
                            BorderRadius.circular(AadhaTokens.radiusPill),
                        border: Border.all(color: palette.borderStrong),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 18,
                            color: palette.accent,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _destinationLabel,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: palette.ink,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 18,
                            color: palette.inkMuted,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Semantics(
                button: true,
                label: filterCount > 0
                    ? 'Filters, $filterCount active'
                    : 'Filters',
                child: InkWell(
                  borderRadius: BorderRadius.circular(AadhaTokens.radiusPill),
                  onTap: _openFilterSheet,
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: AadhaTokens.minTouchTarget,
                      minHeight: AadhaTokens.minTouchTarget,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: filterCount > 0
                          ? palette.ink
                          : palette.surfaceElevated,
                      borderRadius:
                          BorderRadius.circular(AadhaTokens.radiusPill),
                      border: Border.all(
                        color: filterCount > 0
                            ? palette.ink
                            : palette.borderStrong,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.tune_rounded,
                          size: 18,
                          color: filterCount > 0
                              ? palette.background
                              : palette.ink,
                        ),
                        if (filterCount > 0) ...[
                          const SizedBox(width: 5),
                          Text(
                            '$filterCount',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                              color: palette.background,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Main feed or empty state
        Expanded(
          child: isEmpty
              ? _DiscoverEmptyState(
                  state: state,
                  hasActiveFilters: filterCount > 0,
                  onEditFilters: _openFilterSheet,
                  onClearFilters: _clearLimits,
                  palette: palette,
                )
              : ListView.builder(
                  key: const PageStorageKey('aadha_m3_discover_feed'),
                  padding: EdgeInsets.fromLTRB(
                    AadhaTokens.pagePadding,
                    4,
                    AadhaTokens.pagePadding,
                    28 + MediaQuery.paddingOf(context).bottom,
                  ),
                  itemCount: state.listings.length + 2,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return _FeedHeaderBlock(
                        state: state,
                        activeLocation: activeLoc,
                        filterCount: filterCount,
                        palette: palette,
                        onClearFilters: _clearLimits,
                      );
                    }

                    if (index == state.listings.length + 1) {
                      if (state.nextCursor == null) {
                        return const Padding(
                          padding: EdgeInsets.only(top: 18, bottom: 8),
                          child: AadhaHalvesRule(),
                        );
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: 8, bottom: 12),
                        child: AadhaButton(
                          label: state.loadingMore
                              ? 'Loading more rooms…'
                              : 'Load more rooms',
                          variant: AadhaButtonVariant.outline,
                          loading: state.loadingMore,
                          onPressed: state.loadingMore
                              ? null
                              : () => widget.onAction(
                                    const M3ActionEvent(M3Action.loadMore),
                                  ),
                        ),
                      );
                    }

                    final card = state.listings[index - 1];
                    final isSaved = savedIds.contains(card.id);
                    final isSaving = state.savingIds.contains(card.id);

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: M3ListingCardTile(
                        card: card,
                        isSaved: isSaved,
                        isSaving: isSaving,
                        isFeatured: index == 1,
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
                              isSaved
                                  ? M3Action.unsaveListing
                                  : M3Action.saveListing,
                              listingId: card.id,
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _FeedHeaderBlock extends StatelessWidget {
  const _FeedHeaderBlock({
    required this.state,
    required this.activeLocation,
    required this.filterCount,
    required this.palette,
    required this.onClearFilters,
  });

  final M3UiState state;
  final M3LocationChoice? activeLocation;
  final int filterCount;
  final AadhaPalette palette;
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    final loc = activeLocation;
    final showNeedsDetails = state.status == M3Status.needsDetails;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (loc != null && loc.assistedReviewAvailable) ...[
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
            decoration: BoxDecoration(
              color: palette.sageTint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.verified_outlined,
                  size: 16,
                  color: palette.sageInk,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Assisted room review is available in ${loc.city}. Discovery stays open nationwide.',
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
        if (showNeedsDetails) ...[
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
            decoration: BoxDecoration(
              color: palette.warningBackground,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.help_outline_rounded,
                  size: 16,
                  color: palette.warningInk,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Some listings need a few more details confirmed before you decide.',
                    style: AadhaTypography.caption(
                      palette,
                      color: palette.warningInk,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (state.feedback != null) ...[
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
            decoration: BoxDecoration(
              color: palette.surfaceSubtle,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              state.feedback!,
              style: AadhaTypography.caption(
                palette,
                color: palette.inkSecondary,
              ),
            ),
          ),
        ],
        Padding(
          padding: const EdgeInsets.only(bottom: 10, top: 2),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${state.listings.length} ${state.listings.length == 1 ? 'ROOM' : 'ROOMS'} SHOWN',
                  style: AadhaTypography.eyebrow(palette),
                ),
              ),
              if (filterCount > 0)
                TextButton(
                  onPressed: onClearFilters,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 36),
                    foregroundColor: palette.accent,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: const Text(
                    'Clear limits',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DiscoverEmptyState extends StatelessWidget {
  const _DiscoverEmptyState({
    required this.state,
    required this.hasActiveFilters,
    required this.onEditFilters,
    required this.onClearFilters,
    required this.palette,
  });

  final M3UiState state;
  final bool hasActiveFilters;
  final VoidCallback onEditFilters;
  final VoidCallback onClearFilters;
  final AadhaPalette palette;

  @override
  Widget build(BuildContext context) {
    final limitSummary = <String>[
      if (state.filters.city != null) state.filters.city!,
      if (state.filters.monthlyCeilingPaise != null)
        'under ${M3Formatting.formatPaise(state.filters.monthlyCeilingPaise)}/mo',
      if (state.filters.upfrontCeilingPaise != null)
        'under ${M3Formatting.formatPaise(state.filters.upfrontCeilingPaise)} upfront',
    ];

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        24,
        36,
        24,
        32 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const M3HomeMotif(size: 64, accentTint: true),
          const SizedBox(height: 22),
          Text(
            'NO MATCHING ROOMS',
            style: AadhaTypography.eyebrow(palette),
          ),
          const SizedBox(height: 8),
          Text(
            M3Strings.emptyDiscoverTitle,
            style: AadhaTypography.displaySerif(palette, size: 30),
          ),
          const SizedBox(height: 10),
          Text(
            state.feedback ??
                'Try adjusting your monthly or move-in limits, or choosing another locality.',
            style: AadhaTypography.body(palette),
          ),
          if (limitSummary.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              'Current search: ${limitSummary.join(' · ')}',
              style: AadhaTypography.caption(palette),
            ),
          ],
          const SizedBox(height: 28),
          AadhaButton(
            label: 'Edit filters',
            variant: AadhaButtonVariant.primary,
            onPressed: onEditFilters,
          ),
          if (hasActiveFilters) ...[
            const SizedBox(height: 10),
            AadhaButton(
              label: 'Clear filters',
              variant: AadhaButtonVariant.outline,
              onPressed: onClearFilters,
            ),
          ],
        ],
      ),
    );
  }
}
