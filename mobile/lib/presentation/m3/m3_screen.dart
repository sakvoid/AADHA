import 'package:flutter/material.dart';
import 'package:shared_living/contracts/m3_discovery.dart';

import '../components/aadha_mark.dart';
import '../components/aadha_primitives.dart';
import '../components/aadha_state_views.dart';
import '../theme/aadha_theme.dart';
import 'forms/m3_listing_editor_view.dart';
import 'forms/m3_preferences_view.dart';
import 'forms/m3_profile_view.dart';
import 'forms/m3_sign_in_view.dart';
import 'm3_discover_view.dart';
import 'm3_formatting.dart';
import 'm3_saved_view.dart';

/// Canonical M3 presentation entry point wiring all six [M3Page] flows
/// (`signIn`, `profile`, `preferences`, `discover`, `saved`, `listingEditor`).
///
/// Implements `package:shared_living/contracts/m3_discovery.dart` directly
/// without duplicating contract models or introducing a nested bottom bar.
class M3Screen extends StatefulWidget {
  const M3Screen({
    super.key,
    required this.state,
    required this.onAction,
  });

  final M3UiState state;
  final ValueChanged<M3ActionEvent> onAction;

  @override
  State<M3Screen> createState() => _M3ScreenState();
}

class _M3ScreenState extends State<M3Screen> {
  final GlobalKey<M3ListingEditorViewState> _listingEditorKey = GlobalKey();

  void _back() {
    if (widget.state.page == M3Page.listingEditor) {
      _listingEditorKey.currentState?.requestBack();
    } else {
      widget.onAction(const M3ActionEvent(M3Action.back));
    }
  }

  String get _headerTitle => switch (widget.state.page) {
        M3Page.discover => M3Strings.discoverTitle,
        M3Page.saved => M3Strings.savedTitle,
        M3Page.signIn => M3Strings.signInTitle,
        M3Page.profile => M3Strings.profileTitle,
        M3Page.preferences => M3Strings.preferencesTitle,
      M3Page.listingEditor => widget.state.draft == null
            ? 'New listing'
            : M3Strings.listingEditorTitle,
      };

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final palette = AadhaPalette.of(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            if (state.status != M3Status.loading)
              AadhaNavHeader(
                title: _headerTitle,
                onBack: _back,
              ),
            Expanded(
              child: AnimatedSwitcher(
                duration: disableAnimations
                    ? Duration.zero
                    : AadhaTokens.standardDuration,
                switchInCurve: AadhaTokens.easeOutEditorial,
                switchOutCurve: Curves.easeIn,
                child: _buildBody(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    final state = widget.state;
    final onAction = widget.onAction;
    final pageWidget = switch (state.page) {
      M3Page.signIn => M3SignInView(
          key: const ValueKey('m3_sign_in'),
          state: state,
          onAction: onAction,
        ),
      M3Page.profile => M3ProfileView(
          key: const ValueKey('m3_profile'),
          state: state,
          onAction: onAction,
        ),
      M3Page.preferences => M3PreferencesView(
          key: const ValueKey('m3_preferences'),
          state: state,
          onAction: onAction,
        ),
      M3Page.discover => M3DiscoverView(
          key: const ValueKey('m3_discover'),
          state: state,
          onAction: onAction,
        ),
      M3Page.saved => M3SavedView(
          key: const ValueKey('m3_saved'),
          state: state,
          onAction: onAction,
        ),
      M3Page.listingEditor => M3ListingEditorView(
          key: _listingEditorKey,
          state: state,
          onAction: onAction,
        ),
    };

    return _buildScopedStatus(pageWidget);
  }

  Widget _buildScopedStatus(Widget readyOrEmptyContent) {
    final state = widget.state;
    final onAction = widget.onAction;
    final isFeedPage =
        state.page == M3Page.discover || state.page == M3Page.saved;

    return switch (state.status) {
      M3Status.loading => _M3LoadingSkeleton(
          key: ValueKey('m3_loading_${state.page.name}'),
          isFeed: isFeedPage,
        ),
      M3Status.offline => AadhaStateView(
          key: ValueKey('m3_offline_${state.page.name}'),
          isOffline: true,
          eyebrow: 'Connection interrupted',
          title: M3Strings.offlineTitle,
          message: state.feedback ??
              'Could not reach AADHA right now. Check your connection and retry.',
          primaryLabel: 'Retry',
          onPrimary: () => onAction(const M3ActionEvent(M3Action.retry)),
          backLabel: 'Back',
          onBack: () => onAction(const M3ActionEvent(M3Action.back)),
        ),
      M3Status.unavailable => AadhaStateView(
          key: ValueKey('m3_unavailable_${state.page.name}'),
          isOffline: false,
          eyebrow: 'Service unavailable',
          title: isFeedPage
              ? M3Strings.unavailableTitle
              : 'Temporarily unavailable',
          message: state.feedback ??
              'This screen is temporarily unavailable. Try again shortly.',
          primaryLabel: 'Retry',
          onPrimary: () => onAction(const M3ActionEvent(M3Action.retry)),
          backLabel: 'Back',
          onBack: () => onAction(const M3ActionEvent(M3Action.back)),
        ),
      M3Status.ready ||
      M3Status.empty ||
      M3Status.needsDetails =>
        readyOrEmptyContent,
    };
  }
}

class _M3LoadingSkeleton extends StatelessWidget {
  const _M3LoadingSkeleton({
    super.key,
    required this.isFeed,
  });

  final bool isFeed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: isFeed ? 'Loading rooms' : 'Loading',
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AadhaTokens.pagePadding,
          14,
          AadhaTokens.pagePadding,
          32,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const AadhaSkeletonBox(width: 40, height: 40, radius: 999),
                AadhaLoadingMark(
                  label: isFeed ? 'Loading discovery' : 'Loading',
                ),
                const SizedBox(width: 40),
              ],
            ),
            const SizedBox(height: 18),
            if (isFeed) ...const [
              Row(
                children: [
                  Expanded(child: AadhaSkeletonBox(height: 48, radius: 999)),
                  SizedBox(width: 10),
                  AadhaSkeletonBox(width: 48, height: 48, radius: 999),
                ],
              ),
              SizedBox(height: 18),
              AadhaSkeletonBox(height: 230, radius: AadhaTokens.radiusCard),
              SizedBox(height: 14),
              AadhaSkeletonBox(height: 210, radius: AadhaTokens.radiusCard),
            ] else ...const [
              AadhaSkeletonBox(width: 140, height: 14, radius: 6),
              SizedBox(height: 12),
              AadhaSkeletonBox(height: 36, radius: 10),
              SizedBox(height: 24),
              AadhaSkeletonBox(height: 54, radius: AadhaTokens.radiusControl),
              SizedBox(height: 14),
              AadhaSkeletonBox(height: 54, radius: AadhaTokens.radiusControl),
              SizedBox(height: 14),
              AadhaSkeletonBox(height: 140, radius: AadhaTokens.radiusCard),
            ],
          ],
        ),
      ),
    );
  }
}
