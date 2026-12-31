import 'package:flutter/material.dart';
import 'package:shared_living/contracts/tuesday_test.dart';

import '../components/aadha_primitives.dart';
import '../components/aadha_state_views.dart';
import '../theme/aadha_theme.dart';
import 'tuesday_comparison_view.dart';
import 'tuesday_labels.dart';
import 'tuesday_onboarding_views.dart';
import 'tuesday_questionnaire_views.dart';
import 'tuesday_rule_editor_view.dart';
import 'tuesday_waiting_view.dart';

/// Canonical M2 presentation widget implementing the shared contract in
/// `package:shared_living/contracts/tuesday_test.dart`.
///
/// Renders [state] and emits [TuesdayActionEvent] values only. It never calls
/// APIs, inspects secrets, computes compatibility scores, or decides reveal
/// eligibility.
class TuesdayTestScreen extends StatefulWidget {
  const TuesdayTestScreen({
    super.key,
    required this.state,
    required this.onAction,
  });

  final TuesdayUiState state;
  final ValueChanged<TuesdayActionEvent> onAction;

  @override
  State<TuesdayTestScreen> createState() => _TuesdayTestScreenState();
}

class _TuesdayTestScreenState extends State<TuesdayTestScreen> {
  final Map<String, TuesdayAnswer> _drafts = {};
  int _currentQuestionIndex = 0;
  bool _localReviewOpen = false;

  @override
  void initState() {
    super.initState();
    _seedDraftsFromOwnAnswers(widget.state.ownAnswers);
  }

