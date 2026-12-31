from dataclasses import dataclass, field
from datetime import date, datetime, timedelta, timezone
import hashlib
import hmac
import re
import secrets
from uuid import uuid4

from .auth import issue_session_token
from .config import settings
from .domain import CostItem, Identity, calculate_total
from .errors import ApiError


def _now() -> datetime:
    return datetime.now(timezone.utc)


def _normalise_phone(phone: str) -> str:
    compact = re.sub(r"[^0-9+]", "", phone)
    digits = compact[1:] if compact.startswith("+") else compact
    if digits.startswith("0") and len(digits) == 11:
        digits = digits[1:]
    if len(digits) == 10:
        digits = "91" + digits
    if not digits.isdigit() or len(digits) < 10 or len(digits) > 15:
        raise ApiError(422, "invalid_phone")
    return digits


def _digest(value: str) -> str:
    key = settings.invite_digest_key or "local-only-m3-key"
    return hmac.new(key.encode(), value.encode(), hashlib.sha256).hexdigest()


def _is_adult(birth_date: date) -> bool:
    today = date.today()
    return (today.year - birth_date.year - ((today.month, today.day) < (birth_date.month, birth_date.day))) >= 18


@dataclass
class OtpChallenge:
    id: str
    phone_hash: str
    code_digest: str
    expires_at: datetime
    used: bool = False
    attempts: int = 0


@dataclass
class Account:
    id: str
    phone_hash: str
    adult: bool
    birth_year: int
    created_at: datetime


@dataclass
class Profile:
    user_id: str
    display_name: str
    intent: str = "need_room"
    home_city: str | None = None
    move_in_date: date | None = None
    preferences: dict[str, "Preference"] = field(default_factory=dict)


@dataclass(frozen=True)
class Preference:
    topic_key: str
    does_key: str | None
    accepts_key: str | None
    hard_limit: bool
    note: str | None


@dataclass
class Listing:
    id: str
    owner_id: str
    locality: str
    city: str
    state_code: str
    room_type: str
    available_from: date
    residents: int
    monthly_items: list[CostItem]
    upfront_items: list[CostItem]
    description: str | None
    household_preferences: dict[str, Preference]
    status: str = "draft"
    revision: int = 1
    created_at: datetime = field(default_factory=_now)
    confirmed_at: datetime | None = None


@dataclass(frozen=True)
class Location:
    code: str
    city: str
    state_code: str
    localities: tuple[str, ...]
    aliases: tuple[str, ...]
    pin_codes: tuple[str, ...]
    assisted_review: bool = False


LOCATIONS: tuple[Location, ...] = (
    Location("blr", "Bengaluru", "IN-KA", ("Whitefield", "Sarjapur Road", "Marathahalli"), ("Bangalore",), ("560066", "560037"), True),
    Location("pune", "Pune", "IN-MH", ("Baner", "Hinjewadi", "Viman Nagar"), (), ("411045", "411057")),
    Location("mng", "Mangaluru", "IN-KA", ("Kadri", "Kottara", "Bejai"), ("Mangalore",), ("575001",)),
    Location("hyd", "Hyderabad", "IN-TS", ("Gachibowli", "Madhapur", "Kondapur"), (), ("500032", "500081")),
    Location("chn", "Chennai", "IN-TN", ("Adyar", "Velachery", "Perungudi"), (), ("600042", "600096")),
    Location("koch", "Kochi", "IN-KL", ("Kakkanad", "Edappally", "Fort Kochi"), (), ("682030", "682024")),
    Location("del", "New Delhi", "IN-DL", ("Saket", "Dwarka", "Hauz Khas"), ("Delhi",), ("110017", "110075")),
    Location("mum", "Mumbai", "IN-MH", ("Andheri", "Powai", "Bandra"), (), ("400053", "400076")),
)

