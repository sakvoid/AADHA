# M2 frontend contract: Tuesday Test

This contract is ready for Google AI Studio before any M2 presentation work.
It adds files under `mobile/lib/contracts/` only and leaves the M1 room
contract unchanged. AI Studio must not modify `mobile/lib/presentation/` in
the backend handoff.

## Dart imports and widget boundary

```dart
import 'package:shared_living/contracts/tuesday_test.dart';
```

The proposed widget signature is:

```dart
const TuesdayTestScreen({
  super.key,
  required this.state,
  required this.onAction,
});

final TuesdayUiState state;
final ValueChanged<TuesdayActionEvent> onAction;
```

The widget renders state and emits events. It does not call the API, inspect
tokens, calculate compatibility, decide who may see an answer, or store a
guest secret. Use `contract/tuesday_samples.dart` for fictional states.

## State and action vocabulary

| Contract | Values |
| --- | --- |
| `TuesdayPage` | `invitePreview`, `join`, `answering`, `review`, `waiting`, `comparison`, `ruleEditor` |
| `TuesdayStatus` | `loading`, `ready`, `offline`, `unavailable`, `pendingApproval`, `incomplete` |
| `TuesdayAction` | `back`, `retry`, `previewInvite`, `joinInvite`, `submitAnswers`, `consentToReveal`, `withdraw`, `createRule`, `editRule`, `approveRule`, `passRule`, `advanceDemo` |
| Answer acceptance | `fine`, `depends`, `notOk` |

`TuesdayAnswer.choiceKey == null` is a skipped topic. Skips remain visible as
open questions after reveal; they are never converted to a choice or a
conflict. `nonNegotiable` is a firm boundary and must be shown distinctly from
an ordinary difference.

## API routes

| Purpose | Method and path | Auth |
| --- | --- | --- |
| Safe invite preview | `GET /v1/guest/invites/{inviteId}/preview` | none; does not consume or receive the secret |
| Explicit guest join | `POST /v1/guest/invites/{inviteId}/join` | secret in body; returns restricted pending session |
| Host approval | `POST /v1/rooms/{roomId}/participants/{participantId}/approve` | signed-in host |
| Pending participants | `GET /v1/rooms/{roomId}/participants/pending` | signed-in host |
| Start a round | `POST /v1/rooms/{roomId}/comparisons` | approved participant |
| Read round | `GET /v1/comparisons/{roundId}` | round participant |
| Read current round | `GET /v1/rooms/{roomId}/comparisons/current` | approved participant |
| Submit private answers | `PUT /v1/comparisons/{roundId}/answers` | round participant |
| Consent or decline | `POST /v1/comparisons/{roundId}/consent` | round participant |
| Create rule | `POST /v1/comparisons/{roundId}/rules` | revealed round participant |
| Edit rule | `PATCH /v1/comparison-rules/{ruleId}` | revealed round participant |
| Approve/pass rule | `POST /v1/comparison-rules/{ruleId}/approval` | round participant |

Every write includes the current `roundVersion` or `ruleVersion`. A `409`
`stale_round` or `stale_rule` response requires a fresh read. The participant
set is captured when a round starts; approving a new guest never adds them to
an existing round.

Round responses include caller-only `ownSubmitted` and `ownConsent` fields.
Clients derive a waiting page from those fields and never infer a reveal from
local state. `revealedAnswers` and compatibility data are populated only by
the server after unanimous consent.

`shareUrl` uses `/join/{inviteId}#{secret}`. Preview uses only the opaque
invite ID; explicit join sends the fragment secret in the request body.

## Privacy and reveal rules

- Preview returns only invite metadata, expiry and that host approval is
  required. It never receives the secret, returns answers or returns household
  summaries.
- A preview does not consume an invite. Join consumes the opaque secret once,
  atomically, and creates a restricted pending guest session.
- Before reveal, a caller sees their own answers and aggregate progress only.
  `revealedAnswers` is an empty list and `compatibility` is null.
- A round becomes `revealed` only after every captured participant submits and
  explicitly consents. A decline closes the round as `incomplete`; start a new
  round for another attempt.
- A rule edit increments its version and clears every approval. Pass reasons
  are returned only to the participant who supplied that reason.

## Compatibility display

The server returns directional scores, the lower pair score, answer coverage,
the weakest pair and conflicts. A score is `null` when coverage is below 80%.
Do not label a score as a probability of a successful tenancy. Show firm
conflicts separately from open differences and keep unanswered topics as
questions to discuss.
