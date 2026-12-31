import 'package:flutter/material.dart';
import 'package:shared_living/contracts/room_ui.dart';

import '../components/aadha_primitives.dart';
import '../components/aadha_state_views.dart';
import '../theme/aadha_theme.dart';
import 'room_costs_view.dart';
import 'room_invite_view.dart';
import 'room_summary_view.dart';

/// Canonical M1 presentation widget implementing the shared contract in
/// `package:shared_living/contracts/room_ui.dart`.
///
/// Renders [state] and emits [RoomAction] values only. Routing, networking,
/// sharing, auth, and currency math remain outside this widget.
class RoomScreen extends StatelessWidget {
  const RoomScreen({
    super.key,
    required this.state,
    required this.onAction,
  });

  final RoomUi state;
  final ValueChanged<RoomAction> onAction;

  static const _defaultTitle = 'Rooms & flatmates';
  static const _offlineTitle = 'You appear to be offline.';
  static const _unavailableTitle = 'Room no longer available';

  int get _stepIndex => switch (state.page) {
        RoomPage.summary => 0,
        RoomPage.costs => 1,
        RoomPage.invite => 2,
      };

  String get _headerTitle => switch (state.page) {
        RoomPage.summary => _defaultTitle,
        RoomPage.costs => 'Cost sheet',
        RoomPage.invite => 'Private invite',
      };

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final isReady = state.status == RoomStatus.ready;

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            if (state.status != RoomStatus.loading)
              AadhaNavHeader(
                title: isReady ? _headerTitle : _defaultTitle,
                stepIndex: isReady ? _stepIndex : null,
                onBack: () => onAction(RoomAction.back),
              ),
            Expanded(
              child: AnimatedSwitcher(
                duration: disableAnimations
                    ? Duration.zero
                    : AadhaTokens.standardDuration,
                switchInCurve: AadhaTokens.easeOutEditorial,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (child, animation) {
                  if (disableAnimations) return child;
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0.03, 0),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: _buildBody(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    switch (state.status) {
      case RoomStatus.loading:
        return const AadhaRoomLoadingView(key: ValueKey('room_loading'));

      case RoomStatus.offline:
        return AadhaStateView(
          key: const ValueKey('room_offline'),
          isOffline: true,
          eyebrow: 'Connection interrupted',
          title: _offlineTitle,
          message: state.feedback ??
              'Prices and invite status are hidden until we can confirm the latest details from the household.',
          primaryLabel: 'Retry',
          onPrimary: () => onAction(RoomAction.retry),
          backLabel: 'Back',
          onBack: () => onAction(RoomAction.back),
        );

      case RoomStatus.unavailable:
        return AadhaStateView(
          key: const ValueKey('room_unavailable'),
          isOffline: false,
          eyebrow: 'Listing closed',
          title: _unavailableTitle,
          message: state.feedback ??
              'This room has been filled, paused, or removed by its residents.',
          backLabel: 'Back',
          onBack: () => onAction(RoomAction.back),
        );

      case RoomStatus.ready:
        return switch (state.page) {
          RoomPage.summary => RoomSummaryView(
              key: const ValueKey('room_page_summary'),
              state: state,
              onAction: onAction,
            ),
          RoomPage.costs => RoomCostsView(
              key: const ValueKey('room_page_costs'),
              state: state,
              onAction: onAction,
            ),
          RoomPage.invite => RoomInviteView(
              key: const ValueKey('room_page_invite'),
              state: state,
              onAction: onAction,
            ),
        };
    }
  }
}