# This is an intentionally extensible launch catalogue, not an India-wide
# availability claim. Add reviewed destinations here as coverage expands.
PREFERENCE_TOPICS: tuple[dict, ...] = (
    {"topicKey": "sleep", "label": "Sleep and quiet hours", "doesOptions": {"early_sleeper": "Sleeps early", "late_sleeper": "Sleeps late", "flexible": "Flexible"}, "acceptsOptions": {"quiet_after_10": "Quiet after 10 pm", "quiet_after_11": "Quiet after 11 pm", "flexible": "Flexible"}},
    {"topicKey": "pets", "label": "Pets", "doesOptions": {"no_pets": "No pets", "cats": "Has cats", "dogs": "Has dogs"}, "acceptsOptions": {"no_pets": "No pets", "cats_ok": "Cats are okay", "dogs_ok": "Dogs are okay"}},
    {"topicKey": "smoking", "label": "Smoking", "doesOptions": {"no_smoking": "Does not smoke", "smokes_outside": "Smokes outside", "smokes_home": "Smokes at home"}, "acceptsOptions": {"no_smoking": "No smoking", "outside_ok": "Outside smoking is okay", "flexible": "Flexible"}},
    {"topicKey": "cleaning", "label": "Cleaning", "doesOptions": {"daily": "Cleans daily", "weekly": "Cleans weekly", "relaxed": "Relaxed about cleaning"}, "acceptsOptions": {"daily": "Daily cleaning", "weekly": "Weekly cleaning", "relaxed": "Relaxed"}},
    {"topicKey": "guests", "label": "Guests", "doesOptions": {"rare_guests": "Rare guests", "regular_guests": "Regular guests", "overnight": "Overnight guests"}, "acceptsOptions": {"rare_guests": "Rare guests okay", "regular_guests": "Regular guests okay", "overnight": "Overnight guests okay"}},
    {"topicKey": "noise", "label": "Noise", "doesOptions": {"quiet": "Usually quiet", "moderate": "Moderate noise", "social": "Social home"}, "acceptsOptions": {"quiet": "Quiet home", "moderate": "Moderate noise okay", "social": "Social home okay"}},
)


