# M3 frontend contract: identity, profile and discovery

M3 shared state and actions are defined in:

```dart
import 'package:shared_living/contracts/m3_discovery.dart';
```

The presentation owner can implement a `M3Screen` with:

```dart
const M3Screen({
  super.key,
  required this.state,
  required this.onAction,
});

final M3UiState state;
final ValueChanged<M3ActionEvent> onAction;
```

No M3 widget belongs in this backend change. Keep presentation files under
`mobile/lib/presentation/` for AI Studio. The controller owns network calls,
authentication tokens, navigation and server errors.

## Required states

| Area | States to render |
| --- | --- |
| Sign-in | loading, code requested, invalid code, adult required, unavailable |
| Profile | gradual entry, save, validation error, offline retry |
| Destination | city/locality/PIN results, aliases such as Bangalore/Bengaluru, empty results |
| Discover | loading, ready, empty, needs details, offline, unavailable |
| Saved | loading, ready, closed/expired listing, empty |
| Listing editor | draft, live, stale revision, closed, validation error |

## Backend interfaces

| Purpose | Method and path |
| --- | --- |
| Request phone code | `POST /v1/auth/otp/request` |
| Verify adult account | `POST /v1/auth/otp/verify` |
| Read/update profile | `GET/PUT /v1/me/profile` |
| Update lifestyle preferences | `PUT /v1/me/preferences` |
| Search destinations | `GET /v1/locations?query=...` |
| Discover rooms | `GET /v1/discovery` |
| Create/read/edit/publish/close listing | `/v1/listings` and `/v1/listings/{id}/*` |
| Save/unsave room | `POST/DELETE /v1/listings/{id}/save` |
| Read saved rooms | `GET /v1/me/saved-listings` |

## Product and privacy invariants

- Search is destination-based and works with GPS denied. It accepts city,
  locality or PIN and returns the state for ambiguous names.
- Bengaluru assisted review is a capability flag only. Listings and discovery
  remain nationwide.
- Monthly and upfront ceilings are separate hard filters. A room with an
  unknown total stays nullable and is excluded when a hard ceiling cannot be
  verified; it is visible without that ceiling.
- Cards expose approximate locality, alias, room type, dates, costs and coarse
  household information. They never expose phone numbers, exact addresses,
  work locations or detailed schedules.
- `doesKey` and `acceptsKey` are separate preference fields. Hard limits are
  server-side eligibility rules, not presentation hints.
- Do not rank by portrait appeal, popularity, payment, caste, religion, salary,
  employer prestige or contact popularity.

Use `contract/m3_samples.dart` for fictional Pune, Bengaluru and empty-result
states. Do not add a GPS permission merely to implement destination search.
