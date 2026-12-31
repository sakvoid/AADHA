import 'package:shared_living/contracts/tuesday_test.dart';
import 'package:shared_living/core/api/api_failure.dart';
import 'package:shared_living/core/api/api_client.dart';

abstract interface class TuesdayDataSource {
  Future<Map<String, dynamic>> createRound(String roomId);

  Future<Map<String, dynamic>> previewInvite(String inviteId);

  Future<Map<String, dynamic>> joinInvite({
    required String inviteId,
    required String secret,
    required String displayName,
  });

  Future<Map<String, dynamic>> approveParticipant({
    required String roomId,
    required String participantId,
  });

  Future<Map<String, dynamic>> pendingParticipants(String roomId);

  Future<Map<String, dynamic>> readRound(String roundId);

  Future<Map<String, dynamic>> readCurrentRound(String roomId);

  Future<Map<String, dynamic>> submitAnswers({
    required String roundId,
    required int roundVersion,
    required List<TuesdayAnswer> answers,
  });

  Future<Map<String, dynamic>> consent({
    required String roundId,
    required int roundVersion,
    required bool consented,
  });

  Future<Map<String, dynamic>> createRule({
    required String roundId,
    required String topicKey,
    required String text,
  });

  Future<Map<String, dynamic>> editRule({
    required String ruleId,
    required int ruleVersion,
    required String text,
  });

  Future<Map<String, dynamic>> approveRule({
    required String ruleId,
    required int ruleVersion,
    required String decision,
    String? reason,
  });

  Future<Map<String, dynamic>> advanceDemo(String roundId);
}

class TuesdayRepository implements TuesdayDataSource {
  const TuesdayRepository(this._api);

  final AadhaApiClient _api;

  @override
  Future<Map<String, dynamic>> createRound(String roomId) =>
      _api.send('POST', '/v1/rooms/$roomId/comparisons');

  @override
  Future<Map<String, dynamic>> previewInvite(String inviteId) =>
      _api.get('/v1/guest/invites/$inviteId/preview');

  @override
  Future<Map<String, dynamic>> joinInvite({
    required String inviteId,
    required String secret,
    required String displayName,
  }) {
    return _api.send(
      'POST',
      '/v1/guest/invites/$inviteId/join',
      body: {'secret': secret, 'displayName': displayName},
    );
  }

  @override
  Future<Map<String, dynamic>> approveParticipant({
    required String roomId,
    required String participantId,
  }) => _api.send(
        'POST',
        '/v1/rooms/$roomId/participants/$participantId/approve',
      );

  @override
  Future<Map<String, dynamic>> pendingParticipants(String roomId) =>
      _api.get('/v1/rooms/$roomId/participants/pending');

  @override
  Future<Map<String, dynamic>> readRound(String roundId) =>
      _api.get('/v1/comparisons/$roundId');

  @override
  Future<Map<String, dynamic>> readCurrentRound(String roomId) =>
      _api.get('/v1/rooms/$roomId/comparisons/current');

  @override
  Future<Map<String, dynamic>> submitAnswers({
    required String roundId,
    required int roundVersion,
    required List<TuesdayAnswer> answers,
  }) {
    return _api.send(
      'PUT',
      '/v1/comparisons/$roundId/answers',
      body: {
        'roundVersion': roundVersion,
        'answers': answers.map((answer) => answer.toJson()).toList(),
      },
    );
  }

  @override
  Future<Map<String, dynamic>> consent({
    required String roundId,
    required int roundVersion,
    required bool consented,
  }) {
    return _api.send(
      'POST',
      '/v1/comparisons/$roundId/consent',
      body: {'roundVersion': roundVersion, 'consented': consented},
    );
  }

  @override
  Future<Map<String, dynamic>> createRule({
    required String roundId,
    required String topicKey,
    required String text,
  }) {
    return _api.send(
      'POST',
      '/v1/comparisons/$roundId/rules',
      body: {'topicKey': topicKey, 'text': text},
    );
  }

  @override
  Future<Map<String, dynamic>> editRule({
    required String ruleId,
    required int ruleVersion,
    required String text,
  }) {
    return _api.send(
      'PATCH',
      '/v1/comparison-rules/$ruleId',
      body: {'ruleVersion': ruleVersion, 'text': text},
    );
  }

  @override
  Future<Map<String, dynamic>> approveRule({
    required String ruleId,
    required int ruleVersion,
    required String decision,
    String? reason,
  }) {
    return _api.send(
      'POST',
      '/v1/comparison-rules/$ruleId/approval',
      body: {
        'ruleVersion': ruleVersion,
        'decision': decision,
        'reason': reason,
      },
    );
  }

  @override
  Future<Map<String, dynamic>> advanceDemo(String roundId) =>
      throw UnsupportedError('Demo actions are unavailable in live mode.');
}

/// Fictional, in-memory Tuesday round used only when AADHA_DEMO is enabled.
/// It never creates an HTTP client or contacts FastAPI.
class DemoTuesdayRepository implements TuesdayDataSource {
  DemoTuesdayRepository() {
    _rounds['demo_round'] = _DemoRound();
  }

