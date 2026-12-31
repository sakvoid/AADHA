from fastapi import Depends, FastAPI, Path, Response

from .auth import get_current_identity
from .domain import Identity
from .errors import ApiError, api_error_handler
from .schemas import FailureResponse, InviteRequest, InviteResponse, RoomResponse
from .store import InMemoryRoomStore, RoomStore

app = FastAPI(title="AADHA room and invite API", version="0.1.0")
app.add_exception_handler(ApiError, api_error_handler)

_store: RoomStore = InMemoryRoomStore()


def get_room_store() -> RoomStore:
    return _store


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

