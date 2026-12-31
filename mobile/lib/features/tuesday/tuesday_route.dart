import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_living/contracts/tuesday_test.dart';
import 'package:shared_living/presentation/tuesday/tuesday_test_screen.dart';

import 'tuesday_controller.dart';

class TuesdayRoute extends ConsumerStatefulWidget {
  const TuesdayRoute({super.key, this.roomId = 'room_pune_01', this.roundId});

  final String roomId;
  final String? roundId;

  @override
  ConsumerState<TuesdayRoute> createState() => _TuesdayRouteState();
}

class _TuesdayRouteState extends ConsumerState<TuesdayRoute> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(
          ref.read(tuesdayControllerProvider.notifier).open(
                roomId: widget.roomId,
                roundId: widget.roundId,
              ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(tuesdayControllerProvider);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleAction(const TuesdayActionEvent(TuesdayAction.back));
      },
      child: TuesdayTestScreen(state: state, onAction: _handleAction),
    );
  }

  void _handleAction(TuesdayActionEvent event) {
    final controller = ref.read(tuesdayControllerProvider.notifier);
    switch (event.action) {
      case TuesdayAction.back:
        Navigator.of(context).maybePop();
      case TuesdayAction.retry:
        final roundId = ref.read(tuesdayControllerProvider).roundId;
        if (roundId != null) unawaited(controller.load(roundId));
      case TuesdayAction.submitAnswers:
        unawaited(controller.submitAnswers(event.answers));
      case TuesdayAction.consentToReveal:
        unawaited(controller.setConsent(event.consented ?? true));
      case TuesdayAction.withdraw:
        unawaited(controller.setConsent(false));
      case TuesdayAction.createRule:
        final topicKey = event.topicKey;
        final text = event.text?.trim();
        if (topicKey == null || text == null || text.isEmpty) return;
        final validTopic = ref
            .read(tuesdayControllerProvider)
            .questions
            .any((question) => question.topicKey == topicKey);
        if (!validTopic || text.length > 500) return;
        unawaited(controller.createRule(topicKey: topicKey, text: text));
      case TuesdayAction.editRule:
        final rule = _rule(event.ruleId);
        final text = event.text?.trim();
        if (rule == null || text == null || text.isEmpty || text.length > 500) return;
        unawaited(
          controller.editRule(
            ruleId: rule.id,
            ruleVersion: rule.version,
            text: text,
          ),
        );
      case TuesdayAction.approveRule:
      case TuesdayAction.passRule:
        final rule = _rule(event.ruleId);
        final decision = event.action == TuesdayAction.approveRule
            ? 'approve'
            : 'pass';
        final reason = event.reason?.trim();
        if (rule == null || event.decision != decision) return;
        if (decision == 'pass' && (reason == null || reason.isEmpty || reason.length > 500)) {
          return;
        }
        unawaited(
          controller.approveRule(
            ruleId: rule.id,
            ruleVersion: rule.version,
            decision: decision,
            reason: decision == 'pass' ? reason : null,
          ),
        );
      case TuesdayAction.advanceDemo:
        unawaited(controller.advanceDemo());
      case TuesdayAction.previewInvite:
      case TuesdayAction.joinInvite:
        // Invite redemption is deliberately kept off the initial room flow.
        break;
    }
  }

  HouseRule? _rule(String? ruleId) {
    if (ruleId == null) return null;
    for (final rule in ref.read(tuesdayControllerProvider).rules) {
      if (rule.id == ruleId) return rule;
    }
    return null;
  }
}
