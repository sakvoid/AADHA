import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_living/contracts/tuesday_test.dart';

import '../room/room_providers.dart';
import 'tuesday_repository.dart';

final tuesdayRepositoryProvider = Provider<TuesdayRepository>((ref) {
  return TuesdayRepository(ref.watch(apiClientProvider));
});

final tuesdayControllerProvider =
    StateNotifierProvider<TuesdayController, TuesdayUiState>((ref) {
  return TuesdayController(ref);
});

class TuesdayController extends StateNotifier<TuesdayUiState> {
  TuesdayController(this._ref)
      : super(const TuesdayUiState(page: TuesdayPage.answering, status: TuesdayStatus.loading));

  final Ref _ref;

  Future<void> load(String roundId) async {
    state = const TuesdayUiState(page: TuesdayPage.answering, status: TuesdayStatus.loading);
    try {
      state = _map(await _ref.read(tuesdayRepositoryProvider).readRound(roundId));
    } catch (_) {
      state = const TuesdayUiState(
        page: TuesdayPage.answering,
        status: TuesdayStatus.offline,
        feedback: 'The comparison is temporarily unavailable.',
      );
    }
  }

  Future<void> submitAnswers(List<TuesdayAnswer> answers) async {
    final roundId = state.roundId;
    final version = state.roundVersion;
    if (roundId == null || version == null) return;
    state = _copy(status: TuesdayStatus.loading);
    try {
      state = _map(await _ref.read(tuesdayRepositoryProvider).submitAnswers(
            roundId: roundId,
            roundVersion: version,
            answers: answers,
          ));
    } catch (_) {
      state = _copy(
        status: TuesdayStatus.offline,
        feedback: 'Your answers could not be saved. Try again.',
      );
    }
  }

  Future<void> setConsent(bool consented) async {
    final roundId = state.roundId;
    final version = state.roundVersion;
    if (roundId == null || version == null) return;
    state = _copy(status: TuesdayStatus.loading);
    try {
      state = _map(await _ref.read(tuesdayRepositoryProvider).consent(
            roundId: roundId,
            roundVersion: version,
            consented: consented,
          ));
    } catch (_) {
      state = _copy(
        status: TuesdayStatus.offline,
        feedback: 'Consent could not be updated. Try again.',
      );
    }
  }

  Future<void> createRule({required String topicKey, required String text}) async {
    final roundId = state.roundId;
    if (roundId == null) return;
    try {
      final rule = _rule(
        await _ref.read(tuesdayRepositoryProvider).createRule(
              roundId: roundId,
              topicKey: topicKey,
              text: text,
            ),
      );
      state = _copy(status: TuesdayStatus.ready, rules: [...state.rules, rule]);
    } catch (_) {
      state = _copy(
        status: TuesdayStatus.offline,
        feedback: 'The house rule could not be created. Try again.',
      );
    }
  }

  Future<void> editRule({
    required String ruleId,
    required int ruleVersion,
    required String text,
  }) async {
    try {
      final updated = _rule(
        await _ref.read(tuesdayRepositoryProvider).editRule(
              ruleId: ruleId,
              ruleVersion: ruleVersion,
              text: text,
            ),
      );
      state = _copy(status: TuesdayStatus.ready, rules: _replaceRule(updated));
    } catch (_) {
      state = _copy(
        status: TuesdayStatus.offline,
        feedback: 'The house rule could not be edited. Try again.',
      );
    }
  }

  Future<void> approveRule({
    required String ruleId,
    required int ruleVersion,
    required String decision,
    String? reason,
  }) async {
    try {
      final updated = _rule(
        await _ref.read(tuesdayRepositoryProvider).approveRule(
              ruleId: ruleId,
              ruleVersion: ruleVersion,
              decision: decision,
              reason: reason,
            ),
      );
      state = _copy(status: TuesdayStatus.ready, rules: _replaceRule(updated));
    } catch (_) {
      state = _copy(
        status: TuesdayStatus.offline,
        feedback: 'The house rule decision could not be saved. Try again.',
      );
    }
  }

