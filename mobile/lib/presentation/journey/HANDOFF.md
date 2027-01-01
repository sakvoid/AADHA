# Connected journey presentation handoff

`JourneyScreen` is a presentation-only shell. Its parent supplies `JourneyState`,
handles `JourneyEvent`, and chooses when to show each page. The UI never
assumes a request succeeded. The demo badge must be set only for fictional
records and stays visible across the journey.

The parent must own onboarding completion, selected goal, tab, saved IDs,
selected listing/person, interest state, mutual match state, messages, visit
status, notifications and account status. It must handle retry and back with a
real state transition. The `loading`, `empty`, `offline` and `error` statuses
need page-specific copy and retry behavior.

Backend capabilities still needed: listing photos and studio type; viewing
request and visit confirmation; people discovery and consent-based mutual
interest; chat authorization, delivery and storage; report/block; notification
preferences and delivery; account deletion and retention handling. The current
M1–M3 API does not provide these. A live parent must not emit success or open a
chat without the corresponding server confirmation.

For demo, supply fictional homes and people through `JourneyState`, including
at least two homes, a person with a boundary, and a message thread. Explicitly
mark the demo state. Images are optional; only supplied or licensed images
should be used. A `null` cost is shown as “Ask for details”.
