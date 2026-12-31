# M3 Flutter integration

This document records the pre-M4 integration boundary for the Flutter client.

## Reviewed presentation import

Only the reviewed Flutter files from AI Studio commit `69fe788` were imported:

- `mobile/lib/presentation/components/`
- `mobile/lib/presentation/theme/aadha_theme.dart`
- `mobile/lib/presentation/room/`

No React, Vite, Node.js, Express, server, OpenAPI, or unrelated branch files
were imported. `mobile/lib/presentation/` remains a presentation-owned area;
feature controllers, repositories, routing, and API clients live outside it.

`RoomRoute` now renders the imported `RoomScreen`. `AadhaTheme.light()` and
`AadhaTheme.dark()` are the application themes, with system light/dark mode.

## Mobile architecture

- `core/api/` provides the JSON client and HTTP room adapter.
- `core/config/` reads `AADHA_API_BASE_URL` and `AADHA_DEMO` from Dart defines.
- `features/auth/` provides OTP request/verification and session token state.
- `features/profile/` provides profile and preference repositories/controllers.
- `features/discovery/` provides location search, filtered discovery, saved
  listing repositories/controllers, cursor paging, stale-response protection,
  optimistic save rollback, demo listings, and owner listing management.
- `features/tuesday/` provides round loading, private answers, consent,
  compatibility/conflict mapping, participation, and house-rule approvals.
- `core/sharing/` uses `NoopShareAdapter` only in demo mode and native Android /
  iOS share adapters in production mode.
- `core/routing/` exposes room, discovery, saved, profile, and Tuesday routes.

The demo room API and no-op sharing adapter are selected only when
`AADHA_DEMO=true` (the default for debug builds). Release builds default to
the FastAPI client. A physical device must use the host computer's LAN address;
`10.0.2.2` is reserved for the Android emulator.

## Persistence and authentication audit

- M1, M2, and M3 PostgreSQL migrations are present and cover room state,
  private comparison answers, consent records, guest sessions, profiles,
  preferences, listings, cost items, and saved listings.
- The current FastAPI store is intentionally an in-memory reference adapter;
  it does not yet execute those migrations or provide a PostgreSQL repository.
  Production deployment must supply a transactional PostgreSQL adapter before
  user data is treated as durable.
- OTP values are generated with `secrets`, stored as digests, expire after ten
  minutes, are single-use, and are limited to five attempts. Debug OTP values
  are retained only outside production. Production still requires an SMS
  delivery provider and a configured `AADHA_SESSION_SIGNING_KEY`; demo bearer
  tokens are disabled when `AADHA_ENV=production`.
- The local OTP challenge/account maps are process-local, so multiple backend
  workers and restarts require the PostgreSQL adapter (or another shared
  challenge/session store) before production use.

## Validation

The following checks are run in this repository's current state:

- `flutter analyze`
- `flutter test`
- `python -m pytest -q` from `server/`
- `flutter build apk --debug`

iOS is validated by the `ios` job in `.github/workflows/ci.yml` on macOS using
`flutter build ios --simulator --debug --no-codesign`.

M3 wire notes:

- `M3IntentWire` is the only intent mapping used by the live repository;
  `need_room`, `have_room`, `rent_together`, and `found_someone` round-trip
  explicitly.
- `GET /v1/locations` and `GET /v1/preferences/topics` return `{items: [...]}`.
- `GET /v1/me/saved-listings` returns live cards plus `unavailableSavedIds`;
  unavailable IDs contain no listing details and may be removed.
- `GET /v1/me/listings` is owner-only and returns the caller's draft, live, and
  closed listings, including household preferences for editing.
- The launch catalogue covers Bengaluru, Pune, Mangaluru, Hyderabad, Chennai,
  Kochi, New Delhi, and Mumbai with reviewed localities; this is not an
  India-wide availability claim.

The requested eleven-file AI Studio M3 export is not present in the newest
`Downloads/aadha.zip`, so no M3 presentation files have been generated or
imported. The contract and data layer are ready for that exact export.
