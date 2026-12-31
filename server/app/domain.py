from dataclasses import dataclass, field
from datetime import datetime


@dataclass(frozen=True)
class Identity:
    user_id: str
    adult: bool


@dataclass(frozen=True)
class CostItem:
    key: str
    amount_paise: int | None


@dataclass
class Room:
    id: str
    revision: int
    locality: str
    city: str
    state_code: str
    room_type: str
    residents: int
    monthly_items: list[CostItem]
    upfront_items: list[CostItem]
    status: str = "live"


@dataclass(frozen=True)
class Membership:
    room_id: str
    user_id: str
    role: str


@dataclass(frozen=True)
class Invite:
    id: str
    room_id: str
    digest: str
    expires_at: datetime
    issued_by: str
    used_at: datetime | None = None


def calculate_total(items: list[CostItem]) -> int | None:
    """Return a total only when every item is known; unknown is never zero."""
    if any(item.amount_paise is None for item in items):
        return None
    return sum(item.amount_paise or 0 for item in items)

