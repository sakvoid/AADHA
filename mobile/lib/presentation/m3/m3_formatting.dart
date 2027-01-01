import 'package:shared_living/contracts/m3_discovery.dart';

/// Pure formatting, parsing, and label helpers for AADHA M3.
/// Never computes eligibility scores, ranks listings, or invents missing data.
abstract final class M3Formatting {
  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const Map<String, String> _roomTypeLabels = {
    'private_room': 'Private room',
    'shared_room': 'Shared room',
    'entire_flat': 'Entire flat',
    'private_3bhk': 'Private room in a 3 BHK',
    'private_2bhk': 'Private room in a 2 BHK',
    'shared_2bhk': 'Shared room in a 2 BHK',
  };

  static const Map<String, String> costKeyLabels = {
    'rent': 'Rent',
    'maintenance': 'Maintenance',
    'cook_cleaner': 'Cook and cleaner',
    'utilities': 'Utilities',
    'first_month': 'First month',
    'refundable_deposit': 'Refundable deposit',
    'setup': 'Setup & furniture',
    'brokerage': 'Brokerage',
  };

  static const List<String> commonMonthlyKeys = [
    'rent',
    'maintenance',
    'cook_cleaner',
    'utilities',
  ];

  static const List<String> commonUpfrontKeys = [
    'first_month',
    'refundable_deposit',
    'setup',
    'brokerage',
  ];

  /// Formats integer INR paise with Indian digit grouping.
  /// - Preserves any nonzero paise (e.g. `1790050` -> `₹17,900.50`).
  /// - Preserves genuine `0` as `₹0`.
  /// - Displays `null` as `"Ask resident"` (never zero).
  static String formatPaise(int? paise) {
    if (paise == null) return 'Ask resident';
    final negative = paise < 0;
    final absPaise = paise.abs();
    final rupees = absPaise ~/ 100;
    final remPaise = absPaise % 100;

    final digits = rupees.toString();
    final String grouped;
    if (digits.length <= 3) {
      grouped = digits;
    } else {
      final lastThree = digits.substring(digits.length - 3);
      var prefix = digits.substring(0, digits.length - 3);
      final groups = <String>[];
      while (prefix.length > 2) {
        groups.insert(0, prefix.substring(prefix.length - 2));
        prefix = prefix.substring(0, prefix.length - 2);
      }
      groups.insert(0, prefix);
      grouped = '${groups.join(',')},$lastThree';
    }

    final sign = negative ? '-' : '';
    if (remPaise == 0) return '$sign₹$grouped';
    final paiseStr = remPaise.toString().padLeft(2, '0');
    return '$sign₹$grouped.$paiseStr';
  }

  /// Parses a user-entered rupee string into integer paise using pure integer
  /// arithmetic (no floating-point rounding).
  /// - Returns `null` for blank input.
  /// - Rejects negatives and more than 2 fractional digits with [FormatException].
  static int? parseRupeesToPaise(String raw) {
    final cleaned = raw.replaceAll(',', '').replaceAll('₹', '').trim();
    if (cleaned.isEmpty) return null;
    if (cleaned.startsWith('-')) {
      throw const FormatException('Amount cannot be negative.');
    }
    final dotIndex = cleaned.indexOf('.');
    if (dotIndex != -1 && cleaned.indexOf('.', dotIndex + 1) != -1) {
      throw const FormatException('Enter a valid rupee amount.');
    }
    if (dotIndex != -1) {
      final frac = cleaned.substring(dotIndex + 1);
      if (frac.length > 2) {
        throw const FormatException('Use at most 2 decimal places for paise.');
      }
    }
    final match = RegExp(r'^(\d+)(?:\.(\d{1,2}))?$').firstMatch(cleaned);
    if (match == null) {
      throw const FormatException('Enter digits only (e.g. 15500 or 15500.50).');
    }
    final rupees = int.parse(match.group(1)!);
    final fraction = (match.group(2) ?? '').padRight(2, '0');
    final paise = int.parse(fraction);
    return rupees * 100 + paise;
  }

