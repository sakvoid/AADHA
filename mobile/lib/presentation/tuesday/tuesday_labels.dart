import 'package:shared_living/contracts/tuesday_test.dart';

/// Centralized conversational copy helpers for the Tuesday Test.
/// Preserves original `topicKey` and `choiceKey` values in all emitted events.
abstract final class TuesdayLabels {
  static const Map<String, String> _topicTitles = {
    'dishes': 'Late-night dishes',
    'guests': 'Overnight guests',
    'noise': 'Midnight calls',
    'chores': 'When the cleaner cancels',
    'money': 'Deposit handover',
  };

  static const Map<String, String> _topicShort = {
    'dishes': 'Dishes',
    'guests': 'Guests',
    'noise': 'Noise',
    'chores': 'Chores',
    'money': 'Deposit',
  };

  static const Map<String, String> _choiceLabels = {
    // Dishes
    'wash_now': 'Wash up now',
    'before_breakfast': 'Before breakfast',
    'take_turns': 'Take turns clearing',
    // Guests
    'message_group': 'Message the group',
    'ask_first': 'Ask everyone first',
    'no_overnight_stays': 'No overnight stays',
    // Noise
    'headset_bedroom': 'Headset in bedroom',
    'living_room': 'Move to living room',
    'finish_outside': 'Step outside to finish',
    // Chores
    'rotate_jobs': 'Rotate jobs evenly',
    'split_substitute': 'Split a substitute',
    'fixed_chores': 'Assign fixed chores',
    // Money
    'owner_refund': 'Owner confirms refund',
    'agreed_transfer': 'Agreed transfer',
    'pause_and_check': 'Pause and double-check',
  };

  static const Map<String, String> _choiceMicrocopy = {
    'wash_now': 'Clear the sink before heading to bed.',
    'before_breakfast': 'Leave it overnight, done first thing.',
    'take_turns': 'Share the reset across the flat.',
    'message_group': 'A quick heads-up is usually enough.',
    'ask_first': 'Check in with everyone before saying yes.',
    'no_overnight_stays': 'Keep nights strictly for residents.',
    'headset_bedroom': 'Keep volume low behind a closed door.',
    'living_room': 'Take calls in the common area away from doors.',
    'finish_outside': 'Wrap up late calls on the balcony or corridor.',
    'rotate_jobs': 'Take turns until the regular schedule returns.',
    'split_substitute': 'Pool together for temporary help.',
    'fixed_chores': 'Each person owns one specific area.',
    'owner_refund': 'Wait for written confirmation from the owner.',
    'agreed_transfer': 'Settle directly once everyone signs off.',
    'pause_and_check': 'Hold transfers until terms are crystal clear.',
  };

  static String topicTitle(String topicKey) {
    return _topicTitles[topicKey] ?? _humanize(topicKey);
  }

  static String topicShort(String topicKey) {
    return _topicShort[topicKey] ?? _humanize(topicKey);
  }

  static String choiceLabel(String choiceKey) {
    return _choiceLabels[choiceKey] ?? _humanize(choiceKey);
  }

  static String? choiceMicrocopy(String choiceKey) {
    return _choiceMicrocopy[choiceKey];
  }

  static String acceptanceLabel(AnswerAcceptance acceptance) {
    return switch (acceptance) {
      AnswerAcceptance.fine => 'Fine with me',
      AnswerAcceptance.depends => 'It depends',
      AnswerAcceptance.notOk => 'Not okay',
    };
  }

  static String ruleStatusLabel(String status) {
    return switch (status) {
      'approved' => 'Approved',
      'needs_discussion' => 'Needs discussion',
      _ => 'Draft',
    };
  }

  static String participantName(
    List<TuesdayParticipant> participants,
    String participantId,
  ) {
    for (final p in participants) {
      if (p.id == participantId) {
        return p.isCurrentUser ? '${p.displayName} (You)' : p.displayName;
      }
    }
    return 'Housemate';
  }

  static String _humanize(String raw) {
    final cleaned = raw.replaceAll('_', ' ').trim();
    if (cleaned.isEmpty) return 'Topic';
    return cleaned[0].toUpperCase() + cleaned.substring(1);
  }
}

/// Centralized strings for easy future localisation across English, Hindi,
/// and Kannada.
abstract final class TuesdayStrings {
  static const screenTitle = 'The Tuesday Test';
  static const inviteTitle = 'Private invite';
  static const joinTitle = 'Join flatmate round';
  static const reviewTitle = 'Review privately';
  static const waitingTitle = 'Waiting room';
  static const comparisonTitle = 'Shared reveal';
  static const ruleEditorTitle = 'House rule';

  static const moreAnswersNeeded = 'More answers needed';
  static const skippedLabel = 'Skipped · stays open';
  static const firmBoundaryLabel = 'Firm boundary';
  static const offlineTitle = 'You appear to be offline.';
  static const unavailableTitle = 'Round no longer available';
  static const pendingApprovalTitle = 'Waiting for host approval';
  static const incompleteTitle = 'This round closed early';
}


