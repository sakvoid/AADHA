import 'package:flutter/material.dart';
import 'package:shared_living/contracts/room_ui.dart';
import 'package:shared_living/core/formatting/inr.dart';

/// Temporary contract harness. AI Studio replaces this with the reviewed M1 UI.
class RoomScreenFallback extends StatelessWidget {
  const RoomScreenFallback({super.key, required this.state, required this.onAction});

  final RoomUi state;
  final ValueChanged<RoomAction> onAction;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => onAction(RoomAction.back)),
        title: const Text('Rooms & flatmates'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: switch (state.status) {
            RoomStatus.loading => const Center(child: CircularProgressIndicator()),
            RoomStatus.offline => _message(context, 'You appear to be offline.', 'Retry', RoomAction.retry),
            RoomStatus.unavailable => _message(context, 'Room no longer available', 'Back', RoomAction.back),
            RoomStatus.ready => _ready(context),
          },
        ),
      ),
    );
  }

  Widget _ready(BuildContext context) {
    final children = <Widget>[
      Text(state.roomType, style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 8),
      Text(state.place),
      const SizedBox(height: 8),
      Text(state.residents),
      const SizedBox(height: 24),
    ];
    switch (state.page) {
      case RoomPage.summary:
        children.addAll([
          _amount(context, 'Monthly total', displayAmount(state.monthly)),
          _amount(context, 'Cash to move in', displayAmount(state.moveIn)),
          const SizedBox(height: 24),
          FilledButton(onPressed: () => onAction(RoomAction.openCosts), child: const Text('See costs')),
          if (state.canInvite)
            OutlinedButton(onPressed: () => onAction(RoomAction.reviewInvite), child: const Text('Invite a flatmate')),
        ]);
      case RoomPage.costs:
        children.addAll([
          _costGroup(context, 'Monthly', state.monthlyItems),
          const SizedBox(height: 24),
          _costGroup(context, 'Cash to move in', state.upfrontItems),
          if (state.canInvite) ...[
            const SizedBox(height: 24),
            FilledButton(onPressed: () => onAction(RoomAction.reviewInvite), child: const Text('Invite a flatmate')),
          ],
        ]);
      case RoomPage.invite:
        children.addAll([
          const Text('This private invite is valid for 48 hours. The guest can use a browser and you approve access.'),
          const SizedBox(height: 24),
          if (state.canInvite)
            FilledButton(
              onPressed: state.sharing ? null : () => onAction(RoomAction.shareInvite),
              child: Text(state.sharing ? 'Preparing invite…' : 'Share private invite'),
            )
          else
            const Text('Only the host can invite a flatmate.'),
        ]);
    }
    if (state.feedback != null) children.addAll([const SizedBox(height: 16), Text(state.feedback!)]);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: children);
  }

  Widget _amount(BuildContext context, String label, String amount) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Semantics(
        label: '$label: $amount',
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [Text(label), Text(amount, style: Theme.of(context).textTheme.titleLarge)],
        ),
      ),
    );
  }

  Widget _costGroup(BuildContext context, String title, List<CostLine> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        for (final item in items) _amount(context, item.label, displayAmount(item.amount)),
      ],
    );
  }

  Widget _message(BuildContext context, String message, String action, RoomAction event) {
    return Center(
      child: Column(
        children: [
          Text(message),
          if (state.feedback != null) ...[const SizedBox(height: 8), Text(state.feedback!)],
          const SizedBox(height: 16),
          FilledButton(onPressed: () => onAction(event), child: Text(action)),
        ],
      ),
    );
  }
}
