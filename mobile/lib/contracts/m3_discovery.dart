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
}

enum M3Intent { needRoom, haveRoom, rentTogether, foundSomeone }

class M3LocationChoice {
  const M3LocationChoice({
    required this.code,
    required this.city,
    required this.stateCode,
    required this.localities,
    required this.assistedReviewAvailable,
  });

  final String code;
  final String city;
  final String stateCode;
  final List<String> localities;
  final bool assistedReviewAvailable;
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
  final String? doesKey;
  final String? acceptsKey;
  final bool hardLimit;
  final String? note;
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
  });

  final String id;
  final String locality;
  final String city;
  final String stateCode;
  final String roomType;
  final DateTime availableFrom;
  final int residents;
  final int? monthlyPaise;
  final int? moveInPaise;
  final List<Map<String, Object?>> monthlyItems;
  final List<Map<String, Object?>> upfrontItems;
  final String ownerAlias;
  final String matchStatus; // eligible or needs_details
  final List<String> matchReasons;
  final String? description;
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

  final String? city;
  final String? stateCode;
  final String? locality;
  final String? roomType;
  final int? monthlyCeilingPaise;
  final int? upfrontCeilingPaise;
  final DateTime? moveInFrom;
  final DateTime? moveInTo;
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
  });

  final M3Action action;
  final String? phone;
  final String? otp;
  final String? profileName;
  final M3Intent? intent;
  final M3LocationChoice? location;
  final List<M3Preference> preferences;
  final M3Filters? filters;
  final String? listingId;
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
  });

  final M3Page page;
  final M3Status status;
  final String? profileName;
  final M3Intent? intent;
  final List<M3LocationChoice> locations;
  final M3Filters filters;
  final List<M3ListingCard> listings;
  final List<M3ListingCard> savedListings;
  final String? nextCursor;
  final String? feedback;
}
