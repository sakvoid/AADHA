# AI Studio · Flutter design and screens

Use Google AI Studio **Chat**. Copy the entire first task through the end of the Dart definitions. The first task works independently. Use the later prompts one at a time after the corresponding Codex handoff.

## First task · Copy from here

You are the UI developer on an India-wide flatmate app for Android and iOS. A second developer, Codex, owns the Flutter project and backend. Your deliverable is one production-oriented Flutter presentation file named `room_screen.dart`. Use Dart and the Flutter SDK. Return one Dart code block, then a short state checklist. Keep the app name open. Use the temporary heading “Rooms & flatmates” only where needed.

Design a polished, practical phone interface for adults who may be moving to a different city. Start with the existing resident's room summary, full cost breakdown and private invite review. The sample is a private room in Baner, Pune. The business starts assisted operations in Bengaluru. Users can list and search anywhere in India. Avoid location locks.

### Interface

- Import `package:flutter/material.dart` and `../contracts/room_ui.dart`. Codex places the file at `mobile/lib/presentation/room/room_screen.dart`. The types are supplied below. Never redefine or rename them.
- Export a `RoomScreen` widget with `const RoomScreen({super.key, required this.state, required this.onAction})`. The fields are `final RoomUi state` and `final ValueChanged<RoomAction> onAction`.
- Render the supplied state. Emit actions only. Codex owns navigation, sharing, loading data, permission checks and calculations. Use helper widgets private to this file. Local animation state is fine.
- Use standard Flutter widgets only. Omit main(), MaterialApp, global navigation, network calls, Firebase, storage, state packages, native platform code, new dependencies, live keys, mock repositories and changes to platform settings. Keep style values in a single local theme helper that can later be extracted.
- Keep text easy to localise. Use separate constants for fixed text and display the supplied money strings as given. This is Flutter source code for both phones. Skip HTML, CSS, React, WebView, Swift and Kotlin.

### What the three pages do

1. **RoomPage.summary** — Show room type, approximate place, resident summary and two clearly labelled amounts. Make the monthly total and cash to move in easy to compare. “See costs” emits `openCosts`. A permitted host can choose “Invite a flatmate” to emit `reviewInvite`. Provide a back control that emits `back`.
2. **RoomPage.costs** — Render monthlyItems and upfrontItems as two separate labelled groups. Reuse the supplied totals. The first month is already in upfrontItems. A missing amount reads “Ask resident”. Never turn null into zero. Show the host-only invite action and back control.
3. **RoomPage.invite** — Only render the share action for a permitted host. Explain that a private invite is valid for 48 hours, the guest can use a browser and the host approves access. “Share private invite” emits `shareInvite` once per tap. Disable it while sharing. Let users go back. Show feedback from state without displaying a token, URL or phone number. For a non-host show a concise access message and Back only.

### States and design

- Handle loading with a stable skeleton or progress indicator. Offline offers Retry and Back. Unavailable shows “Room no longer available” and Back. For non-ready states do not expose old prices or active invite buttons. On retry emit `retry`.
- Use a quiet editorial look with warm white surfaces, deep green text, a restrained accent colour and strong number alignment. Do not turn every item into a card. Give the two money figures generous space. Avoid property-ad clutter, swipe-to-accept gestures, made-up verification badges and fake activity.
- Respect safe areas, Android and iOS back affordances, dark mode, large text, reduced motion and screen readers. Use flexible scrolling and touch targets of at least 48 logical pixels. Support a narrow phone at 320 logical pixels and a larger one at 430, with text scaled up to 200%. No clipped prices or fixed-height text rows.
- Fictional visual test data only. Baner, Pune. Two residents. Rent ₹15,500, maintenance ₹800, cook and cleaner ₹900, utilities ₹700. Total ₹17,900 monthly. First month ₹17,900, refundable deposit ₹45,000 and setup ₹5,000 make ₹67,900 to move in. Do not hardcode any values in the production widget.
- Return the requested file and flag any assumptions or missing actions. If you cannot run Flutter in this session, mark the output as uncompiled. The integration developer will test it.

### Read-only contract

```dart
// Shared Flutter presentation contract v1. Only the integration owner edits it.
enum RoomPage { summary, costs, invite }

enum RoomStatus { loading, ready, offline, unavailable }

enum RoomAction { back, openCosts, reviewInvite, shareInvite, retry }

class CostLine {
  const CostLine(this.label, this.amount);
  final String label;
  final String? amount; // null means unknown, never free.
}

class RoomUi {
  const RoomUi({
    required this.page,
    required this.status,
    this.place = '',
    this.roomType = '',
    this.residents = '',
    this.monthly,
    this.moveIn,
    this.monthlyItems = const [],
    this.upfrontItems = const [],
    this.canInvite = false,
    this.sharing = false,
    this.feedback,
  });

  final RoomPage page;
  final RoomStatus status;
  final String place;
  final String roomType;
  final String residents;
  final String? monthly;
  final String? moveIn;
  final List<CostLine> monthlyItems;
  final List<CostLine> upfrontItems;
  final bool canInvite;
  final bool sharing;
  final String? feedback;
}
```

## End of first task

Save the returned Dart file in `handoff/M1/` or send the code to Codex directly. Ask Codex for both phone previews, then use the smallest follow-up needed.

## Optional visual exploration

> Show two mobile layout directions using the same room data. One should feel like a listing with prominent costs. The other should put the cost comparison first. Show each at narrow Android and iPhone widths. Use only fictional information. If you use a browser prototype, keep it separate as a design reference. After I choose, implement the selected layout in the existing Flutter file using the supplied contract.

## Follow-up for a visual correction

> Review these Android and iPhone screenshots and the attached current Dart file. Fix the reported visual issue only. Preserve the class, imports, inputs and callbacks. Return the changed file with a short note about what to test at large text sizes. Do not regenerate the app.

## Subsequent work

For M2 onward, ask Codex for the next Dart state and actions, sample states and approved import path. Reuse the M1 design direction. Work on one group of screens per request.

| Batch | Paste alongside the next contract | State that is easy to overlook |
| --- | --- | --- |
| M2 | Design the Tuesday test. Cover dishes, guests, late calls, chores and deposit handover. Show private answers, review before sharing, waiting, comparison and rule edits. Provide a mobile browser layout reference for the guest flow. | Before unanimous consent, show completion progress only. A withdrawn round stays closed. An edited rule needs fresh approvals. |
| M3a | Design adult entry, phone verification, the four user intents, destination selection, a room listing form and lifestyle preferences. Keep “what I do” separate from “what I accept”. | Denied location permission, two cities with similar names, rotating shifts and missing fees. |
| M3b | Design Discover, Saved, Chats and Me. Add listing cards, budget filters, destination changes, household summaries and comparison. | No eligible homes, partial information, expired room and unavailable local service. |
| M4 | Design request acceptance, chat, visits, safety notices, report, block, deletion and support. Supply a web reference for moderator views. | Declined request, blocked thread, private address disclosure, upload failure and cancellation. |
| M5 | Polish both platforms, large text, languages, help, purchases and store screenshot layouts using real features. | Pending purchase, restore, expired entitlement, unsupported service area and refund. |

Each delivery includes changed files, actions emitted, states covered, screenshot references if available and what remains untested.
