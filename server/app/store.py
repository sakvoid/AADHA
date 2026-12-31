from datetime import datetime, timedelta, timezone
import hashlib
import hmac
import secrets
from typing import Protocol
from uuid import uuid4

from .config import settings
from .domain import CostItem, Identity, Invite, Membership, Room, calculate_total
from .errors import ApiError


class RoomStore(Protocol):
    def read_room(self, room_id: str, identity: Identity) -> dict: ...

    def issue_invite(self, room_id: str, revision: int, identity: Identity) -> dict: ...


def _digest(secret: str) -> str:
    key = settings.invite_digest_key or "local-only-invite-key"
    return hmac.new(key.encode(), secret.encode(), hashlib.sha256).hexdigest()


class InMemoryRoomStore:
    """Fixture-backed M1 store. Production replaces this with the Postgres adapter."""

    def __init__(self, rooms: dict[str, Room] | None = None):
        self.rooms = rooms or {
            "room_pune_01": Room(
                id="room_pune_01",
                revision=3,
                locality="Baner",
                city="Pune",
                state_code="IN-MH",
                room_type="private_3bhk",
                residents=2,
                monthly_items=[
                    CostItem("rent", 1_550_000),
                    CostItem("maintenance", 80_000),
                    CostItem("cook_cleaner", 90_000),
                    CostItem("utilities", 70_000),
                ],
                upfront_items=[
                    CostItem("first_month", 1_790_000),
                    CostItem("refundable_deposit", 4_500_000),
                    CostItem("setup", 500_000),
                ],
            )
        }
        self.memberships = {
            ("room_pune_01", "user_host"): Membership("room_pune_01", "user_host", "host"),
            ("room_pune_01", "user_viewer"): Membership(
                "room_pune_01", "user_viewer", "viewer"
            ),
        }
        self.invites: dict[str, Invite] = {}

    def _room_and_membership(self, room_id: str, identity: Identity) -> tuple[Room, Membership]:
        if not identity.adult:
            raise ApiError(403, "forbidden")
        room = self.rooms.get(room_id)
        membership = self.memberships.get((room_id, identity.user_id))
        if room is None or membership is None or room.status != "live":
            raise ApiError(404, "unavailable")
        return room, membership

    def read_room(self, room_id: str, identity: Identity) -> dict:
        room, membership = self._room_and_membership(room_id, identity)
        return {
            "id": room.id,
            "revision": room.revision,
            "locality": room.locality,
            "city": room.city,
            "stateCode": room.state_code,
            "roomType": room.room_type,
            "residents": room.residents,
            "monthlyItems": [
                {"key": item.key, "amountPaise": item.amount_paise}
                for item in room.monthly_items
            ],
            "upfrontItems": [
                {"key": item.key, "amountPaise": item.amount_paise}
                for item in room.upfront_items
            ],
            "monthlyPaise": calculate_total(room.monthly_items),
            "moveInPaise": calculate_total(room.upfront_items),
            "canInvite": membership.role == "host",
        }

    def issue_invite(self, room_id: str, revision: int, identity: Identity) -> dict:
        room, membership = self._room_and_membership(room_id, identity)
        if membership.role != "host":
            raise ApiError(403, "forbidden")
        if revision != room.revision:
            raise ApiError(409, "stale_revision")

        secret = secrets.token_urlsafe(32)
        invite_id = f"invite_{uuid4().hex}"
        expires_at = datetime.now(timezone.utc) + timedelta(hours=48)
        self.invites[invite_id] = Invite(
            id=invite_id,
            room_id=room_id,
            digest=_digest(secret),
            expires_at=expires_at,
            issued_by=identity.user_id,
        )
        return {
            "id": invite_id,
            "shareUrl": f"{settings.app_base_url}/join/{invite_id}#{secret}",
            "expiresAt": expires_at,
        }

