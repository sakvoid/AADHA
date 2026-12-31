import 'package:shared_living/contracts/tuesday_test.dart';
import 'package:shared_living/core/api/api_client.dart';

class TuesdayRepository {
  const TuesdayRepository(this._api);

  final AadhaApiClient _api;

  Future<Map<String, dynamic>> createRound(String roomId) =>
      _api.send('POST', '/v1/rooms/$roomId/comparisons');

  Future<Map<String, dynamic>> previewInvite(String inviteId) =>
      _api.get('/v1/guest/invites/$inviteId/preview');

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

  Future<Map<String, dynamic>> approveParticipant({
    required String roomId,
    required String participantId,
  }) => _api.send(
        'POST',
        '/v1/rooms/$roomId/participants/$participantId/approve',
      );

  Future<Map<String, dynamic>> readRound(String roundId) =>
      _api.get('/v1/comparisons/$roundId');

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
}