  /// Converts integer paise back into a clean editable rupee string without floats.
  static String paiseToInput(int? paise) {
    if (paise == null) return '';
    final rupees = paise ~/ 100;
    final rem = paise % 100;
    if (rem == 0) return rupees.toString();
    return '$rupees.${rem.toString().padLeft(2, '0')}';
  }

  /// Sums integer paise only when EVERY item is known. Returns `null` if any
  /// row is unknown or the list is empty (never presents an incomplete sum).
  static int? sumCostInputs(List<M3CostInput> items) {
    if (items.isEmpty) return null;
    var total = 0;
    for (final item in items) {
      final amount = item.amountPaise;
      if (amount == null) return null;
      total += amount;
    }
    return total;
  }

  /// Computes a neutral absolute difference string only when BOTH values are
  /// known. Never picks a winner or assumes zero for missing values.
  static String? formatDifference(int? leftPaise, int? rightPaise) {
    if (leftPaise == null || rightPaise == null) return null;
    final diff = (leftPaise - rightPaise).abs();
    if (diff == 0) return 'Same';
    return '${formatPaise(diff)} apart';
  }

  /// Calendar date-only normalization (no UTC shift).
  static DateTime dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  static String formatDate(DateTime date) {
    final month = _months[(date.month - 1).clamp(0, 11)];
    return '${date.day} $month ${date.year}';
  }

  static String formatShortDate(DateTime date) {
    final month = _months[(date.month - 1).clamp(0, 11)];
    return '${date.day} $month';
  }

  static String formatStateCode(String stateCode) {
    final stripped = stateCode.replaceFirst(RegExp(r'^IN-'), '').trim();
    return stripped.isEmpty ? stateCode : stripped;
  }

  static String formatCityWithState(String city, String stateCode) {
    final code = formatStateCode(stateCode);
    if (code.isEmpty) return city;
    return '$city, $code';
  }

  static String formatLocationChoice(M3LocationChoice choice) {
    return formatCityWithState(choice.city, choice.stateCode);
  }

  static String formatRoomType(String raw) {
    return _roomTypeLabels[raw] ?? _humanize(raw);
  }

  static String formatCostKey(String raw) {
    return costKeyLabels[raw] ?? _humanize(raw);
  }

  static String formatIntentLabel(M3Intent intent) {
    return switch (intent) {
      M3Intent.needRoom => 'I need a room',
      M3Intent.haveRoom => 'I have a room',
      M3Intent.rentTogether => 'Let’s find a place together',
      M3Intent.foundSomeone => 'I already have someone in mind',
    };
  }

  static String formatIntentSubtitle(M3Intent intent) {
    return switch (intent) {
      M3Intent.needRoom => 'Browse verified costs and household routines.',
      M3Intent.haveRoom => 'List a vacancy and review incoming flatmates.',
      M3Intent.rentTogether => 'Pair up first, then search for a flat together.',
      M3Intent.foundSomeone => 'Run a private comparison with someone you know.',
    };
  }

  static String formatStageLabel(M3ListingStage stage) {
    return switch (stage) {
      M3ListingStage.draft => 'Draft',
      M3ListingStage.live => 'Live',
      M3ListingStage.closed => 'Closed',
    };
  }

  static String formatErrorCode(String? code, String? fallback) {
    if (fallback != null && fallback.isNotEmpty) return fallback;
    return switch (code) {
      'otp_invalid' => 'That code didn’t match. Double-check and try again.',
      'adult_required' =>
        'You must be 18 or older to use AADHA.',
      'stale_revision' =>
        'This listing was updated elsewhere. Reload the latest version before saving.',
      'rate_limited' =>
        'Too many attempts. Wait a moment and try again.',
      'forbidden' =>
        'You do not have permission to perform this action.',
      'unavailable' =>
        'This service is temporarily unavailable. Try again shortly.',
      _ => 'Something went wrong. Please check your details and try again.',
    };
  }

