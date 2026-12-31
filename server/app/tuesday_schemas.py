from datetime import datetime
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field


class AnswerInput(BaseModel):
    model_config = ConfigDict(extra="forbid")

    topicKey: str = Field(min_length=1)
    choiceKey: str | None = None
    lastTime: str | None = Field(default=None, max_length=500)
    acceptance: Literal["fine", "depends", "not_ok"] | None = None
    note: str | None = Field(default=None, max_length=500)
    nonNegotiable: bool = False


class AnswerSubmission(BaseModel):
    model_config = ConfigDict(extra="forbid")

    roundVersion: int = Field(ge=1)
    answers: list[AnswerInput] = Field(max_length=5)


class ConsentSubmission(BaseModel):
    model_config = ConfigDict(extra="forbid")

    roundVersion: int = Field(ge=1)
    consented: bool


class GuestJoinRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")

    secret: str = Field(min_length=1, max_length=200)
    displayName: str = Field(min_length=1, max_length=80)


class RuleCreateRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")

    topicKey: str = Field(min_length=1)
    text: str = Field(min_length=1, max_length=500)


class RuleEditRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")

    ruleVersion: int = Field(ge=1)
    text: str = Field(min_length=1, max_length=500)


class RuleApprovalRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")

    ruleVersion: int = Field(ge=1)
    decision: Literal["approve", "pass"]
    reason: str | None = Field(default=None, max_length=500)


class FailureResponse(BaseModel):
    code: str

