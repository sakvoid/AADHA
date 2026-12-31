# AADHA architecture

The repository has one Flutter application for Android and iOS, a FastAPI
service, a PostgreSQL schema, and a future mobile-web guest surface.

```text
mobile/lib/main.dart
  core/                 routing, API adapters, formatting, platform adapters
  contracts/            shared state, payload and action interfaces
  features/             Riverpod controllers and feature repositories
  presentation/         AI Studio-owned widgets only

server/app/             FastAPI routes, auth, domain rules and stores
server/migrations/      PostgreSQL schema migrations
contract/               reviewable API and Flutter contract copies
```

The M1 server is authoritative for access, revision checks and paise totals.
The local mobile route uses a fictional fixture until an authenticated API
environment is configured. The fixture is not included in release behavior.
