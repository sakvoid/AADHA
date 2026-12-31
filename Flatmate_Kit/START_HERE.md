# One Flutter app, two owners

Build for Android and iOS together. The service is open across India. Bengaluru is the first city with an operations team. The app name is still open. Use “Rooms & flatmates” as temporary copy.

## Start both sessions now

1. **Google AI Studio** — Open a [Chat prompt](https://aistudio.google.com/docs/ai-studio-quickstart). Paste the first task in [AI_Studio_UI.md](AI_Studio_UI.md). It contains the complete interface for the first screen. Ask for Dart code. Use the optional visual prototype prompt only if a design needs exploration.
2. **Codex** — Unzip this kit into a project folder and open that folder in Codex. Use the first prompt in [Codex_Engineering.md](Codex_Engineering.md). Codex can set up both mobile targets, the screen test harness and the server while the design is underway.
3. **First handoff** — Save the Dart response from AI Studio as `handoff/M1/room_screen.dart` in the project, or attach it directly to Codex with the integration prompt below. The actual app runs in Flutter. Review the Android and iPhone previews before asking for a second feature.

> Integrate the M1 UI delivery against contract/room_ui.dart. Review it before copying any files. Keep the existing app entry point, routes, models and platform projects. Connect real state and actions, run the M1 acceptance checks for both platforms, and give me a short list of remaining issues with screenshots where possible. Do not publish or enable paid services.

## Division of responsibility

| Feature | AI Studio owns what people see and touch | Codex owns what happens and what is stored |
| --- | --- | --- |
| Foundation | Colours, typography, spacing, components, motion, copy and accessibility | Flutter app, Android and iOS targets, navigation, Riverpod, environments and tests |
| Room and money | Room summary, itemised costs, unknown amount, invite review | Authenticated room query, cost calculation, role checks, link issue, native sharing |
| Tuesday test | Five situations, progress, consent review, waiting, differences and rule editor | Invite access, mobile web fallback, answer isolation, unanimous reveal, versions and approvals |
| Profiles and homes | Adult entry, phone entry, preferences, listing editor, city search, upload progress | Identity, profiles, storage, metadata stripping, listings, moderation, expiry and safe retries |
| Discovery | Filters, cards, explanations, saved rooms, comparison, empty results | Destination search, two budgets, compatibility rules, group vetoes, ordering and pagination |
| Chat and visits | Requests, inbox, chat bubbles, time slots, warning and report flows | Mutual consent, delivery and deduplication, notifications, blocks, reports and admin queue |
| Purchases and support | Price, scope, refund/help states, restore option, account deletion | Store adapters, receipt verification, access rights, refunds, deletion jobs and audit records |
| Quality and release | Small-screen checks, large text, accessibility labels, screenshot layouts and translations | Device tests, integration, signing configuration, store builds, privacy disclosures and release checklist |

**You own the product decisions.** Pick the visual direction, confirm the name and identifiers before release, keep the store accounts and signing credentials, test on real phones and approve publication. Neither tool should publish or spend money while implementing these tasks.

## Work in small batches

| Batch | AI Studio ticket | Codex ticket | Demonstration required before moving on |
| --- | --- | --- | --- |
| M0 | Establish one visual direction using the room summary. | Initialise one Flutter project with both targets and a temporary preview route. | Same route opens in Android and iPhone environments. |
| M1 | Summary, expense breakdown and invite review. | Connect room data, private invites and OS sharing. | The host can share. A viewer cannot. An unknown deposit remains unknown. |
| M2 | Independent answers, review, waiting, result and editable rule. | Implement guest web access, delayed reveal and votes. | Two residents on different phones and one web guest agree to a rule without premature disclosure. |
| M3 | Profile, post, browse and save screens for hosts and seekers. | Real accounts, location catalogue, media, matching, expiry and saved searches. | A person in Mangaluru finds a Pune room without GPS. Bengaluru-only review services remain local. |
| M4 | Messaging, visits, warnings, reporting, settings, deletion and moderator layouts. | Chat, push, visits, blocking, review queue, deletion and support. | A block cuts off existing and new contact. One report reaches a reviewer. |
| M5 | Localisation, polish, store artwork and optional offers. | Physical-device checks, closed tests, TestFlight, billing sandboxes and releases. | Test both platforms with the same backend. Monetisation waits for validated supply and store review. |

M0–M2 use fictional homes and isolated test sessions. Keep those sessions out of public releases. Real tenants enter only when moderation, account deletion and reporting are operational. Run M0 and M1 together. For each later batch Codex sends the next state and action definitions while AI Studio refines the prior design.

## Where the work meets

| Location in the project | Owner and boundary |
| --- | --- |
| `handoff/M1/`, then one folder per batch | AI Studio delivery area. Transfer only the requested Dart files, proposed assets and short notes. |
| `contract/` | Codex maintains the shared types, sample data and API contract. Announce changes before either side codes against them. |
| `mobile/lib/presentation/` | AI Studio designs and writes widgets. Codex reviews and imports them. Keep presentation changes isolated from service code. |
| `mobile/lib/core/`, `mobile/lib/features/`, `mobile/lib/main.dart` | Codex owns routing, controllers, repository adapters, permissions, state, platform calls and error handling. |
| `mobile/android/`, `mobile/ios/`, `mobile/pubspec.yaml` | Codex alone controls dependencies, build settings, platform files and entitlements. |
| `server/`, `guest/`, `ops/`, `mobile/test/`, `mobile/integration_test/`, `.github/` | Codex owns the server, guest web implementation, operational tools, test infrastructure and CI. AI Studio can supply visual references. |

Use one Git repository. Keep the working branch for each feature small. Only Codex integrates changes into the runnable app. If two humans use Git, the design owner can submit a branch containing only the handoff folder. A new AI Studio export must never replace the project root.

## Why this setup works

Google documents [AI Studio's Android builder](https://aistudio.google.com/docs/aistudio-android) as Kotlin and Jetpack Compose. For this project, use AI Studio chat to draft Flutter widgets or use a separate visual prototype. Run and verify the widgets inside the shared Flutter project. A browser preview does not establish native behaviour.

Use a Windows or Linux machine for Android and shared Dart work if preferred. From M0, set up a Mac or macOS CI runner with Xcode to build and test the iPhone target. Reserve real-device testing for behaviour a simulator cannot prove. See [Flutter iOS deployment](https://docs.flutter.dev/deployment/ios) and [platform adaptations](https://docs.flutter.dev/ui/adaptive-responsive/platform-adaptations).

## Included material

- [AI Studio brief](AI_Studio_UI.md) and [Codex brief](Codex_Engineering.md) contain the first tasks and follow-ups.
- [Product plan](Product_Plan.md) covers the India launch, use cases, monetisation assumptions and both stores.
- [Acceptance checks](Acceptance.md) define pass conditions and evidence. The [handoff form](Handoff.md) records changes.
- [Room state](contract/room_ui.dart), [fixture builder](contract/room_samples.dart), [API draft](contract/openapi.yaml) and [sample responses](contract/examples.json) cover M1. Extend them feature by feature.
- [Repository rules](AGENTS.md) keep future Codex sessions aligned.

This kit defines the work and the first interfaces. It is not a compiled app or a live service.
