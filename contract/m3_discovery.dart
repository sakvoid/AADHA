// Shared Flutter M3 state and action contract. Presentation owns widgets only.
enum M3Page { signIn, profile, preferences, discover, saved, listingEditor }

enum M3Status { loading, ready, offline, unavailable, empty, needsDetails }

enum M3Action {
  back,
  retry,
  requestOtp,
  verifyOtp,
  saveProfile,
  savePreferences,
  chooseDestination,
  applyFilters,
  saveListing,
  unsaveListing,
  openListing,
  createListing,
  publishListing,
  closeListing,
  searchDestinations,
  loadMore,
  changePhone,
  editPreferences,
  updateListing,
  signOut,
}

enum M3Intent { needRoom, haveRoom, rentTogether, foundSomeone }

extension M3IntentWire on M3Intent {
  String get wireName => switch (this) {
    M3Intent.needRoom => 'need_room',
    M3Intent.haveRoom => 'have_room',
    M3Intent.rentTogether => 'rent_together',
    M3Intent.foundSomeone => 'found_someone',
  };
  static M3Intent fromWire(String value) => switch (value) {
    'need_room' => M3Intent.needRoom,
    'have_room' => M3Intent.haveRoom,
    'rent_together' => M3Intent.rentTogether,
    'found_someone' => M3Intent.foundSomeone,
    _ => throw FormatException('Unknown M3 intent: $value'),
  };
}

class M3LocationChoice {
  const M3LocationChoice({
    required this.code,
    required this.city,
    required this.stateCode,
    required this.localities,
    required this.assistedReviewAvailable,
    this.aliases = const [],
    this.pinCodes = const [],
  });
  final String code, city, stateCode;
  final List<String> localities;
  final bool assistedReviewAvailable;
  final List<String> aliases, pinCodes;
}

class M3Preference {
  const M3Preference({
    required this.topicKey,
    this.doesKey,
    this.acceptsKey,
    this.hardLimit = false,
    this.note,
  });
  final String topicKey;
  final String? doesKey, acceptsKey, note;
  final bool hardLimit;
}

class M3ListingCard {
  const M3ListingCard({
    required this.id,
    required this.locality,
    required this.city,
    required this.stateCode,
    required this.roomType,
    required this.availableFrom,
    required this.residents,
    required this.monthlyPaise,
    required this.moveInPaise,
    required this.monthlyItems,
    required this.upfrontItems,
    required this.ownerAlias,
    required this.matchStatus,
    required this.matchReasons,
    this.description,
    this.revision,
    this.status = 'live',
    this.canEdit = false,
  });
  final String id,
      locality,
      city,
      stateCode,
      roomType,
      ownerAlias,
      matchStatus,
      status;
  final DateTime availableFrom;
  final int residents;
  final int? monthlyPaise, moveInPaise, revision;
  final List<Map<String, Object?>> monthlyItems, upfrontItems;
  final List<String> matchReasons;
  final String? description;
  final bool canEdit;
}

class M3Filters {
  const M3Filters({
    this.city,
    this.stateCode,
    this.locality,
    this.roomType,
    this.monthlyCeilingPaise,
    this.upfrontCeilingPaise,
    this.moveInFrom,
    this.moveInTo,
  });
  final String? city, stateCode, locality, roomType;
  final int? monthlyCeilingPaise, upfrontCeilingPaise;
  final DateTime? moveInFrom, moveInTo;
}

enum M3SignInStep { phone, code }

enum M3ListingStage { draft, live, closed }

class M3CostInput {
  const M3CostInput({required this.key, this.amountPaise});
  final String key;
  final int? amountPaise;
}

class M3ListingDraft {
  const M3ListingDraft({
    this.id,
    this.revision,
    this.stage = M3ListingStage.draft,
    required this.city,
    required this.stateCode,
    required this.locality,
    required this.roomType,
    required this.availableFrom,
    required this.residents,
    required this.monthlyItems,
    required this.upfrontItems,
    this.description,
    this.householdPreferences = const [],
  });
  final String? id;
  final int? revision;
  final M3ListingStage stage;
  final String city, stateCode, locality, roomType;
  final DateTime availableFrom;
  final int residents;
  final List<M3CostInput> monthlyItems, upfrontItems;
  final String? description;
  final List<M3Preference> householdPreferences;
}

class M3PreferenceTopic {
  const M3PreferenceTopic({
    required this.topicKey,
    required this.label,
    required this.doesOptions,
    required this.acceptsOptions,
  });
  final String topicKey, label;
  final Map<String, String> doesOptions, acceptsOptions;
}

class M3ActionEvent {
  const M3ActionEvent(
    this.action, {
    this.phone,
    this.otp,
    this.profileName,
    this.intent,
    this.location,
    this.preferences = const [],
    this.filters,
    this.listingId,
    this.birthDate,
    this.homeCity,
    this.moveInDate,
    this.query,
    this.draft,
  });
  final M3Action action;
  final String? phone, otp, profileName, listingId, homeCity, query;
  final M3Intent? intent;
  final M3LocationChoice? location;
  final List<M3Preference> preferences;
  final M3Filters? filters;
  final DateTime? birthDate, moveInDate;
  final M3ListingDraft? draft;
}

class M3UiState {
  const M3UiState({
    required this.page,
    required this.status,
    this.profileName,
    this.intent,
    this.locations = const [],
    this.filters = const M3Filters(),
    this.listings = const [],
    this.savedListings = const [],
    this.nextCursor,
    this.feedback,
    this.errorCode,
    this.busy = false,
    this.signInStep = M3SignInStep.phone,
    this.maskedPhone,
    this.homeCity,
    this.moveInDate,
    this.preferenceTopics = const [],
    this.preferences = const [],
    this.draft,
    this.searchingLocations = false,
    this.loadingMore = false,
    this.savingIds = const <String>{},
    this.unavailableSavedIds = const [],
  });
  final M3Page page;
  final M3Status status;
  final String? profileName,
      nextCursor,
      feedback,
      errorCode,
      maskedPhone,
      homeCity;
  final M3Intent? intent;
  final List<M3LocationChoice> locations;
  final M3Filters filters;
  final List<M3ListingCard> listings, savedListings;
  final bool busy, searchingLocations, loadingMore;
  final M3SignInStep signInStep;
  final DateTime? moveInDate;
  final List<M3PreferenceTopic> preferenceTopics;
  final List<M3Preference> preferences;
  final M3ListingDraft? draft;
  final Set<String> savingIds;
  final List<String> unavailableSavedIds;
}