  TuesdayUiState _map(Map<String, dynamic> json) {
    final rawStatus = json['status'] as String? ?? 'answering';
    final status = rawStatus == 'incomplete'
        ? TuesdayStatus.incomplete
        : TuesdayStatus.ready;
    final questions = (json['questions'] as List<dynamic>? ?? const [])
        .map((item) {
          final value = item as Map<String, dynamic>;
          return TuesdayQuestion(
            topicKey: value['topicKey'] as String,
            prompt: value['prompt'] as String,
            choices: (value['choices'] as List<dynamic>).cast<String>(),
            weight: value['weight'] as int,
          );
        })
        .toList(growable: false);
    final progress = _mapObject(json['progress']);
    final participants = (json['participants'] as List<dynamic>? ?? const [])
        .map((item) {
          final value = item as Map<String, dynamic>;
          return TuesdayParticipant(
            id: value['id'] as String,
            displayName: value['displayName'] as String,
            isCurrentUser: value['isCurrentUser'] as bool? ?? false,
          );
        })
        .toList(growable: false);
    final ownAnswers = _answers(json['ownAnswers']);
    final revealedAnswers = <String, List<TuesdayAnswer>>{};
    for (final item in json['revealedAnswers'] as List<dynamic>? ?? const []) {
      final value = item as Map<String, dynamic>;
      revealedAnswers[value['participantId'] as String] = _answers(value['answers']);
    }
    final compatibility = _compatibility(_mapObject(json['compatibility']));
    final rules = (json['rules'] as List<dynamic>? ?? const [])
        .map((item) {
          final value = item as Map<String, dynamic>;
          return HouseRule(
            id: value['id'] as String,
            topicKey: value['topicKey'] as String,
            text: value['text'] as String,
            version: value['version'] as int,
            status: value['status'] as String,
            approvals: value['approvals'] as int,
            requiredApprovals: value['requiredApprovals'] as int,
            myDecision: value['myDecision'] as String?,
            myPrivatePassReason: value['myPrivatePassReason'] as String?,
          );
        })
        .toList(growable: false);
    return TuesdayUiState(
      page: switch (rawStatus) {
        'answering' => TuesdayPage.answering,
        'review' => TuesdayPage.review,
        'revealed' => TuesdayPage.comparison,
        'incomplete' => TuesdayPage.review,
        _ => TuesdayPage.answering,
      },
      status: status,
      roundId: json['id'] as String?,
      roundVersion: json['version'] as int?,
      questions: questions,
      participants: participants,
      progress: progress == null
          ? null
          : TuesdayProgress(
              submitted: progress['submitted'] as int? ?? 0,
              required: progress['required'] as int? ?? 0,
              consented: progress['consented'] as int? ?? 0,
              requiredConsent: progress['requiredConsent'] as int? ?? 0,
            ),
      ownAnswers: ownAnswers,
      revealedAnswers: revealedAnswers,
      compatibility: compatibility,
      rules: rules,
    );
  }

  Map<String, dynamic>? _mapObject(Object? value) =>
      value is Map<String, dynamic> ? value : null;

  List<TuesdayAnswer> _answers(Object? value) {
    return (value as List<dynamic>? ?? const []).map((item) {
      final answer = item as Map<String, dynamic>;
      return TuesdayAnswer(
        topicKey: answer['topicKey'] as String,
        choiceKey: answer['choiceKey'] as String?,
        lastTime: answer['lastTime'] as String?,
        acceptance: switch (answer['acceptance'] as String?) {
          'fine' => AnswerAcceptance.fine,
          'depends' => AnswerAcceptance.depends,
          'not_ok' => AnswerAcceptance.notOk,
          _ => null,
        },
        note: answer['note'] as String?,
        nonNegotiable: answer['nonNegotiable'] as bool? ?? false,
      );
    }).toList(growable: false);
  }

  TuesdayCompatibility? _compatibility(Map<String, dynamic>? json) {
    if (json == null) return null;
    final pairs = (json['pairScores'] as List<dynamic>? ?? const [])
        .map(_pairScore)
        .whereType<TuesdayPairScore>()
        .toList(growable: false);
    final conflicts = (json['conflicts'] as List<dynamic>? ?? const [])
        .map((item) {
          final value = item as Map<String, dynamic>;
          return TuesdayConflict(
            leftParticipantId: value['leftParticipantId'] as String,
            rightParticipantId: value['rightParticipantId'] as String,
            topicKey: value['topicKey'] as String,
            severity: value['severity'] as String,
            kind: value['kind'] as String,
            message: value['message'] as String,
          );
        })
        .toList(growable: false);
    return TuesdayCompatibility(
      status: json['status'] as String? ?? 'needs_more_answers',
      pairScores: pairs,
      weakestPair: _pairScore(json['weakestPair']),
      conflicts: conflicts,
    );
  }

  HouseRule _rule(Map<String, dynamic> value) => HouseRule(
        id: value['id'] as String,
        topicKey: value['topicKey'] as String,
        text: value['text'] as String,
        version: value['version'] as int,
        status: value['status'] as String,
        approvals: value['approvals'] as int,
        requiredApprovals: value['requiredApprovals'] as int,
        myDecision: value['myDecision'] as String?,
        myPrivatePassReason: value['myPrivatePassReason'] as String?,
      );

  List<HouseRule> _replaceRule(HouseRule replacement) => [
        for (final rule in state.rules)
          if (rule.id == replacement.id) replacement else rule,
      ];

  TuesdayPairScore? _pairScore(Object? item) {
    if (item is! Map<String, dynamic>) return null;
    final value = item;
    return TuesdayPairScore(
      leftParticipantId: value['leftParticipantId'] as String,
      rightParticipantId: value['rightParticipantId'] as String,
      leftToRight: value['leftToRight'] as int,
      rightToLeft: value['rightToLeft'] as int,
      score: value['score'] as int?,
      coverage: value['coverage'] as int,
      needsMoreAnswers: value['needsMoreAnswers'] as bool,
    );
  }

  TuesdayUiState _copy({
    required TuesdayStatus status,
    String? feedback,
    List<HouseRule>? rules,
  }) {
    return TuesdayUiState(
      page: state.page,
      status: status,
      roundId: state.roundId,
      roundVersion: state.roundVersion,
      questions: state.questions,
      participants: state.participants,
      progress: state.progress,
      ownAnswers: state.ownAnswers,
      revealedAnswers: state.revealedAnswers,
      compatibility: state.compatibility,
      rules: rules ?? state.rules,
      feedback: feedback ?? state.feedback,
    );
  }
}