  final Map<String, _DemoRound> _rounds = {};

  static const _questions = [
    {
      'topicKey': 'dishes',
      'prompt': 'It is 10:45 pm. You cooked. The sink is full and you have an early call.',
      'choices': ['wash_now', 'before_breakfast', 'take_turns'],
      'weight': 10,
    },
    {
      'topicKey': 'guests',
      'prompt': 'A friend missed the last bus. They want to stay on the sofa tonight.',
      'choices': ['message_group', 'ask_first', 'no_overnight_stays'],
      'weight': 20,
    },
    {
      'topicKey': 'noise',
      'prompt': 'A work call runs past midnight. Someone gets up at six.',
      'choices': ['headset_bedroom', 'living_room', 'finish_outside'],
      'weight': 30,
    },
    {
      'topicKey': 'chores',
      'prompt': 'The cleaner cancels for a week. The bathroom needs attention.',
      'choices': ['rotate_jobs', 'split_substitute', 'fixed_chores'],
      'weight': 25,
    },
    {
      'topicKey': 'money',
      'prompt': 'One flatmate leaves early. The owner still holds the deposit. Who settles it?',
      'choices': ['owner_refund', 'agreed_transfer', 'pause_and_check'],
      'weight': 15,
    },
  ];

  @override
  Future<Map<String, dynamic>> createRound(String roomId) async => _render('demo_round');

  @override
  Future<Map<String, dynamic>> previewInvite(String inviteId) async => {
        'id': inviteId,
        'roomId': 'room_pune_01',
        'expiresAt': DateTime.now().toUtc().add(const Duration(hours: 48)).toIso8601String(),
        'requiresHostApproval': true,
      };

  @override
  Future<Map<String, dynamic>> joinInvite({
    required String inviteId,
    required String secret,
    required String displayName,
  }) async => {
        'guestSessionToken': 'demo_guest_session',
        'participantId': 'demo_guest',
        'roomId': 'room_pune_01',
        'status': 'pending_approval',
      };

  @override
  Future<Map<String, dynamic>> approveParticipant({
    required String roomId,
    required String participantId,
  }) async => {'participantId': participantId, 'status': 'approved'};

  @override
  Future<Map<String, dynamic>> pendingParticipants(String roomId) async =>
      {'items': const []};

  @override
  Future<Map<String, dynamic>> readRound(String roundId) async => _render(roundId);

  @override
  Future<Map<String, dynamic>> readCurrentRound(String roomId) async => _render('demo_round');

  @override
  Future<Map<String, dynamic>> submitAnswers({
    required String roundId,
    required int roundVersion,
    required List<TuesdayAnswer> answers,
  }) async {
    final round = _round(roundId);
    _checkVersion(round, roundVersion, 'stale_round');
    round.ownAnswers = answers;
    round.ownSubmitted = true;
    round.status = 'review';
    return _render(roundId);
  }

  @override
  Future<Map<String, dynamic>> consent({
    required String roundId,
    required int roundVersion,
    required bool consented,
  }) async {
    final round = _round(roundId);
    _checkVersion(round, roundVersion, 'stale_round');
    if (!round.ownSubmitted) throw ApiFailure(409, 'answers_required');
    round.ownConsent = consented;
    round.status = consented ? 'review' : 'incomplete';
    if (round.peerSubmitted && round.peerConsent && consented) {
      round.status = 'revealed';
    }
    return _render(roundId);
  }

  @override
  Future<Map<String, dynamic>> createRule({
    required String roundId,
    required String topicKey,
    required String text,
  }) async {
    final round = _round(roundId);
    final rule = _DemoRule(
      id: 'demo_rule_${round.rules.length + 1}',
      topicKey: topicKey,
      text: text,
    );
    round.rules.add(rule);
    return rule.toJson();
  }

  @override
  Future<Map<String, dynamic>> editRule({
    required String ruleId,
    required int ruleVersion,
    required String text,
  }) async {
    final rule = _findRule(ruleId);
    _checkVersion(rule, ruleVersion, 'stale_rule');
    rule.version += 1;
    rule.text = text;
    rule.approvals = 0;
    rule.myDecision = null;
    rule.myPrivatePassReason = null;
    return rule.toJson();
  }

  @override
  Future<Map<String, dynamic>> approveRule({
    required String ruleId,
    required int ruleVersion,
    required String decision,
    String? reason,
  }) async {
    final rule = _findRule(ruleId);
    _checkVersion(rule, ruleVersion, 'stale_rule');
    if (decision == 'pass' && (reason == null || reason.trim().isEmpty)) {
      throw ApiFailure(422, 'pass_reason_required');
    }
    rule.myDecision = decision;
    rule.myPrivatePassReason = decision == 'pass' ? reason!.trim() : null;
    rule.approvals = decision == 'approve' ? 1 : 0;
    rule.status = decision == 'approve' ? 'approved' : 'needs_discussion';
    return rule.toJson();
  }

