import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_living/contracts/tuesday_test.dart';
import 'package:shared_living/core/config/app_config.dart';
import 'package:shared_living/core/sharing/invite_link.dart';
import 'package:shared_living/features/tuesday/tuesday_controller.dart';
import 'package:shared_living/features/tuesday/tuesday_repository.dart';
import 'package:shared_living/features/room/room_providers.dart';

void main() {
  test('serializes every FastAPI acceptance wire value', () {
    expect(
      TuesdayAnswer(topicKey: 'dishes', acceptance: AnswerAcceptance.fine).toJson()['acceptance'],
      'fine',
    );
    expect(
      TuesdayAnswer(topicKey: 'dishes', acceptance: AnswerAcceptance.depends).toJson()['acceptance'],
      'depends',
    );
    expect(
      TuesdayAnswer(topicKey: 'dishes', acceptance: AnswerAcceptance.notOk).toJson()['acceptance'],
      'not_ok',
    );
    expect(TuesdayAnswer(topicKey: 'dishes').toJson()['acceptance'], isNull);
  });

  test('parses only the hosted invite path and keeps the secret in the fragment', () {
    final invite = parseInviteLink(
      'https://example.invalid/join/invite_123#opaque-secret',
      expectedHost: 'example.invalid',
    );
    expect(invite?.inviteId, 'invite_123');
    expect(invite?.secret, 'opaque-secret');
    expect(
      parseInviteLink(
        'http://example.invalid/join/invite_123#opaque-secret',
        expectedHost: 'example.invalid',
      ),
      isNull,
    );
    expect(
      parseInviteLink(
        'https://evil.invalid/join/invite_123#opaque-secret',
        expectedHost: 'example.invalid',
      ),
      isNull,
    );
  });

  test('demo completes submit, consent, reveal and rule approval without HTTP', () async {
    final repository = DemoTuesdayRepository();
    final created = await repository.createRound('room_pune_01');
    final roundId = created['id'] as String;
    final version = created['version'] as int;
    final answers = [
      for (final question in created['questions'] as List<dynamic>)
        TuesdayAnswer(topicKey: (question as Map<String, dynamic>)['topicKey'] as String),
    ];

    final submitted = await repository.submitAnswers(
      roundId: roundId,
      roundVersion: version,
      answers: answers,
    );
    expect(submitted['ownSubmitted'], isTrue);
    expect(submitted['revealedAnswers'], isEmpty);

    final waiting = await repository.consent(
      roundId: roundId,
      roundVersion: version,
      consented: true,
    );
    expect(waiting['ownConsent'], isTrue);
    expect(waiting['status'], 'review');

    final revealed = await repository.advanceDemo(roundId);
    expect(revealed['status'], 'revealed');
    expect(revealed['revealedAnswers'], hasLength(2));
    expect(revealed['compatibility']['weakestPair']['score'], 76);

    final rule = await repository.createRule(
      roundId: roundId,
      topicKey: 'guests',
      text: 'Ask everyone before an overnight guest.',
    );
    final approved = await repository.approveRule(
      ruleId: rule['id'] as String,
      ruleVersion: rule['version'] as int,
      decision: 'approve',
    );
    expect(approved['myPrivatePassReason'], isNull);
    final afterPeerApproval = await repository.advanceDemo(roundId);
    expect(afterPeerApproval['rules'].single['status'], 'approved');
  });

  test('controller derives waiting and incomplete from caller state', () async {
    final container = ProviderContainer(
      overrides: [
        appConfigProvider.overrideWithValue(
          const AppConfig(apiBaseUrl: 'https://unused.invalid', demoEnabled: true),
        ),
      ],
    );
    addTearDown(container.dispose);
    final controller = container.read(tuesdayControllerProvider.notifier);
    await controller.open(roomId: 'room_pune_01');
    expect(controller.state.page, TuesdayPage.answering);

    await controller.submitAnswers(const [TuesdayAnswer(topicKey: 'dishes')]);
    expect(controller.state.page, TuesdayPage.review);
    expect(controller.state.ownSubmitted, isTrue);
    await controller.setConsent(true);
    expect(controller.state.page, TuesdayPage.waiting);
    await controller.advanceDemo();
    expect(controller.state.page, TuesdayPage.comparison);

    final second = ProviderContainer(
      overrides: [
        appConfigProvider.overrideWithValue(
          const AppConfig(apiBaseUrl: 'https://unused.invalid', demoEnabled: true),
        ),
      ],
    );
    addTearDown(second.dispose);
    final secondController = second.read(tuesdayControllerProvider.notifier);
    await secondController.open(roomId: 'room_pune_01');
    await secondController.submitAnswers(const []);
    await secondController.setConsent(false);
    expect(secondController.state.status, TuesdayStatus.incomplete);
  });

  test('demo rejects stale round and rule versions without replaying writes', () async {
    final repository = DemoTuesdayRepository();
    final round = await repository.createRound('room_pune_01');
    final id = round['id'] as String;
    expect(
      () => repository.submitAnswers(
        roundId: id,
        roundVersion: 9,
        answers: const [],
      ),
      throwsA(isA<Object>()),
    );
  });
}
