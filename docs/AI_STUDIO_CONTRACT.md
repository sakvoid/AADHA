# AI Studio handoff: M1 room flow

This is the interface to use before the first presentation integration.

| Item | Canonical value |
| --- | --- |
| Widget destination | `mobile/lib/presentation/room/room_screen.dart` |
| Widget | `RoomScreen` |
| Constructor | `const RoomScreen({super.key, required this.state, required this.onAction})` |
| State import | `package:shared_living/contracts/room_ui.dart` |
| API payload import | `package:shared_living/contracts/room_api.dart` |
| Actions | `back`, `openCosts`, `reviewInvite`, `shareInvite`, `retry` |
| Pages | `summary`, `costs`, `invite` |
| Statuses | `loading`, `ready`, `offline`, `unavailable` |

AI Studio should emit actions only. Routing, network calls, authentication,
sharing, money calculations and state transitions remain outside the widget.
`null` means “Ask resident”; it must not be shown as zero. The widget must not
display a private URL, token or phone number. The fallback in
`features/room/room_screen_fallback.dart` is temporary and is not the visual
direction to preserve.

Sample ready state: Baner, Pune; private room in a 3 BHK; two current
residents; monthly ₹17,900; move-in ₹67,900; deposit unknown state has a null
deposit and null move-in total while monthly remains ₹17,900.
