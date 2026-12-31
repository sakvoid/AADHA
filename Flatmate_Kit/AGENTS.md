# Shared project rules

- Read START_HERE.md before starting a batch. Product_Plan.md defines the product. Acceptance.md defines the checks. Work in the existing repository and preserve unrelated work.
- Use one Flutter codebase for Android and iOS from M0. Use FastAPI and PostgreSQL for the shared service. The guest fallback is mobile web. If this kit sits in a subfolder, resolve its paths relative to the kit and app paths relative to the project root.
- Nationwide access is a core requirement. Only assisted services use regional feature flags. Keep naming configurable and avoid final signing identifiers until confirmed.
- Codex maintains contract files, state, platform code, integrations, build files and tests. AI Studio delivers Flutter presentation files for review. Never replace the runnable project with a generated export. Codex may adjust a widget to fix integration or accessibility while keeping design changes focused.
- Inspect all code supplied in handoffs. Avoid adding dependencies without a concrete need. Keep keys, signing materials, live credentials, actual user details, private answers and raw invite links outside source control and logs.
- Server checks remain authoritative for money, role, consent, access, ranking and purchases. Dates are local calendar dates where appropriate. Use UTC for instants. Store money in integer paise. Unknown amounts stay null.
- Keep fixtures isolated from release builds. Never treat a mock, a screenshot, a single-platform result or a queued workflow as proof that the other platform works.
- Before a new feature, give the UI owner the exact Dart state, actions, import path and sample states. Change both sides together when a contract changes. Run relevant checks and report what remains unverified.
- Leave store submission, public deployment, paid provisioning and external communications to explicit owner approval.
