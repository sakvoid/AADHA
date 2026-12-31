import base64
import hashlib
import hmac
from fastapi import Header

from .config import settings
from .domain import Identity
from .errors import ApiError


def _decode(value: str) -> bytes:
    return base64.urlsafe_b64decode(value + "=" * (-len(value) % 4))


def _verify_signed_token(token: str) -> Identity | None:
    if not settings.session_signing_key or "." not in token:
        return None
    payload, signature = token.rsplit(".", 1)
    expected = hmac.new(
        settings.session_signing_key.encode(), payload.encode(), hashlib.sha256
    ).digest()
    try:
        if not hmac.compare_digest(expected, _decode(signature)):
            return None
        user_id, adult = _decode(payload).decode().split(":", 1)
        return Identity(user_id=user_id, adult=adult == "1")
    except (ValueError, UnicodeDecodeError, base64.binascii.Error):
        return None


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

