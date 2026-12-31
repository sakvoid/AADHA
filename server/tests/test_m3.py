from datetime import date

import pytest
from fastapi.testclient import TestClient

import app.main as main
from app.m3 import M3Store


client = TestClient(main.app)


@pytest.fixture(autouse=True)
def fresh_m3_store():
    main._m3_store = M3Store()


def auth(token: str = "demo-host") -> dict[str, str]:
    return {"Authorization": f"Bearer {token}"}


def listing_payload(**overrides):
    payload = {
        "locality": "Baner",
        "city": "Pune",
        "stateCode": "IN-MH",
        "roomType": "private_room",
        "availableFrom": "2027-06-10",
        "residents": 2,
        "monthlyItems": [
            {"key": "rent", "amountPaise": 1550000},
            {"key": "utilities", "amountPaise": 70000},
        ],
        "upfrontItems": [
            {"key": "first_month", "amountPaise": 1620000},
            {"key": "deposit", "amountPaise": 4500000},
        ],
        "description": "Fictional test listing",
        "householdPreferences": [],
    }
    payload.update(overrides)
    return payload


def create_and_publish(payload=None):
    created = client.post(
        "/v1/listings",
        headers=auth(),
        json=payload or listing_payload(),
    )
    assert created.status_code == 201
    listing = created.json()
    assert listing["status"] == "draft"
    published = client.post(f"/v1/listings/{listing['id']}/publish", headers=auth())
    assert published.status_code == 200
    return published.json()


def test_phone_otp_creates_adult_session_and_rejects_underage():
    requested = client.post("/v1/auth/otp/request", json={"phone": "+91 98765 43210"})
    assert requested.status_code == 202
    challenge_id = requested.json()["challengeId"]
    code = main._m3_store.debug_codes[challenge_id]

    verified = client.post(
        "/v1/auth/otp/verify",
        json={
            "challengeId": challenge_id,
            "code": code,
            "birthDate": "1990-01-01",
            "displayName": "Meera",
        },
    )
    assert verified.status_code == 200
    token = verified.json()["accessToken"]
    profile = client.get("/v1/me/profile", headers=auth(token))
    assert profile.status_code == 200
    assert profile.json()["displayName"] == "Meera"

    underage_request = client.post("/v1/auth/otp/request", json={"phone": "9876543211"})
    underage_id = underage_request.json()["challengeId"]
    underage = client.post(
        "/v1/auth/otp/verify",
        json={
            "challengeId": underage_id,
            "code": main._m3_store.debug_codes[underage_id],
            "birthDate": "2012-01-01",
            "displayName": "Young user",
        },
    )
    assert underage.status_code == 403
    assert underage.json() == {"code": "adult_required"}


def test_profile_separates_what_i_do_from_what_i_accept():
    updated = client.put(
        "/v1/me/profile",
        headers=auth(),
        json={
            "displayName": "Asha",
            "intent": "have_room",
            "homeCity": "Bengaluru",
            "moveInDate": "2027-06-10",
        },
    )
    assert updated.status_code == 200
    preferences = client.put(
        "/v1/me/preferences",
        headers=auth(),
        json={
            "preferences": [
                {
                    "topicKey": "pets",
                    "doesKey": "no_pets",
                    "acceptsKey": "cats_ok",
                    "hardLimit": True,
                },
                {
                    "topicKey": "sleep",
                    "doesKey": "sleep_early",
                    "acceptsKey": "quiet_after_11",
                    "hardLimit": False,
                    "note": "Keep schedules approximate.",
                },
            ]
        },
    )
    assert preferences.status_code == 200
    by_topic = {item["topicKey"]: item for item in preferences.json()["preferences"]}
    assert by_topic["pets"]["doesKey"] == "no_pets"
    assert by_topic["pets"]["acceptsKey"] == "cats_ok"
    assert "phone" not in preferences.json()


def test_location_search_is_nationwide_and_does_not_require_gps():
    response = client.get("/v1/locations", params={"query": "bangalore"})
    assert response.status_code == 200
    assert response.json()["items"][0]["city"] == "Bengaluru"
    assert response.json()["items"][0]["assistedReviewAvailable"] is True

    pune = client.get("/v1/locations", params={"query": "Pune"})
    assert pune.status_code == 200
    assert pune.json()["items"][0]["stateCode"] == "IN-MH"


def test_listing_lifecycle_budget_filter_and_saved_rooms():
    listing = create_and_publish()
    discovery = client.get(
        "/v1/discovery",
        headers=auth("demo-viewer"),
        params={
            "city": "Pune",
            "monthlyCeilingPaise": 1_700_000,
            "upfrontCeilingPaise": 6_200_000,
            "moveInFrom": "2027-06-01",
            "moveInTo": "2027-06-30",
        },
    )
    assert discovery.status_code == 200
    ids = {item["id"] for item in discovery.json()["items"]}
    assert listing["id"] in ids
    assert all(item["city"] == "Pune" for item in discovery.json()["items"])

    saved = client.post(f"/v1/listings/{listing['id']}/save", headers=auth("demo-viewer"))
    assert saved.status_code == 200
    saved_again = client.post(f"/v1/listings/{listing['id']}/save", headers=auth("demo-viewer"))
    assert saved_again.status_code == 200
    saved_list = client.get("/v1/me/saved-listings", headers=auth("demo-viewer"))
    assert [item["id"] for item in saved_list.json()["items"]].count(listing["id"]) == 1

    closed = client.post(f"/v1/listings/{listing['id']}/close", headers=auth())
    assert closed.status_code == 200
    after_close = client.get(
        "/v1/discovery", headers=auth("demo-viewer"), params={"city": "Pune"}
    )
    assert listing["id"] not in {item["id"] for item in after_close.json()["items"]}


def test_unknown_cost_stays_visible_without_budget_and_is_excluded_by_hard_ceiling():
    listing = create_and_publish(
        listing_payload(
            upfrontItems=[
                {"key": "first_month", "amountPaise": 1620000},
                {"key": "deposit", "amountPaise": None},
            ]
        )
    )
    assert listing["moveInPaise"] is None
    all_rooms = client.get("/v1/discovery", headers=auth("demo-viewer"), params={"city": "Pune"})
    assert listing["id"] in {item["id"] for item in all_rooms.json()["items"]}
    hard_budget = client.get(
        "/v1/discovery",
        headers=auth("demo-viewer"),
        params={"city": "Pune", "upfrontCeilingPaise": 6_000_000},
    )
    assert listing["id"] not in {item["id"] for item in hard_budget.json()["items"]}


def test_non_owner_cannot_edit_listing():
    listing = create_and_publish()
    response = client.patch(
        f"/v1/listings/{listing['id']}",
        headers=auth("demo-viewer"),
        json={"revision": listing["revision"], "description": "Not yours"},
    )
    assert response.status_code == 403
    assert response.json() == {"code": "forbidden"}
