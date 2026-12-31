import pytest
from fastapi.testclient import TestClient

import app.main as main
from app.store import InMemoryRoomStore
from app.tuesday import TuesdayStore


client = TestClient(main.app)


@pytest.fixture(autouse=True)
def fresh_m2_store():
    main._store = InMemoryRoomStore()
    main._tuesday_store = TuesdayStore(main._store)


def auth(user: str) -> dict[str, str]:
    return {"Authorization": f"Bearer {user}"}


def answer_set(guest_difference: bool = False) -> list[dict]:
    answers = []
    for topic, choice in [
        ("dishes", "wash_now"),
        ("guests", "no_overnight_stays" if guest_difference else "ask_first"),
        ("noise", "headset_bedroom"),
        ("chores", "rotate_jobs"),
        ("money", "owner_refund"),
    ]:
        answers.append(
            {
                "topicKey": topic,
                "choiceKey": choice,
                "acceptance": "not_ok" if guest_difference and topic == "guests" else "fine",
                "nonNegotiable": guest_difference and topic == "guests",
                "lastTime": "I handled it this way last time.",
                "note": None,
            }
        )
    return answers


def create_round() -> tuple[str, int]:
    response = client.post("/v1/rooms/room_pune_01/comparisons", headers=auth("demo-host"))
    assert response.status_code == 201
    body = response.json()
    return body["id"], body["version"]


def submit(round_id: str, user: str, version: int, *, different: bool = False) -> dict:
    response = client.put(
        f"/v1/comparisons/{round_id}/answers",
        headers=auth(user),
        json={"roundVersion": version, "answers": answer_set(different)},
    )
    assert response.status_code == 200
    return response.json()


def test_answers_are_private_until_all_participants_consent():
    round_id, version = create_round()
    host_view = submit(round_id, "demo-host", version)
    assert host_view["progress"] == {
        "submitted": 1,
        "required": 2,
        "consented": 0,
        "requiredConsent": 2,
    }
    assert host_view["revealedAnswers"] == []
    assert len(host_view["ownAnswers"]) == 5
    assert host_view["ownSubmitted"] is True
    assert host_view["ownConsent"] is None

    viewer_view = client.get(f"/v1/comparisons/{round_id}", headers=auth("demo-viewer"))
    assert viewer_view.status_code == 200
    assert viewer_view.json()["ownAnswers"] == []
    assert viewer_view.json()["revealedAnswers"] == []
    assert viewer_view.json()["ownSubmitted"] is False

    updated = submit(round_id, "demo-viewer", version, different=True)
    assert updated["version"] == 2
    host_consent = client.post(
        f"/v1/comparisons/{round_id}/consent",
        headers=auth("demo-host"),
        json={"roundVersion": 2, "consented": True},
    )
    assert host_consent.status_code == 200
    assert host_consent.json()["status"] == "review"
    assert host_consent.json()["revealedAnswers"] == []

    viewer_consent = client.post(
        f"/v1/comparisons/{round_id}/consent",
        headers=auth("demo-viewer"),
        json={"roundVersion": 2, "consented": True},
    )
    assert viewer_consent.status_code == 200
    body = viewer_consent.json()
    assert body["status"] == "revealed"
    assert len(body["revealedAnswers"]) == 2
    assert body["compatibility"]["status"] == "ready"
    assert any(conflict["severity"] == "firm" for conflict in body["compatibility"]["conflicts"])


def test_declining_consent_closes_round_and_requires_fresh_round():
    round_id, version = create_round()
    submit(round_id, "demo-host", version)
    submit(round_id, "demo-viewer", version)

    declined = client.post(
        f"/v1/comparisons/{round_id}/consent",
        headers=auth("demo-host"),
        json={"roundVersion": 2, "consented": False},
    )
    assert declined.status_code == 200
    assert declined.json()["status"] == "incomplete"

    blocked = client.post(
        f"/v1/comparisons/{round_id}/consent",
        headers=auth("demo-viewer"),
        json={"roundVersion": 2, "consented": True},
    )
    assert blocked.status_code == 409
    assert blocked.json() == {"code": "round_closed"}

    fresh = client.post("/v1/rooms/room_pune_01/comparisons", headers=auth("demo-host"))
    assert fresh.status_code == 201
    assert fresh.json()["status"] == "answering"


