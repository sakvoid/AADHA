# Codex · Engineering and integration

Open the unzipped kit as a workspace or place it inside the app repository. Run the first task in Codex while AI Studio works on the visual layer.

## First task · Copy from here

You own the integrated Android and iOS application, backend, guest web flow, security, tests and release engineering. Read START_HERE.md, AGENTS.md, Product_Plan.md, Acceptance.md and the contract folder in this kit. Build M0 and the M1 foundation now. Preserve existing work. The current app name is undecided. Use temporary development identifiers only until the owner chooses permanent identifiers. No publishing, paid provisioning, external outreach or real tenant data.

1. Inspect the repository and toolchain. Record available Flutter, Dart, Android SDK, Java, Xcode and database tooling. If a Flutter project exists, extend it in place. Otherwise create a Flutter app named `shared_living` in `mobile/` with Android and iOS targets, for example `flutter create --platforms=android,ios --project-name shared_living mobile`. Run the command only in an appropriate empty destination. Keep one Dart feature implementation. Use Riverpod for state, a central router and separate platform adapters. Keep routes, permissions and service dependencies out of the presentation file.
2. Stage `contract/room_ui.dart` verbatim at `mobile/lib/presentation/contracts/room_ui.dart`. Copy `contract/room_samples.dart` into test support and adjust its import to reference that same class. Keep samples out of the production entry point. Create a temporary debug harness for all room states with a minimal text fallback if the designed screen has not arrived. Protect the contract with a drift check. Do not create a competing UI design.
3. Scaffold FastAPI with PostgreSQL migrations. Isolate user identity, household membership, rooms, line items, revisions and one-use guest invites. Keep one shared cost calculation on the server, using integer paise. Read `contract/openapi.yaml` and `contract/examples.json`. Implement the specified GET and POST endpoints, backend tests and a fixture-backed test setup. Use a real PostgreSQL test instance where available. Label skipped database checks. Keep all test authentication overrides confined to tests or an isolated local demo. Production must reject unconfigured or invalid authentication.
4. Enforce authenticated access, adult eligibility, live room status, the correct host role, revision checks, blocking and safe errors on the server. Permit a viewer to see a room and deny them invite creation. Store only the digest of an opaque invite secret. Expire it after 48 hours. Share the generated link through a platform adapter when available. Do not log or persist the raw link in analytics, navigation state or crash reports. Use a test-only stub for the share adapter until a test domain is available.
5. Wire the Flutter repository and controller to map API responses to the supplied state. Format INR for display from integer paise. Preserve nullable amounts, disable double submissions, handle expired sessions and return to the preceding page. Codex owns the route stack, Android back and iOS edge swipe. Register a separate build and test path for each platform from the first commit. Document setup and known blockers for Windows, Android and a macOS/Xcode runner.
6. Run the available acceptance checks, including the Flutter analyser, widget tests, backend tests and Android and iOS build checks wherever supported. Add a macOS CI job for iOS if a local Mac is unavailable. Do not count an unrun job as passing. Continue independent backend and contract work if a mobile SDK is unavailable. Keep the first delivery small enough to review. End with changed files, checks run, blocked checks, how to open the demo, and the next UI contract needed by AI Studio.

## End of first task

## When AI Studio delivers M1

> Review the attached room_screen.dart or handoff/M1/room_screen.dart. Check imports, constructors and actions against contract/room_ui.dart. Integrate it into mobile/lib/presentation/room/room_screen.dart. Preserve the existing router, code outside the feature and both platform projects. Use the designed widget for the existing route, remove the temporary display, and connect actions to the controller. Test the M1 matrix in Acceptance.md on both mobile targets. If a widget needs design changes, return screenshots, a focused correction request and the exact current Dart file to the UI owner.

## Next batches

- **M2** — Agree on the Tuesday test state contract with AI Studio first. Build the host-approved invitation and browser fallback. Opening a preview must never consume an invitation. Exchange a secret only on an explicit join action, check expiry and atomically consume it once. Use a restricted guest session. Bind the participant set and consent to a round version. Guard reads and writes. Before release, expose only the caller’s own answers and permitted progress. Publish a result only when all required submissions and consents are present. Invalidate votes on edits and reset consent when membership changes.
- **M3** — Implement nationwide destinations and service availability as separate concerns. Add real sign-in, profiles, listing lifecycle, secure media, saves and matching. Preserve budgets, hard exclusions and missing-data states. Use the rules in sections 6 and 9 of Product_Plan.md. Treat eligibility as a server decision. A city with no operational staff must still support listings, matches and reports.
- **M4** — Implement reciprocal chat permissions, message storage, notification delivery, visit scheduling, reports, blocking, moderator access controls and account deletion. Provide a guest-friendly web deletion path. Prevent a blocked person from reaching a user through an old invite, chat or push notification. Validate the flows with separate accounts.
- **M5** — Verify both builds on actual devices. Add store payment adapters only for approved offers, with server-side purchase verification, idempotency, restoration where applicable, refunds and expiry. Test the service-area and supply checks separately. Keep the free matching path intact. Prepare a signed Android App Bundle and iOS archive only when signing is configured by the owner. Provide instructions for Play testing and TestFlight. Leave uploads and release approval to the owner.

## Output for every batch

1. A small reviewable change and a list of affected files.
2. Evidence for each completed check and the environment it ran in.
3. The Android and iPhone states the designer should inspect.
4. One next screen contract and sample states before work starts on the next group of screens.
