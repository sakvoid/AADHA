import base64
import hashlib
import hmac
import time
from fastapi import Header

from .config import settings
from .domain import Identity
from .errors import ApiError


def _decode(value: str) -> bytes:
    return base64.urlsafe_b64decode(value + "=" * (-len(value) % 4))


def _session_key() -> str:
    if settings.session_signing_key:
        return settings.session_signing_key
    if settings.is_production:
        return ""
    return "local-development-session-key"


def _verify_signed_token(token: str) -> Identity | None:
    if not _session_key() or "." not in token:
        return None
    payload, signature = token.rsplit(".", 1)
    expected = hmac.new(
        _session_key().encode(), payload.encode(), hashlib.sha256
    ).digest()
    try:
        if not hmac.compare_digest(expected, _decode(signature)):
            return None
        parts = _decode(payload).decode().split(":")
        if len(parts) not in {2, 3}:
            return None
        user_id, adult = parts[:2]
        if len(parts) == 3 and int(parts[2]) < time.time():
            return None
        return Identity(user_id=user_id, adult=adult == "1")
    except (ValueError, UnicodeDecodeError, base64.binascii.Error):
        return None


def issue_session_token(user_id: str, adult: bool, expires_in_seconds: int = 3600) -> str:
    key = _session_key()
    if not key:
        raise RuntimeError("session signing key is not configured")
    expires_at = int(time.time()) + expires_in_seconds
    payload = base64.urlsafe_b64encode(
        f"{user_id}:{1 if adult else 0}:{expires_at}".encode()
    ).decode().rstrip("=")
    signature = hmac.new(key.encode(), payload.encode(), hashlib.sha256).digest()
    encoded_signature = base64.urlsafe_b64encode(signature).decode().rstrip("=")
    return f"{payload}.{encoded_signature}"


async def get_current_identity(authorization: str | None = Header(default=None)) -> Identity:
    if not authorization or not authorization.startswith("Bearer "):
        raise ApiError(401, "sign_in_required")
    token = authorization.removeprefix("Bearer ").strip()

    if settings.allow_demo_auth and not settings.is_production:
        demo_identities = {
            "demo-host": Identity("user_host", True),
            "demo-viewer": Identity("user_viewer", True),
            "demo-minor": Identity("user_minor", False),
        }
        if token in demo_identities:
            return demo_identities[token]

    identity = _verify_signed_token(token)
    if identity is None:
        raise ApiError(401, "sign_in_required")
    return identity

