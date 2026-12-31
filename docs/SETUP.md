# Local setup

## Mobile

```powershell
cd mobile
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

The iOS build requires macOS/Xcode and is run in CI with
`flutter build ios --simulator --debug`. No signing identifiers or credentials
are committed.

## API

```powershell
cd server
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
python -m pytest
uvicorn app.main:app --reload
```

The local fixture accepts `Bearer demo-host` and `Bearer demo-viewer` only
outside production. Production rejects unverified demo tokens and requires a
configured signed session token. The PostgreSQL schema is in
`server/migrations/001_initial.sql`.
