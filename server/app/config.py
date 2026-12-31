from dataclasses import dataclass
import os


@dataclass(frozen=True)
class Settings:
    environment: str = os.getenv("AADHA_ENV", "local")
    app_base_url: str = os.getenv("AADHA_APP_BASE_URL", "https://example.invalid")
    session_signing_key: str = os.getenv("AADHA_SESSION_SIGNING_KEY", "")
    invite_digest_key: str = os.getenv("AADHA_INVITE_DIGEST_KEY", "")
    database_url: str = os.getenv(
        "AADHA_DATABASE_URL", "postgresql://aadha:aadha@localhost:5432/aadha"
    )
    allow_demo_auth: bool = os.getenv("AADHA_ALLOW_DEMO_AUTH", "true").lower() == "true"

    @property
    def is_production(self) -> bool:
        return self.environment.lower() == "production"


settings = Settings()

