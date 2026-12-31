from fastapi import Depends, FastAPI, Header, Path, Response

from .auth import get_current_identity
from .domain import Identity
from .errors import ApiError, api_error_handler
from .schemas import FailureResponse, InviteRequest, InviteResponse, RoomResponse
from .store import InMemoryRoomStore, RoomStore
from .tuesday import TuesdayStore
from .tuesday_schemas import (
    AnswerSubmission,
    ConsentSubmission,
    GuestJoinRequest,
    RuleApprovalRequest,
    RuleCreateRequest,
    RuleEditRequest,
)

app = FastAPI(title="AADHA room and invite API", version="0.1.0")
app.add_exception_handler(ApiError, api_error_handler)

_store: RoomStore = InMemoryRoomStore()
_tuesday_store = TuesdayStore(_store)


def get_room_store() -> RoomStore:
    return _store


def get_tuesday_store() -> TuesdayStore:
    return _tuesday_store


async def get_tuesday_identity(
    authorization: str | None = Header(default=None),
    store: TuesdayStore = Depends(get_tuesday_store),
) -> Identity:
    if authorization and authorization.startswith("Bearer guest_session_"):
        participant_id = store.resolve_guest_token(authorization.removeprefix("Bearer ").strip())
        if participant_id is None:
            raise ApiError(401, "sign_in_required")
        return Identity(participant_id, True)
    return await get_current_identity(authorization)


@app.get("/healthz", include_in_schema=False)
def healthz() -> dict[str, str]:
    return {"status": "ok"}


@app.get(
    "/v1/rooms/{room_id}",
    response_model=RoomResponse,
    responses={401: {"model": FailureResponse}, 403: {"model": FailureResponse}},
)
def read_room(
    room_id: str = Path(min_length=1),
    identity: Identity = Depends(get_current_identity),
    store: RoomStore = Depends(get_room_store),
) -> dict:
    return store.read_room(room_id, identity)


@app.post(
    "/v1/rooms/{room_id}/invites",
    response_model=InviteResponse,
    status_code=201,
    responses={401: {"model": FailureResponse}, 403: {"model": FailureResponse}},
)
def issue_invite(
    body: InviteRequest,
    response: Response,
    room_id: str = Path(min_length=1),
    identity: Identity = Depends(get_current_identity),
    store: RoomStore = Depends(get_room_store),
) -> dict:
    result = store.issue_invite(room_id, body.roomRevision, identity)
    response.headers["Cache-Control"] = "no-store"
    return result


@app.get("/v1/guest/invites/{invite_id}/preview")
def preview_guest_invite(
    invite_id: str = Path(min_length=1),
    store: TuesdayStore = Depends(get_tuesday_store),
) -> dict:
    return store.preview_invite(invite_id)


@app.post("/v1/guest/invites/{invite_id}/join", status_code=201)
def join_guest_invite(
    body: GuestJoinRequest,
    invite_id: str = Path(min_length=1),
    store: TuesdayStore = Depends(get_tuesday_store),
) -> dict:
    return store.redeem_invite(invite_id, body.secret, body.displayName)


@app.post("/v1/rooms/{room_id}/participants/{participant_id}/approve")
def approve_participant(
    room_id: str = Path(min_length=1),
    participant_id: str = Path(min_length=1),
    identity: Identity = Depends(get_current_identity),
    store: TuesdayStore = Depends(get_tuesday_store),
) -> dict:
    return store.approve_guest(room_id, participant_id, identity)


@app.post("/v1/rooms/{room_id}/comparisons", status_code=201)
def create_comparison(
    room_id: str = Path(min_length=1),
    identity: Identity = Depends(get_tuesday_identity),
    store: TuesdayStore = Depends(get_tuesday_store),
) -> dict:
    return store.create_round(room_id, identity)


@app.get("/v1/comparisons/{round_id}")
def read_comparison(
    round_id: str = Path(min_length=1),
    identity: Identity = Depends(get_tuesday_identity),
    store: TuesdayStore = Depends(get_tuesday_store),
) -> dict:
    return store.render_round(round_id, identity)


@app.put("/v1/comparisons/{round_id}/answers")
def submit_comparison_answers(
    body: AnswerSubmission,
    round_id: str = Path(min_length=1),
    identity: Identity = Depends(get_tuesday_identity),
    store: TuesdayStore = Depends(get_tuesday_store),
) -> dict:
    return store.submit_answers(
        round_id,
        body.roundVersion,
        identity,
        [answer.model_dump() for answer in body.answers],
    )


@app.post("/v1/comparisons/{round_id}/consent")
def submit_comparison_consent(
    body: ConsentSubmission,
    round_id: str = Path(min_length=1),
    identity: Identity = Depends(get_tuesday_identity),
    store: TuesdayStore = Depends(get_tuesday_store),
) -> dict:
    return store.set_consent(round_id, body.roundVersion, identity, body.consented)


@app.post("/v1/comparisons/{round_id}/rules", status_code=201)
def create_house_rule(
    body: RuleCreateRequest,
    round_id: str = Path(min_length=1),
    identity: Identity = Depends(get_tuesday_identity),
    store: TuesdayStore = Depends(get_tuesday_store),
) -> dict:
    return store.create_rule(round_id, identity, body.topicKey, body.text)


@app.patch("/v1/comparison-rules/{rule_id}")
def edit_house_rule(
    body: RuleEditRequest,
    rule_id: str = Path(min_length=1),
    identity: Identity = Depends(get_tuesday_identity),
    store: TuesdayStore = Depends(get_tuesday_store),
) -> dict:
    return store.edit_rule(rule_id, identity, body.ruleVersion, body.text)


@app.post("/v1/comparison-rules/{rule_id}/approval")
def approve_house_rule(
    body: RuleApprovalRequest,
    rule_id: str = Path(min_length=1),
    identity: Identity = Depends(get_tuesday_identity),
    store: TuesdayStore = Depends(get_tuesday_store),
) -> dict:
    return store.approve_rule(
        rule_id,
        identity,
        body.ruleVersion,
        body.decision,
        body.reason,
    )

