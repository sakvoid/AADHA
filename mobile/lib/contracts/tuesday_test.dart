// Shared Flutter M2 state and action contract. Presentation owns widgets only.
enum TuesdayPage { invitePreview, join, answering, review, waiting, comparison, ruleEditor }

enum TuesdayStatus { loading, ready, offline, unavailable, pendingApproval, incomplete }

enum TuesdayAction {
  back,
  retry,
  previewInvite,
  joinInvite,
  submitAnswers,
  consentToReveal,
  withdraw,
  createRule,
  editRule,
  approveRule,
  passRule,
  advanceDemo,
}

enum AnswerAcceptance { fine, depends, notOk }

class TuesdayQuestion {
  const TuesdayQuestion({
    required this.topicKey,
    required this.prompt,
    required this.choices,
    required this.weight,
  });

  final String topicKey;
  final String prompt;
  final List<String> choices;
  final int weight;
}

class TuesdayAnswer {
  const TuesdayAnswer({
    required this.topicKey,
    this.choiceKey,
    this.lastTime,
    this.acceptance,
    this.note,
    this.nonNegotiable = false,
  });

  final String topicKey;
  final String? choiceKey;
  final String? lastTime;
  final AnswerAcceptance? acceptance;
  final String? note;
  final bool nonNegotiable;

  Map<String, Object?> toJson() => {
        'topicKey': topicKey,
        'choiceKey': choiceKey,
        'lastTime': lastTime,
        'acceptance': switch (acceptance) {
          AnswerAcceptance.fine => 'fine',
          AnswerAcceptance.depends => 'depends',
          AnswerAcceptance.notOk => 'not_ok',
          null => null,
        },
        'note': note,
        'nonNegotiable': nonNegotiable,
      };
}

class TuesdayParticipant {
  const TuesdayParticipant({
    required this.id,
    required this.displayName,
    required this.isCurrentUser,
  });

  final String id;
  final String displayName;
  final bool isCurrentUser;
}

class TuesdayProgress {
  const TuesdayProgress({
    required this.submitted,
    required this.required,
    required this.consented,
    required this.requiredConsent,
  });

  final int submitted;
  final int required;
  final int consented;
  final int requiredConsent;
}

class TuesdayConflict {
  const TuesdayConflict({
    required this.leftParticipantId,
    required this.rightParticipantId,
    required this.topicKey,
    required this.severity,
    required this.kind,
    required this.message,
  });

  final String leftParticipantId;
  final String rightParticipantId;
  final String topicKey;
  final String severity; // open or firm
  final String kind; // difference or dealbreaker
  final String message;
}

class TuesdayPairScore {
  const TuesdayPairScore({
    required this.leftParticipantId,
    required this.rightParticipantId,
    required this.leftToRight,
    required this.rightToLeft,
    required this.score,
    required this.coverage,
    required this.needsMoreAnswers,
  });

  final String leftParticipantId;
  final String rightParticipantId;
  final int leftToRight;
  final int rightToLeft;
  final int? score;
  final int coverage;
  final bool needsMoreAnswers;
}

class TuesdayCompatibility {
  const TuesdayCompatibility({
    required this.status,
    required this.pairScores,
    required this.weakestPair,
    required this.conflicts,
  });

  final String status; // ready or needs_more_answers
  final List<TuesdayPairScore> pairScores;
  final TuesdayPairScore? weakestPair;
  final List<TuesdayConflict> conflicts;
}

class HouseRule {
  const HouseRule({
    required this.id,
    required this.topicKey,
    required this.text,
    required this.version,
    required this.status,
    required this.approvals,
    required this.requiredApprovals,
    this.myDecision,
    this.myPrivatePassReason,
  });

  final String id;
  final String topicKey;
  final String text;
  final int version;
  final String status; // draft, needs_discussion or approved
  final int approvals;
  final int requiredApprovals;
  final String? myDecision;
  final String? myPrivatePassReason;
}

class TuesdayActionEvent {
  const TuesdayActionEvent(
    this.action, {
    this.answers = const [],
    this.consented,
    this.topicKey,
    this.ruleId,
    this.text,
    this.decision,
    this.reason,
  });

  final TuesdayAction action;
  final List<TuesdayAnswer> answers;
  final bool? consented;
  final String? topicKey;
  final String? ruleId;
  final String? text;
  final String? decision;
  final String? reason;
}

class TuesdayUiState {
  const TuesdayUiState({
    required this.page,
    required this.status,
    this.roundId,
    this.roundVersion,
    this.inviteId,
    this.inviteExpiresAt,
    this.requiresHostApproval,
    this.pendingParticipantId,
    this.questions = const [],
    this.participants = const [],
    this.progress,
    this.ownSubmitted = false,
    this.ownConsent,
    this.demoMode = false,
    this.ownAnswers = const [],
    this.revealedAnswers = const {},
    this.compatibility,
    this.rules = const [],
    this.feedback,
  });

  final TuesdayPage page;
  final TuesdayStatus status;
  final String? roundId;
  final int? roundVersion;
  final String? inviteId;
  final DateTime? inviteExpiresAt;
  final bool? requiresHostApproval;
  final String? pendingParticipantId;
  final List<TuesdayQuestion> questions;
  final List<TuesdayParticipant> participants;
  final TuesdayProgress? progress;
  final bool ownSubmitted;
  final bool? ownConsent;
  final bool demoMode;
  final List<TuesdayAnswer> ownAnswers;
  final Map<String, List<TuesdayAnswer>> revealedAnswers;
  final TuesdayCompatibility? compatibility;
  final List<HouseRule> rules;
  final String? feedback;
}
