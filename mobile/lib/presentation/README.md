# AI Studio presentation area

AI Studio owns the widgets under this directory. Shared state and interfaces
are imported from `package:shared_living/contracts/`; service code must not be
placed here. The M0 route uses a temporary fallback in `features/room/` until
the M1 `room_screen.dart` handoff is reviewed.
