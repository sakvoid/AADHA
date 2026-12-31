# AADHA API

The M1/M2 FastAPI service exposes room, private invite and Tuesday Test
interfaces. The default local process uses a fixture-backed store so
the mobile demo is runnable without credentials. Production must replace it
with the PostgreSQL adapter and provide session and invite signing keys.

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
uvicorn app.main:app --reload
pytest
```

`migrations/001_initial.sql` and `migrations/002_tuesday_test.sql` are the
PostgreSQL schemas. Unknown costs are stored as `NULL`; the API never changes
them to zero. The raw invite secret is returned once over HTTPS and only its
HMAC digest is retained in storage. M2 rounds snapshot participants and keep
answers private until unanimous consent.
