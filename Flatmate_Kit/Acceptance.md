# Acceptance checks for both phone platforms

Every row starts as pending. Keep a test log with commit, target, device or simulator, result, evidence and unresolved issues. Run cross-platform journeys with separate accounts.

## M0 and M1 · First integration

| ID | Check | Pass condition |
| --- | --- | --- |
| 01 | Clean checkout | Dependencies resolve, Flutter analysis and tests pass, and an Android debug build and iOS simulator build launch on their respective targets. |
| 02 | Same room on both phones | Baner, Pune shows ₹17,900 monthly and ₹67,900 upfront. The first month occurs only once in the upfront sum. |
| 03 | Deposit missing | Deposit and move-in total both display “Ask resident”. The monthly figure remains ₹17,900. A genuine zero is displayed as zero. |
| 04 | Access control | The host can review an invitation. A viewer receives no invite button. The server rejects the viewer’s direct POST, even with a valid room ID and revision. |
| 05 | Stale state | A changed revision returns 409. The client refreshes, explains the change and requires confirmation. A closed room leaves no active share control. |
| 06 | Tap and retry | Repeated taps while busy issue one request. A cancelled share never displays “Invite accepted”. A timeout does not trigger automatic duplicate issuance. |
| 07 | Network | Simulated offline, loading, unavailable and retry states are distinct. No token or private content appears in diagnostics. |
| 08 | Navigation | Summary to costs to invite, then back to costs, then summary. Android system back, iOS back gesture and visible back produce the same stack. |
| 09 | Appearance | At widths 320, 360, 390 and 430 logical pixels, text scales 1.0 and 2.0, light and dark themes, prices remain readable and the final action remains reachable. |
| 10 | Accessibility | TalkBack and VoiceOver announce the meaning of each price and button. Reduced motion, safe areas, screen rotation where supported and keyboards leave actions usable. |
| 11 | Native share | With a real device and test domain, the native share sheet receives only the intended message and private link. A stub proves only the controller interaction. |

## M2 · One household, three participants

1. Asha starts an invitation on Android. Neel uses an iPhone. Meera joins from a browser without installing the app or creating a public profile. Verify direct opening and browser fallback separately.
2. A preview fetch, an expired invite, an unapproved guest and a reused secret each fail to disclose information. Test two simultaneous attempts to redeem the same invite.
3. Asha and Neel submit first. Meera sees only permitted progress. Inspect the pre-reveal response for answers and summaries that could reveal another person’s choice. A client-side blur is insufficient.
4. Meera declines sharing in one test. The round remains incomplete. In a fresh round, all three consent and can see the shared result. A skipped question remains open.
5. Change the guest rule after two votes. Approval resets to zero. A stale vote cannot apply to the new text. A changed participant group needs a fresh round of consent.

## M3 to M5 · Release evidence

| Area | Required demonstration |
| --- | --- |
| India | Search from Mangaluru for Pune with GPS denied. Post in another state. Check that the Bengaluru assisted review offer stays local. Sparse results preserve hard limits and hide the paid pass. |
| Privacy | No raw address on search cards. Private links expire. A blocked user cannot contact the other person through an existing thread, search, invite or notification. Verify account deletion and disclosed retention. |
| Chat and safety | One Android-to-iPhone conversation with reconnect and deduplication. Confirm a visit, cancel it, flag a viewing-fee request and resolve a report in the moderator queue. Test notification denial. |
| Purchases | In each store’s test environment, verify cancellation, pending payment, successful purchase, replay, restoration where applicable, expiry and refund. No paid action bypasses mutual consent. |
| Platforms | Use real Android and iPhone devices for sharing, photos, keyboard, permissions, notifications, cold-start links and account recovery. Record versions and screenshots. |
| Submission | Verify listings, test accounts, support, privacy forms, age settings and signing. Keep closed testing and TestFlight evidence separate from production approval. |

## Commands to start with

Run from the Flutter app directory in the relevant environment. Codex should add targeted commands for the project it actually creates.

```sh
flutter doctor -v
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

On a Mac or macOS runner with Xcode, also run the iOS build. Launch the resulting application and run the device tests separately.

```sh
flutter build ios --simulator --debug
flutter devices
```

A successful build establishes compilation only. Real device tests and signed release archives are separate milestones. See [Flutter's CLI](https://docs.flutter.dev/reference/flutter-cli), [Android release guide](https://docs.flutter.dev/deployment/android) and [iOS release guide](https://docs.flutter.dev/deployment/ios).
