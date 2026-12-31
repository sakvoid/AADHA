from fastapi.testclient import TestClient

from app.domain import CostItem, calculate_total
from app.main import app
from app.main import get_room_store


client = TestClient(app)


def test_room_requires_authentication():
    response = client.get("/v1/rooms/room_pune_01")
    assert response.status_code == 401
    assert response.json() == {"code": "sign_in_required"}


def test_host_reads_calculated_room_totals():
    response = client.get(
        "/v1/rooms/room_pune_01", headers={"Authorization": "Bearer demo-host"}
    )
    assert response.status_code == 200
    body = response.json()
    assert body["monthlyPaise"] == 1_790_000
    assert body["moveInPaise"] == 6_790_000
    assert body["canInvite"] is True


def test_viewer_can_read_but_cannot_issue_invite():
    headers = {"Authorization": "Bearer demo-viewer"}
    read = client.get("/v1/rooms/room_pune_01", headers=headers)
    assert read.status_code == 200
    assert read.json()["canInvite"] is False

    response = client.post(
        "/v1/rooms/room_pune_01/invites",
        headers=headers,
        json={"roomRevision": 3},
    )
    assert response.status_code == 403
    assert response.json() == {"code": "forbidden"}


def test_host_invite_has_private_secret_only_in_response_and_no_store_plaintext():
    response = client.post(
        "/v1/rooms/room_pune_01/invites",
        headers={"Authorization": "Bearer demo-host"},
        json={"roomRevision": 3},
    )
    assert response.status_code == 201
    body = response.json()
    assert body["shareUrl"].startswith("https://")
    assert body["id"].startswith("invite_")
    assert f"/join/{body['id']}#" in body["shareUrl"]
    secret = body["shareUrl"].split('#', 1)[1]
    stored = get_room_store().invites[body["id"]]
    assert secret not in stored.digest


def test_unknown_cost_keeps_total_unknown():
    assert calculate_total([CostItem("first_month", 1_790_000), CostItem("deposit", None)]) is None


def test_stale_revision_is_rejected():
    response = client.post(
        "/v1/rooms/room_pune_01/invites",
        headers={"Authorization": "Bearer demo-host"},
        json={"roomRevision": 2},
    )
    assert response.status_code == 409
    assert response.json() == {"code": "stale_revision"}