def test_guest_preview_does_not_consume_invite_and_join_requires_approval():
    issued = client.post(
        "/v1/rooms/room_pune_01/invites",
        headers=auth("demo-host"),
        json={"roomRevision": 3},
    ).json()
    invite_id = issued["id"]
    assert f"/join/{invite_id}#" in issued["shareUrl"]
    secret = issued["shareUrl"].split("#", 1)[1]

    preview = client.get(
        f"/v1/guest/invites/{invite_id}/preview",
    )
    assert preview.status_code == 200
    assert preview.json()["requiresHostApproval"] is True
    assert "answers" not in preview.json()

    joined = client.post(
        f"/v1/guest/invites/{invite_id}/join",
        json={"secret": secret, "displayName": "Meera"},
    )
    assert joined.status_code == 201
    guest = joined.json()
    assert guest["status"] == "pending_approval"

    pending = client.get(
        "/v1/rooms/room_pune_01/participants/pending",
        headers=auth("demo-host"),
    )
    assert pending.status_code == 200
    assert pending.json()["items"] == [{
        "participantId": guest["participantId"],
        "displayName": "Meera",
        "status": "pending_approval",
    }]

    replay = client.post(
        f"/v1/guest/invites/{invite_id}/join",
        json={"secret": secret, "displayName": "Meera again"},
    )
    assert replay.status_code == 409
    assert replay.json() == {"code": "invite_used"}

    before_approval = client.post(
        "/v1/rooms/room_pune_01/comparisons", headers={"Authorization": f"Bearer {guest['guestSessionToken']}"}
    )
    assert before_approval.status_code == 401

    approved = client.post(
        f"/v1/rooms/room_pune_01/participants/{guest['participantId']}/approve",
        headers=auth("demo-host"),
    )
    assert approved.status_code == 200
    assert approved.json()["status"] == "approved"

    guest_round = client.post(
        "/v1/rooms/room_pune_01/comparisons",
        headers={"Authorization": f"Bearer {guest['guestSessionToken']}"},
    )
    assert guest_round.status_code == 201
    assert guest["participantId"] in {
        participant["id"] for participant in guest_round.json()["participants"]
    }

    current = client.get(
        "/v1/rooms/room_pune_01/comparisons/current",
        headers={"Authorization": f"Bearer {guest['guestSessionToken']}"},
    )
    assert current.status_code == 200
    assert current.json()["id"] == guest_round.json()["id"]


def test_rule_approvals_reset_on_edit_and_stale_votes_are_rejected():
    round_id, version = create_round()
    submit(round_id, "demo-host", version)
    submit(round_id, "demo-viewer", version)
    for user in ("demo-host", "demo-viewer"):
        response = client.post(
            f"/v1/comparisons/{round_id}/consent",
            headers=auth(user),
            json={"roundVersion": 2, "consented": True},
        )
        assert response.status_code == 200

    created = client.post(
        f"/v1/comparisons/{round_id}/rules",
        headers=auth("demo-host"),
        json={"topicKey": "guests", "text": "Ask everyone before an overnight guest."},
    )
    assert created.status_code == 201
    rule = created.json()

    first_approval = client.post(
        f"/v1/comparison-rules/{rule['id']}/approval",
        headers=auth("demo-host"),
        json={"ruleVersion": 1, "decision": "approve"},
    )
    assert first_approval.status_code == 200
    assert first_approval.json()["approvals"] == 1

    missing_reason = client.post(
        f"/v1/comparison-rules/{rule['id']}/approval",
        headers=auth("demo-viewer"),
        json={"ruleVersion": 1, "decision": "pass"},
    )
    assert missing_reason.status_code == 422
    assert missing_reason.json() == {"code": "pass_reason_required"}

    edited = client.patch(
        f"/v1/comparison-rules/{rule['id']}",
        headers=auth("demo-host"),
        json={"ruleVersion": 1, "text": "Overnight guests are weekends only after group agreement."},
    )
    assert edited.status_code == 200
    assert edited.json()["version"] == 2
    assert edited.json()["approvals"] == 0

    stale_vote = client.post(
        f"/v1/comparison-rules/{rule['id']}/approval",
        headers=auth("demo-viewer"),
        json={"ruleVersion": 1, "decision": "approve"},
    )
    assert stale_vote.status_code == 409
    assert stale_vote.json() == {"code": "stale_rule"}

    for user in ("demo-host", "demo-viewer"):
        response = client.post(
            f"/v1/comparison-rules/{rule['id']}/approval",
            headers=auth(user),
            json={"ruleVersion": 2, "decision": "approve"},
        )
        assert response.status_code == 200
    assert response.json()["status"] == "approved"
