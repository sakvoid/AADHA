from datetime import datetime
from pydantic import BaseModel, ConfigDict, Field


class CostItemResponse(BaseModel):
    model_config = ConfigDict(extra="forbid")

    key: str = Field(min_length=1)
    amountPaise: int | None = Field(default=None, ge=0)


class RoomResponse(BaseModel):
    model_config = ConfigDict(extra="forbid")

    id: str = Field(min_length=1)
    revision: int = Field(ge=1)
    locality: str = Field(min_length=1)
    city: str = Field(min_length=1)
    stateCode: str = Field(min_length=1)
    roomType: str = Field(min_length=1)
    residents: int = Field(ge=0)
    monthlyItems: list[CostItemResponse] = Field(min_length=1)
    upfrontItems: list[CostItemResponse] = Field(min_length=1)
    monthlyPaise: int | None = Field(default=None, ge=0)
    moveInPaise: int | None = Field(default=None, ge=0)
    canInvite: bool


class InviteRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")

    roomRevision: int = Field(ge=1)


class InviteResponse(BaseModel):
    model_config = ConfigDict(extra="forbid")

    id: str = Field(min_length=1)
    shareUrl: str = Field(pattern=r"^https://")
    expiresAt: datetime


class FailureResponse(BaseModel):
    code: str