  @override
  void didUpdateWidget(covariant TuesdayTestScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.roundId != widget.state.roundId) {
      _drafts.clear();
      _currentQuestionIndex = 0;
      _localReviewOpen = false;
    }
    if (oldWidget.state.ownAnswers != widget.state.ownAnswers) {
      _seedDraftsFromOwnAnswers(widget.state.ownAnswers);
    }
    if (oldWidget.state.page != widget.state.page) {
      _localReviewOpen = false;
    }
  }

  void _seedDraftsFromOwnAnswers(List<TuesdayAnswer> ownAnswers) {
    for (final answer in ownAnswers) {
      _drafts.putIfAbsent(answer.topicKey, () => answer);
    }
  }

  void _handleBack() {
    if (widget.state.status == TuesdayStatus.ready &&
        widget.state.page == TuesdayPage.answering &&
        _localReviewOpen) {
      setState(() => _localReviewOpen = false);
      return;
    }
    widget.onAction(const TuesdayActionEvent(TuesdayAction.back));
  }

  String get _headerTitle {
    if (widget.state.status != TuesdayStatus.ready) {
      return TuesdayStrings.screenTitle;
    }
    if (widget.state.page == TuesdayPage.answering && _localReviewOpen) {
      return TuesdayStrings.reviewTitle;
    }
    return switch (widget.state.page) {
      TuesdayPage.invitePreview => TuesdayStrings.inviteTitle,
      TuesdayPage.join => TuesdayStrings.joinTitle,
      TuesdayPage.answering => TuesdayStrings.screenTitle,
      TuesdayPage.review => TuesdayStrings.reviewTitle,
      TuesdayPage.waiting => TuesdayStrings.waitingTitle,
      TuesdayPage.comparison => TuesdayStrings.comparisonTitle,
      TuesdayPage.ruleEditor => TuesdayStrings.ruleEditorTitle,
    };
  }

  int? get _stepIndex {
    if (widget.state.status != TuesdayStatus.ready) return null;
    if (widget.state.page == TuesdayPage.answering && _localReviewOpen) {
      return 1;
    }
    return switch (widget.state.page) {
      TuesdayPage.invitePreview || TuesdayPage.join => null,
      TuesdayPage.answering => 0,
      TuesdayPage.review => 1,
      TuesdayPage.waiting => 2,
      TuesdayPage.comparison || TuesdayPage.ruleEditor => 3,
    };
  }

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            if (widget.state.status != TuesdayStatus.loading)
              AadhaNavHeader(
                title: _headerTitle,
                stepIndex: _stepIndex,
                totalSteps: 4,
                onBack: _handleBack,
                trailing: widget.state.roundVersion != null &&
                        widget.state.status == TuesdayStatus.ready
                    ? Text(
                        'V${widget.state.roundVersion}',
                        style: AadhaTypography.monoMeta(palette, size: 10),
                      )
                    : null,
              ),
            Expanded(
              child: AnimatedSwitcher(
                duration: disableAnimations
                    ? Duration.zero
                    : AadhaTokens.standardDuration,
                switchInCurve: AadhaTokens.easeOutEditorial,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (child, anim) {
                  if (disableAnimations) return child;
                  return FadeTransition(
                    opacity: anim,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0.03, 0),
                        end: Offset.zero,
                      ).animate(anim),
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
    switch (widget.state.status) {
      case TuesdayStatus.loading:
        return const TuesdayLoadingView(key: ValueKey('tuesday_loading'));

      case TuesdayStatus.offline:
        return AadhaStateView(
          key: const ValueKey('tuesday_offline'),
          isOffline: true,
          eyebrow: 'Connection interrupted',
          title: TuesdayStrings.offlineTitle,
          message: widget.state.feedback ??
              'Your progress stays safe on this device until you reconnect.',
          primaryLabel: 'Retry',
          onPrimary: () =>
              widget.onAction(const TuesdayActionEvent(TuesdayAction.retry)),
          backLabel: 'Back',
          onBack: () =>
              widget.onAction(const TuesdayActionEvent(TuesdayAction.back)),
        );

      case TuesdayStatus.unavailable:
        return AadhaStateView(
          key: const ValueKey('tuesday_unavailable'),
          isOffline: false,
          eyebrow: 'Round unavailable',
          title: TuesdayStrings.unavailableTitle,
          message: widget.state.feedback ??
              'This invite or comparison round has expired or is no longer visible.',
          backLabel: 'Back',
          onBack: () =>
              widget.onAction(const TuesdayActionEvent(TuesdayAction.back)),
        );

      case TuesdayStatus.pendingApproval:
        return TuesdayPendingApprovalView(
          key: const ValueKey('tuesday_pending_approval'),
          feedback: widget.state.feedback,
          onAction: widget.onAction,
        );

      case TuesdayStatus.incomplete:
        return TuesdayIncompleteView(
          key: const ValueKey('tuesday_incomplete'),
          feedback: widget.state.feedback,
          onAction: widget.onAction,
        );

      case TuesdayStatus.ready:
        return _buildReadyPage();
    }
  }

  Widget _buildReadyPage() {
    if (widget.state.page == TuesdayPage.answering && _localReviewOpen) {
      return TuesdayReviewView(
        key: const ValueKey('tuesday_local_review'),
        state: widget.state,
        drafts: _drafts,
        onJumpToQuestion: (index) {
          setState(() {
            _currentQuestionIndex = index;
            _localReviewOpen = false;
          });
        },
        onAction: widget.onAction,
      );
    }

    return switch (widget.state.page) {
      TuesdayPage.invitePreview => TuesdayInvitePreviewView(
          key: const ValueKey('tuesday_invite_preview'),
          state: widget.state,
          onAction: widget.onAction,
        ),
      TuesdayPage.join => TuesdayJoinView(
          key: const ValueKey('tuesday_join'),
          state: widget.state,
          onAction: widget.onAction,
        ),
      TuesdayPage.answering => TuesdayAnsweringView(
          key: const ValueKey('tuesday_answering'),
          questions: widget.state.questions,
          drafts: _drafts,
          currentIndex: _currentQuestionIndex,
          feedback: widget.state.feedback,
          onChangeIndex: (i) => setState(() => _currentQuestionIndex = i),
          onUpdateAnswer: (answer) =>
              setState(() => _drafts[answer.topicKey] = answer),
          onOpenReview: () => setState(() => _localReviewOpen = true),
          onSubmit: () {
            final ordered = [
              for (final q in widget.state.questions)
                _drafts[q.topicKey] ?? TuesdayAnswer(topicKey: q.topicKey),
            ];
            widget.onAction(
              TuesdayActionEvent(
                TuesdayAction.submitAnswers,
                answers: ordered,
              ),
            );
          },
        ),
      TuesdayPage.review => TuesdayReviewView(
          key: const ValueKey('tuesday_review'),
          state: widget.state,
          drafts: _drafts,
          onJumpToQuestion: (index) {
            setState(() {
              _currentQuestionIndex = index;
            });
          },
          onAction: widget.onAction,
        ),
      TuesdayPage.waiting => TuesdayWaitingView(
          key: const ValueKey('tuesday_waiting'),
          state: widget.state,
          onAction: widget.onAction,
        ),
      TuesdayPage.comparison => TuesdayComparisonView(
          key: const ValueKey('tuesday_comparison'),
          state: widget.state,
          onAction: widget.onAction,
        ),
      TuesdayPage.ruleEditor => TuesdayRuleEditorView(
          key: const ValueKey('tuesday_rule_editor'),
          state: widget.state,
          onAction: widget.onAction,
        ),
    };
  }
}