class M3Store:
    def __init__(self):
        self.challenges: dict[str, OtpChallenge] = {}
        self.accounts: dict[str, Account] = {}
        self.phone_to_account: dict[str, str] = {}
        self.profiles: dict[str, Profile] = {}
        self.listings: dict[str, Listing] = {}
        self.saved: dict[str, set[str]] = {}
        self.debug_codes: dict[str, str] = {}
        self._seed_fictional_listing()

    def request_otp(self, phone: str) -> dict:
        normalised = _normalise_phone(phone)
        challenge_id = f"challenge_{uuid4().hex}"
        code = f"{secrets.randbelow(1_000_000):06d}"
        self.challenges[challenge_id] = OtpChallenge(
            id=challenge_id,
            phone_hash=_digest(normalised),
            code_digest=_digest(code),
            expires_at=_now() + timedelta(minutes=10),
        )
        if not settings.is_production:
            self.debug_codes[challenge_id] = code
        return {
            "challengeId": challenge_id,
            "expiresAt": self.challenges[challenge_id].expires_at,
            "delivery": "sms",
        }

    def verify_otp(self, challenge_id: str, code: str, birth_date: date, display_name: str) -> dict:
        challenge = self.challenges.get(challenge_id)
        if challenge is None or challenge.used or challenge.expires_at <= _now():
            raise ApiError(401, "otp_invalid")
        challenge.attempts += 1
        if challenge.attempts > 5 or not hmac.compare_digest(challenge.code_digest, _digest(code)):
            raise ApiError(401, "otp_invalid")
        if not _is_adult(birth_date):
            raise ApiError(403, "adult_required")
        challenge.used = True
        account_id = self.phone_to_account.get(challenge.phone_hash)
        if account_id is None:
            account_id = f"user_{uuid4().hex}"
            self.accounts[account_id] = Account(
                id=account_id,
                phone_hash=challenge.phone_hash,
                adult=True,
                birth_year=birth_date.year,
                created_at=_now(),
            )
            self.phone_to_account[challenge.phone_hash] = account_id
        self.profiles.setdefault(account_id, Profile(user_id=account_id, display_name=display_name.strip()))
        self.profiles[account_id].display_name = display_name.strip()
        return {
            "accessToken": issue_session_token(account_id, True),
            "expiresInSeconds": 3600,
            "user": {"id": account_id, "adult": True, "displayName": display_name.strip()},
        }

    def read_profile(self, identity: Identity) -> dict:
        profile = self._profile(identity)
        return self._profile_view(profile)

    def update_profile(self, identity: Identity, body: dict) -> dict:
        profile = self._profile(identity)
        profile.display_name = body["displayName"].strip()
        profile.intent = body["intent"]
        profile.home_city = body.get("homeCity")
        profile.move_in_date = body.get("moveInDate")
        return self._profile_view(profile)

    def update_preferences(self, identity: Identity, preferences: list[dict]) -> dict:
        profile = self._profile(identity)
        updated: dict[str, Preference] = {}
        for item in preferences:
            topic_key = item["topicKey"]
            if topic_key in updated:
                raise ApiError(422, "duplicate_preference")
            updated[topic_key] = Preference(
                topic_key=topic_key,
                does_key=item.get("doesKey"),
                accepts_key=item.get("acceptsKey"),
                hard_limit=bool(item.get("hardLimit", False)),
                note=item.get("note"),
            )
        profile.preferences = updated
        return self._profile_view(profile)

    def search_locations(self, query: str | None) -> list[dict]:
        needle = (query or "").strip().lower()
        matches = []
        for location in LOCATIONS:
            haystack = " ".join((location.city, location.state_code, *location.aliases, *location.localities, *location.pin_codes)).lower()
            if not needle or needle in haystack:
                matches.append(self._location_view(location))
        return matches

    def preference_topics(self) -> list[dict]:
        return [dict(topic, doesOptions=dict(topic["doesOptions"]), acceptsOptions=dict(topic["acceptsOptions"])) for topic in PREFERENCE_TOPICS]

    def owner_listings(self, identity: Identity) -> dict:
        self._require_adult(identity)
        listings = [listing for listing in self.listings.values() if listing.owner_id == identity.user_id]
        listings.sort(key=lambda listing: listing.created_at, reverse=True)
        return {"items": [self._listing_view(listing, identity) for listing in listings]}

    def create_listing(self, identity: Identity, body: dict) -> dict:
        self._require_adult(identity)
        location = self._canonical_location(body["city"], body["stateCode"], body["locality"])
        listing = Listing(
            id=f"listing_{uuid4().hex}",
            owner_id=identity.user_id,
            locality=body["locality"].strip(),
            city=location.city,
            state_code=location.state_code,
            room_type=body["roomType"],
            available_from=body["availableFrom"],
            residents=body["residents"],
            monthly_items=self._cost_items(body["monthlyItems"]),
            upfront_items=self._cost_items(body["upfrontItems"]),
            description=body.get("description"),
            household_preferences=self._preferences(body.get("householdPreferences", [])),
        )
        self.listings[listing.id] = listing
        return self._listing_view(listing, identity)

    def update_listing(self, listing_id: str, identity: Identity, body: dict) -> dict:
        listing = self._owned_listing(listing_id, identity)
        if listing.status == "closed":
            raise ApiError(409, "listing_closed")
        if listing.revision != body["revision"]:
            raise ApiError(409, "stale_revision")
        fields = body.get("_fields_set", set(body))
        if "availableFrom" in fields and body["availableFrom"] is not None:
            listing.available_from = body["availableFrom"]
        if "description" in fields:
            listing.description = body["description"]
        if "monthlyItems" in fields and body["monthlyItems"] is not None:
            listing.monthly_items = self._cost_items(body["monthlyItems"])
        if "upfrontItems" in fields and body["upfrontItems"] is not None:
            listing.upfront_items = self._cost_items(body["upfrontItems"])
        if "householdPreferences" in fields and body["householdPreferences"] is not None:
            listing.household_preferences = self._preferences(body["householdPreferences"])
        listing.revision += 1
        if listing.status == "live":
            listing.confirmed_at = _now()
        return self._listing_view(listing, identity)

    def publish_listing(self, listing_id: str, identity: Identity) -> dict:
        listing = self._owned_listing(listing_id, identity)
        if listing.status == "closed":
            raise ApiError(409, "listing_closed")
        listing.status = "live"
        listing.confirmed_at = _now()
        return self._listing_view(listing, identity)

    def close_listing(self, listing_id: str, identity: Identity) -> dict:
        listing = self._owned_listing(listing_id, identity)
        listing.status = "closed"
        return self._listing_view(listing, identity)

    def read_listing(self, listing_id: str, identity: Identity) -> dict:
        listing = self.listings.get(listing_id)
        if listing is None or (listing.status != "live" and listing.owner_id != identity.user_id):
            raise ApiError(404, "listing_unavailable")
        return self._listing_view(listing, identity)

    def discover(self, identity: Identity, query: dict) -> dict:
        self._require_adult(identity)
        profile = self._profile(identity)
        offset = self._decode_cursor(query.get("cursor"))
        candidates = []
        for listing in self.listings.values():
            if listing.status != "live":
                continue
            if not self._matches_location(listing, query):
                continue
            if query.get("roomType") and listing.room_type != query["roomType"]:
                continue
            if not self._matches_dates(listing, query):
                continue
            if not self._matches_budget(listing, query):
                continue
            match = self._preference_match(profile.preferences, listing.household_preferences)
            if match["hardConflict"]:
                continue
            candidates.append((listing, match))
        candidates.sort(key=lambda pair: pair[0].confirmed_at or pair[0].created_at, reverse=True)
        page = candidates[offset : offset + query["limit"]]
        next_offset = offset + len(page)
        return {
            "items": [self._listing_card(listing, match) for listing, match in page],
            "nextCursor": str(next_offset) if next_offset < len(candidates) else None,
            "appliedFilters": {
                key: value for key, value in query.items() if value is not None and key != "cursor"
            },
            "excludedUnknownCosts": sum(
                1 for listing in self.listings.values()
                if listing.status == "live" and not self._matches_budget(listing, query)
                and (calculate_total(listing.monthly_items) is None or calculate_total(listing.upfront_items) is None)
            ),
        }

    def save_listing(self, listing_id: str, identity: Identity) -> dict:
        listing = self.listings.get(listing_id)
        if listing is None or listing.status != "live":
            raise ApiError(404, "listing_unavailable")
        self.saved.setdefault(identity.user_id, set()).add(listing_id)
        return {"listingId": listing_id, "saved": True}

    def unsave_listing(self, listing_id: str, identity: Identity) -> dict:
        self.saved.setdefault(identity.user_id, set()).discard(listing_id)
        return {"listingId": listing_id, "saved": False}

    def saved_listings(self, identity: Identity) -> dict:
        items = []
        unavailable = []
        for listing_id in self.saved.get(identity.user_id, set()):
            listing = self.listings.get(listing_id)
            if listing is None or listing.status != "live":
                unavailable.append(listing_id)
                continue
            items.append(self._listing_card(listing, self._preference_match(self._profile(identity).preferences, listing.household_preferences)))
        return {"items": items, "unavailableSavedIds": sorted(unavailable)}

    def _seed_fictional_listing(self) -> None:
        listing = Listing(
            id="listing_pune_demo",
            owner_id="user_host",
            locality="Baner",
            city="Pune",
            state_code="IN-MH",
            room_type="private_room",
            available_from=date(2027, 6, 10),
            residents=2,
            monthly_items=[CostItem("rent", 1_550_000), CostItem("maintenance", 80_000), CostItem("cook_cleaner", 90_000), CostItem("utilities", 70_000)],
            upfront_items=[CostItem("first_month", 1_790_000), CostItem("refundable_deposit", 4_500_000), CostItem("setup", 500_000)],
            description="Quiet after 11 pm. Ask about overnight guests.",
            household_preferences={
                "pets": Preference("pets", "no_pets", "no_pets", True, None),
                "smoking": Preference("smoking", "no_smoking", "no_smoking", True, None),
            },
            status="live",
            confirmed_at=_now(),
        )
        self.listings[listing.id] = listing

    def _profile(self, identity: Identity) -> Profile:
        self._require_adult(identity)
        return self.profiles.setdefault(identity.user_id, Profile(identity.user_id, "Resident"))

    def _require_adult(self, identity: Identity) -> None:
        if not identity.adult:
            raise ApiError(403, "adult_required")

    def _owned_listing(self, listing_id: str, identity: Identity) -> Listing:
        listing = self.listings.get(listing_id)
        if listing is None:
            raise ApiError(404, "listing_unavailable")
        if listing.owner_id != identity.user_id:
            raise ApiError(403, "forbidden")
        return listing

    def _validate_location(self, city: str, state_code: str, locality: str) -> None:
        self._canonical_location(city, state_code, locality)

    def _canonical_location(self, city: str, state_code: str, locality: str) -> Location:
        city_value = city.strip().lower()
        locality_value = locality.strip().lower()
        for location in LOCATIONS:
            if (
            location.state_code.upper() == state_code.strip().upper()
            and (location.city.lower() == city_value or city_value in {alias.lower() for alias in location.aliases})
            and (locality_value in {value.lower() for value in location.localities} or locality_value in {pin.lower() for pin in location.pin_codes})
            ):
                return location
        raise ApiError(422, "unsupported_destination")

    def _cost_items(self, items: list[dict]) -> list[CostItem]:
        return [CostItem(item["key"], item.get("amountPaise")) for item in items]

    def _preferences(self, items: list[dict]) -> dict[str, Preference]:
        result = {}
        for item in items:
            if item["topicKey"] in result:
                raise ApiError(422, "duplicate_preference")
            result[item["topicKey"]] = Preference(
                item["topicKey"], item.get("doesKey"), item.get("acceptsKey"), bool(item.get("hardLimit", False)), item.get("note")
            )
        return result

    def _matches_location(self, listing: Listing, query: dict) -> bool:
        if query.get("city") and listing.city.lower() != query["city"].lower():
            return False
        if query.get("stateCode") and listing.state_code.upper() != query["stateCode"].upper():
            return False
        if query.get("locality") and listing.locality.lower() != query["locality"].lower():
            return False
        return True

    def _matches_dates(self, listing: Listing, query: dict) -> bool:
        start = query.get("moveInFrom")
        end = query.get("moveInTo")
        if start and listing.available_from < start:
            return False
        if end and listing.available_from > end:
            return False
        return True

    def _matches_budget(self, listing: Listing, query: dict) -> bool:
        monthly = calculate_total(listing.monthly_items)
        upfront = calculate_total(listing.upfront_items)
        if query.get("monthlyCeilingPaise") is not None:
            if monthly is None or monthly > query["monthlyCeilingPaise"]:
                return False
        if query.get("upfrontCeilingPaise") is not None:
            if upfront is None or upfront > query["upfrontCeilingPaise"]:
                return False
        return True

    def _preference_match(self, seeker: dict[str, Preference], household: dict[str, Preference]) -> dict:
        reasons = []
        hard_conflict = False
        needs_details = False
        for topic, seeker_preference in seeker.items():
            household_preference = household.get(topic)
            if household_preference is None or household_preference.does_key is None or seeker_preference.accepts_key is None:
                needs_details = True
                continue
            if seeker_preference.accepts_key == household_preference.does_key:
                reasons.append(f"{topic}: aligned")
            elif seeker_preference.hard_limit:
                hard_conflict = True
            else:
                needs_details = True
                reasons.append(f"{topic}: discuss")
        return {"hardConflict": hard_conflict, "needsDetails": needs_details, "reasons": reasons}

    def _profile_view(self, profile: Profile) -> dict:
        return {
            "id": profile.user_id,
            "displayName": profile.display_name,
            "intent": profile.intent,
            "homeCity": profile.home_city,
            "moveInDate": profile.move_in_date,
            "preferences": [
                {
                    "topicKey": preference.topic_key,
                    "doesKey": preference.does_key,
                    "acceptsKey": preference.accepts_key,
                    "hardLimit": preference.hard_limit,
                    "note": preference.note,
                }
                for preference in profile.preferences.values()
            ],
        }

    def _location_view(self, location: Location) -> dict:
        return {
            "code": location.code,
            "city": location.city,
            "stateCode": location.state_code,
            "localities": list(location.localities),
            "aliases": list(location.aliases),
            "assistedReviewAvailable": location.assisted_review,
        }

    def _listing_view(self, listing: Listing, identity: Identity) -> dict:
        view = {
            "id": listing.id,
            "revision": listing.revision,
            "status": listing.status,
            "locality": listing.locality,
            "city": listing.city,
            "stateCode": listing.state_code,
            "roomType": listing.room_type,
            "availableFrom": listing.available_from,
            "residents": listing.residents,
            "monthlyItems": [{"key": item.key, "amountPaise": item.amount_paise} for item in listing.monthly_items],
            "upfrontItems": [{"key": item.key, "amountPaise": item.amount_paise} for item in listing.upfront_items],
            "monthlyPaise": calculate_total(listing.monthly_items),
            "moveInPaise": calculate_total(listing.upfront_items),
            "description": listing.description,
            "ownerAlias": self.profiles.get(listing.owner_id, Profile(listing.owner_id, "Resident")).display_name,
            "canEdit": listing.owner_id == identity.user_id,
            "confirmedAt": listing.confirmed_at,
        }
        if listing.owner_id == identity.user_id:
            view["householdPreferences"] = [
                {"topicKey": preference.topic_key, "doesKey": preference.does_key, "acceptsKey": preference.accepts_key, "hardLimit": preference.hard_limit, "note": preference.note}
                for preference in listing.household_preferences.values()
            ]
        return view

    def _listing_card(self, listing: Listing, match: dict) -> dict:
        return {
            "id": listing.id,
            "locality": listing.locality,
            "city": listing.city,
            "stateCode": listing.state_code,
            "roomType": listing.room_type,
            "availableFrom": listing.available_from,
            "residents": listing.residents,
            "monthlyPaise": calculate_total(listing.monthly_items),
            "moveInPaise": calculate_total(listing.upfront_items),
            "monthlyItems": [{"key": item.key, "amountPaise": item.amount_paise} for item in listing.monthly_items],
            "upfrontItems": [{"key": item.key, "amountPaise": item.amount_paise} for item in listing.upfront_items],
            "ownerAlias": self.profiles.get(listing.owner_id, Profile(listing.owner_id, "Resident")).display_name,
            "description": listing.description,
            "matchStatus": "needs_details" if match["needsDetails"] else "eligible",
            "matchReasons": match["reasons"],
            "confirmedAt": listing.confirmed_at,
        }

    def _decode_cursor(self, cursor: str | None) -> int:
        if cursor is None:
            return 0
        try:
            value = int(cursor)
            if value < 0:
                raise ValueError
            return value
        except ValueError:
            raise ApiError(400, "invalid_cursor")
