# AADHA

AADHA is a pan-India flatmate discovery and compatibility application,
starting operations in Bengaluru. The product is implemented as one Flutter
codebase for Android and iOS with a FastAPI/PostgreSQL service.

Current delivery: M0/M1 foundation. It includes the shared room UI/API
contract, Riverpod state flow, fixture-backed room read and invite endpoints,
PostgreSQL migration, safe auth defaults, tests and Android/iOS CI paths.

See [docs/AI_STUDIO_CONTRACT.md](docs/AI_STUDIO_CONTRACT.md) before integrating
the M1 presentation handoff. `mobile/lib/presentation/` is reserved for AI
Studio; shared models and interfaces live in `mobile/lib/contracts/`.
