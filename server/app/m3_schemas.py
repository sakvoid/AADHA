from datetime import date
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field


class OtpRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")

    phone: str = Field(min_length=8, max_length=20)


class OtpVerifyRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")

    challengeId: str = Field(min_length=1)
    code: str = Field(min_length=4, max_length=8)
    birthDate: date
    displayName: str = Field(min_length=1, max_length=80)


class PreferenceInput(BaseModel):
    model_config = ConfigDict(extra="forbid")

    topicKey: str = Field(min_length=1, max_length=50)
    doesKey: str | None = Field(default=None, max_length=80)
    acceptsKey: str | None = Field(default=None, max_length=80)
    hardLimit: bool = False
    note: str | None = Field(default=None, max_length=240)


class ProfileUpdate(BaseModel):
    model_config = ConfigDict(extra="forbid")

    displayName: str = Field(min_length=1, max_length=80)
    intent: Literal["need_room", "have_room", "rent_together", "found_someone"]
    homeCity: str | None = Field(default=None, max_length=80)
    moveInDate: date | None = None


class PreferencesUpdate(BaseModel):
    model_config = ConfigDict(extra="forbid")

    preferences: list[PreferenceInput] = Field(max_length=20)


class CostItemInput(BaseModel):
    model_config = ConfigDict(extra="forbid")

    key: str = Field(min_length=1, max_length=60)
    amountPaise: int | None = Field(default=None, ge=0)


class ListingCreate(BaseModel):
    model_config = ConfigDict(extra="forbid")

    locality: str = Field(min_length=1, max_length=100)
    city: str = Field(min_length=1, max_length=80)
    stateCode: str = Field(min_length=1, max_length=10)
    roomType: Literal["private_room", "shared_room", "entire_flat"]
    availableFrom: date
    residents: int = Field(ge=0, le=20)
    monthlyItems: list[CostItemInput] = Field(min_length=1, max_length=20)
    upfrontItems: list[CostItemInput] = Field(min_length=1, max_length=20)
    description: str | None = Field(default=None, max_length=1000)
    householdPreferences: list[PreferenceInput] = Field(default_factory=list, max_length=20)


class ListingUpdate(BaseModel):
    model_config = ConfigDict(extra="forbid")

    revision: int = Field(ge=1)
    availableFrom: date | None = None
    description: str | None = Field(default=None, max_length=1000)
    monthlyItems: list[CostItemInput] | None = Field(default=None, max_length=20)
    upfrontItems: list[CostItemInput] | None = Field(default=None, max_length=20)
    householdPreferences: list[PreferenceInput] | None = Field(default=None, max_length=20)


class DiscoveryQuery(BaseModel):
    city: str | None = None
    stateCode: str | None = None
    locality: str | None = None
    roomType: str | None = None
    monthlyCeilingPaise: int | None = Field(default=None, ge=0)
    upfrontCeilingPaise: int | None = Field(default=None, ge=0)
    moveInFrom: date | None = None
    moveInTo: date | None = None
    cursor: str | None = None
    limit: int = Field(default=20, ge=1, le=50)