  /// Safely reads `key` from a contract `Map<String, Object?>` cost item.
  static String readItemKey(Map<String, Object?> item) {
    final raw = item['key'];
    return raw is String ? raw : 'item';
  }

  /// Safely reads `amountPaise` from a contract `Map<String, Object?>` cost item.
  static int? readItemPaise(Map<String, Object?> item) {
    final raw = item['amountPaise'];
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    return null;
  }

  /// Converts server-provided `matchReasons` into neutral prompts while
  /// preserving unknown labels gracefully.
  static ({String label, bool isAligned, bool needsDiscussion}) formatReason(
    String raw,
  ) {
    final trimmed = raw.trim();
    if (!trimmed.contains(':')) {
      return (
        label: _humanize(trimmed),
        isAligned: false,
        needsDiscussion: false,
      );
    }

    final parts = trimmed.split(':');
    final topic = _humanize(parts.first.trim());
    final outcomeRaw = parts.sublist(1).join(':').trim().toLowerCase();

    return switch (outcomeRaw) {
      'aligned' || 'match' || 'compatible' => (
          label: '$topic: aligned',
          isAligned: true,
          needsDiscussion: false,
        ),
      'discuss' || 'negotiable' || 'open' => (
          label: '$topic: worth discussing',
          isAligned: false,
          needsDiscussion: true,
        ),
      'needs_details' || 'unknown' || 'missing' => (
          label: '$topic: ask resident',
          isAligned: false,
          needsDiscussion: true,
        ),
      'conflict' || 'mismatch' => (
          label: '$topic: differs',
          isAligned: false,
          needsDiscussion: true,
        ),
      _ => (
          label: '$topic: ${_humanize(outcomeRaw)}',
          isAligned: false,
          needsDiscussion: false,
        ),
    };
  }

  static String residentsSummary(int residents) {
    if (residents == 1) return '1 current resident';
    return '$residents current residents';
  }

  static String storySentence(M3ListingCard card) {
    final supplied = card.description?.trim();
    if (supplied != null && supplied.isNotEmpty) return supplied;
    final room = formatRoomType(card.roomType);
    final date = formatShortDate(card.availableFrom);
    final who = card.residents == 1
        ? '1 resident lives here'
        : '${card.residents} residents live here';
    return '$room in ${card.locality} from $date. $who; posted by ${card.ownerAlias}.';
  }

  static int countActiveFilters(M3Filters f) {
    var count = 0;
    if (f.locality != null && f.locality!.isNotEmpty) count++;
    if (f.roomType != null && f.roomType!.isNotEmpty) count++;
    if (f.monthlyCeilingPaise != null) count++;
    if (f.upfrontCeilingPaise != null) count++;
    if (f.moveInFrom != null || f.moveInTo != null) count++;
    return count;
  }

  static String humanizeKey(String raw) => _humanize(raw);

  static String _humanize(String raw) {
    final cleaned = raw.replaceAll('_', ' ').trim();
    if (cleaned.isEmpty) return raw;
    return cleaned[0].toUpperCase() + cleaned.substring(1);
  }
}

abstract final class M3Strings {
  static const discoverTitle = 'Discover';
  static const savedTitle = 'Saved rooms';
  static const signInTitle = 'Sign in';
  static const profileTitle = 'Profile';
  static const preferencesTitle = 'Preferences';
  static const listingEditorTitle = 'Listing';
  static const eachMonth = 'Each month';
  static const toMoveIn = 'To move in';
  static const worthAsking = 'Worth asking about';
  static const askResident = 'Ask resident';
  static const offlineTitle = 'You appear to be offline.';
  static const unavailableTitle = 'Discovery unavailable';
  static const emptyDiscoverTitle = 'No rooms fit these limits yet';
  static const emptySavedTitle = 'No saved rooms yet';
}
