import 'tuesday_test.dart';

const tuesdayQuestions = <TuesdayQuestion>[
  TuesdayQuestion(
    topicKey: 'dishes',
    prompt: 'It’s 10:45 pm. You cooked. The sink is full and you have an early call.',
    choices: ['wash_now', 'before_breakfast', 'take_turns'],
    weight: 10,
  ),
  TuesdayQuestion(
    topicKey: 'guests',
    prompt: 'A friend missed the last bus. They want to stay on the sofa tonight.',
    choices: ['message_group', 'ask_first', 'no_overnight_stays'],
    weight: 20,
  ),
  TuesdayQuestion(
    topicKey: 'noise',
    prompt: 'A work call runs past midnight. Someone gets up at six.',
    choices: ['headset_bedroom', 'living_room', 'finish_outside'],
    weight: 30,
  ),
  TuesdayQuestion(
    topicKey: 'chores',
    prompt: 'The cleaner cancels for a week. The bathroom needs attention.',
    choices: ['rotate_jobs', 'split_substitute', 'fixed_chores'],
    weight: 25,
  ),
  TuesdayQuestion(
    topicKey: 'money',
    prompt: 'One flatmate leaves early. The owner still holds the deposit. Who settles it?',
    choices: ['owner_refund', 'agreed_transfer', 'pause_and_check'],
    weight: 15,
  ),
];

const tuesdayLoading = TuesdayUiState(
  page: TuesdayPage.answering,
  status: TuesdayStatus.loading,
);

final tuesdayWaiting = TuesdayUiState(
  page: TuesdayPage.waiting,
  status: TuesdayStatus.ready,
  roundId: 'round_demo',
  roundVersion: 2,
  questions: tuesdayQuestions,
  participants: const [
    TuesdayParticipant(id: 'user_host', displayName: 'Asha', isCurrentUser: true),
    TuesdayParticipant(id: 'user_viewer', displayName: 'Neel', isCurrentUser: false),
    TuesdayParticipant(id: 'guest_meera', displayName: 'Meera', isCurrentUser: false),
  ],
  progress: TuesdayProgress(submitted: 2, required: 3, consented: 0, requiredConsent: 3),
  ownAnswers: const [],
);

final tuesdayRevealed = TuesdayUiState(
  page: TuesdayPage.comparison,
  status: TuesdayStatus.ready,
  roundId: 'round_demo',
  roundVersion: 2,
  questions: tuesdayQuestions,
  participants: const [
    TuesdayParticipant(id: 'user_host', displayName: 'Asha', isCurrentUser: true),
    TuesdayParticipant(id: 'user_viewer', displayName: 'Neel', isCurrentUser: false),
    TuesdayParticipant(id: 'guest_meera', displayName: 'Meera', isCurrentUser: false),
  ],
  progress: TuesdayProgress(submitted: 3, required: 3, consented: 3, requiredConsent: 3),
  compatibility: TuesdayCompatibility(
    status: 'ready',
    pairScores: const [],
    weakestPair: null,
    conflicts: [
      TuesdayConflict(
        leftParticipantId: 'user_host',
        rightParticipantId: 'user_viewer',
        topicKey: 'guests',
        severity: 'open',
        kind: 'difference',
        message: 'The answers differ and need a household rule.',
      ),
    ],
  ),
  rules: const [],
);