  @override
  Future<Map<String, dynamic>> advanceDemo(String roundId) async {
    final round = _round(roundId);
    round.peerSubmitted = true;
    round.peerConsent = true;
    if (round.ownConsent == true) round.status = 'revealed';
    for (final rule in round.rules) {
      if (rule.myDecision == 'approve') {
        rule.approvals = 2;
        rule.status = 'approved';
      }
    }
    return _render(roundId);
  }

  _DemoRound _round(String id) {
    final round = _rounds[id];
    if (round == null) throw ApiFailure(404, 'round_not_found');
    return round;
  }

  _DemoRule _findRule(String id) {
    for (final round in _rounds.values) {
      for (final rule in round.rules) {
        if (rule.id == id) return rule;
      }
    }
    throw ApiFailure(404, 'rule_not_found');
  }

  void _checkVersion(dynamic value, int expected, String code) {
    if (value.version != expected) throw ApiFailure(409, code);
  }

  Map<String, dynamic> _render(String roundId) {
    final round = _round(roundId);
    return {
      'id': roundId,
      'roomId': 'room_pune_01',
      'version': round.version,
      'status': round.status,
      'questions': _questions,
      'participants': [
        {'id': 'demo_user', 'displayName': 'You', 'isCurrentUser': true},
        {'id': 'demo_peer', 'displayName': 'Asha', 'isCurrentUser': false},
      ],
      'progress': {
        'submitted': (round.ownSubmitted ? 1 : 0) + (round.peerSubmitted ? 1 : 0),
        'required': 2,
        'consented': (round.ownConsent == true ? 1 : 0) + (round.peerConsent ? 1 : 0),
        'requiredConsent': 2,
      },
      'ownSubmitted': round.ownSubmitted,
      'ownConsent': round.ownConsent,
      'ownAnswers': [for (final answer in round.ownAnswers) answer.toJson()],
      'revealedAnswers': round.status == 'revealed'
          ? [
              {'participantId': 'demo_user', 'answers': [for (final answer in round.ownAnswers) answer.toJson()]},
              {'participantId': 'demo_peer', 'answers': [for (final answer in _peerAnswers) answer.toJson()]},
            ]
          : const [],
      'compatibility': round.status == 'revealed' ? _demoCompatibility() : null,
      'rules': [for (final rule in round.rules) rule.toJson()],
    };
  }

  Map<String, dynamic> _demoCompatibility() => {
        'status': 'ready',
        'pairScores': [
          {
            'leftParticipantId': 'demo_user',
            'rightParticipantId': 'demo_peer',
            'leftToRight': 82,
            'rightToLeft': 76,
            'score': 76,
            'coverage': 100,
            'needsMoreAnswers': false,
          },
        ],
        'weakestPair': {
          'leftParticipantId': 'demo_user',
          'rightParticipantId': 'demo_peer',
          'leftToRight': 82,
          'rightToLeft': 76,
          'score': 76,
          'coverage': 100,
          'needsMoreAnswers': false,
        },
        'conflicts': [
          {
            'leftParticipantId': 'demo_user',
            'rightParticipantId': 'demo_peer',
            'topicKey': 'guests',
            'severity': 'open',
            'kind': 'difference',
            'message': 'Different instincts; worth agreeing a simple check-in rule.',
          },
        ],
      };

  static final _peerAnswers = [
    TuesdayAnswer(topicKey: 'dishes', choiceKey: 'before_breakfast', acceptance: AnswerAcceptance.fine),
    TuesdayAnswer(topicKey: 'guests', choiceKey: 'message_group', acceptance: AnswerAcceptance.depends),
    TuesdayAnswer(topicKey: 'noise', choiceKey: 'headset_bedroom', acceptance: AnswerAcceptance.fine),
    TuesdayAnswer(topicKey: 'chores', choiceKey: 'rotate_jobs', acceptance: AnswerAcceptance.fine),
    TuesdayAnswer(topicKey: 'money', choiceKey: 'agreed_transfer', acceptance: AnswerAcceptance.fine),
  ];
}

class _DemoRound {
  int version = 1;
  String status = 'answering';
  bool ownSubmitted = false;
  bool? ownConsent;
  bool peerSubmitted = false;
  bool peerConsent = false;
  List<TuesdayAnswer> ownAnswers = const [];
  final List<_DemoRule> rules = [];
}

class _DemoRule {
  _DemoRule({required this.id, required this.topicKey, required this.text});

  final String id;
  final String topicKey;
  String text;
  int version = 1;
  int approvals = 0;
  String status = 'draft';
  String? myDecision;
  String? myPrivatePassReason;

  Map<String, dynamic> toJson() => {
        'id': id,
        'topicKey': topicKey,
        'text': text,
        'version': version,
        'status': status,
        'approvals': approvals,
        'requiredApprovals': 2,
        'myDecision': myDecision,
        'myPrivatePassReason': myPrivatePassReason,
      };
}
