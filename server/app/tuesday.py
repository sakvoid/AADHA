from dataclasses import dataclass, field, replace
from datetime import datetime, timezone
import hashlib
import hmac
import secrets
from threading import RLock
from uuid import uuid4

from .config import settings
from .domain import Identity, Membership
from .errors import ApiError
from .store import InMemoryRoomStore


@dataclass(frozen=True)
class Question:
    topic_key: str
    prompt: str
    choices: tuple[str, ...]
    weight: int


QUESTIONS: tuple[Question, ...] = (
    Question(
        "dishes",
        "It’s 10:45 pm. You cooked. The sink is full and you have an early call.",
        ("wash_now", "before_breakfast", "take_turns"),
        10,
    ),
    Question(
        "guests",
        "A friend missed the last bus. They want to stay on the sofa tonight.",
        ("message_group", "ask_first", "no_overnight_stays"),
        20,
    ),
    Question(
        "noise",
        "A work call runs past midnight. Someone gets up at six.",
        ("headset_bedroom", "living_room", "finish_outside"),
        30,
    ),
    Question(
        "chores",
        "The cleaner cancels for a week. The bathroom needs attention.",
        ("rotate_jobs", "split_substitute", "fixed_chores"),
        25,
    ),
    Question(
        "money",
        "One flatmate leaves early. The owner still holds the deposit. Who settles it?",
        ("owner_refund", "agreed_transfer", "pause_and_check"),
        15,
    ),
)
QUESTION_BY_TOPIC = {question.topic_key: question for question in QUESTIONS}


@dataclass(frozen=True)
class Answer:
    topic_key: str
    choice_key: str | None
    last_time: str | None
    acceptance: str | None
    note: str | None
    non_negotiable: bool


@dataclass
class HouseRule:
    id: str
    round_id: str
    topic_key: str
    text: str
    version: int = 1
    decisions: dict[str, tuple[str, str | None]] = field(default_factory=dict)
    status: str = "draft"


@dataclass
class ComparisonRound:
    id: str
    room_id: str
    participants: tuple[str, ...]
    version: int = 1
    status: str = "answering"
    answers: dict[str, dict[str, Answer]] = field(default_factory=dict)
    submitted: set[str] = field(default_factory=set)
    consents: dict[str, bool] = field(default_factory=dict)
    rules: dict[str, HouseRule] = field(default_factory=dict)


@dataclass
class GuestSession:
    token: str
    participant_id: str
    room_id: str
    display_name: str
    approved: bool = False


def _now() -> datetime:
    return datetime.now(timezone.utc)


def _invite_digest(secret: str) -> str:
    key = settings.invite_digest_key or "local-only-invite-key"
    return hmac.new(key.encode(), secret.encode(), hashlib.sha256).hexdigest()


def _answer_dict(answer: Answer) -> dict:
    return {
        "topicKey": answer.topic_key,
        "choiceKey": answer.choice_key,
        "lastTime": answer.last_time,
        "acceptance": answer.acceptance,
        "note": answer.note,
        "nonNegotiable": answer.non_negotiable,
    }


class TuesdayStore:
    """M2 domain store. A PostgreSQL adapter will implement the same rules."""

    def __init__(self, room_store: InMemoryRoomStore):
        self.room_store = room_store
        self.rounds: dict[str, ComparisonRound] = {}
        self.guest_sessions: dict[str, GuestSession] = {}
        self._lock = RLock()

    def resolve_guest_token(self, token: str) -> str | None:
        session = self.guest_sessions.get(token)
        if session is None or not session.approved:
            return None
        return session.participant_id

    def preview_invite(self, invite_id: str) -> dict:
        with self._lock:
            invite = self.room_store.invites.get(invite_id)
            self._check_invite_metadata(invite)
            return {
                "id": invite.id,
                "roomId": invite.room_id,
                "expiresAt": invite.expires_at,
                "requiresHostApproval": True,
            }

    def redeem_invite(self, invite_id: str, secret: str, display_name: str) -> dict:
        with self._lock:
            invite = self.room_store.invites.get(invite_id)
            self._check_invite(invite, secret)
            if not display_name.strip():
                raise ApiError(422, "display_name_required")
            participant_id = f"guest_{secrets.token_hex(8)}"
            token = f"guest_session_{secrets.token_urlsafe(24)}"
            self.room_store.invites[invite_id] = replace(invite, used_at=_now())
            self.guest_sessions[token] = GuestSession(
                token=token,
                participant_id=participant_id,
                room_id=invite.room_id,
                display_name=display_name.strip(),
            )
            return {
                "guestSessionToken": token,
                "participantId": participant_id,
                "roomId": invite.room_id,
                "status": "pending_approval",
            }

    def approve_guest(self, room_id: str, participant_id: str, identity: Identity) -> dict:
        with self._lock:
            self._require_host(room_id, identity)
            for token, session in self.guest_sessions.items():
                if session.room_id == room_id and session.participant_id == participant_id:
                    self.guest_sessions[token] = replace(session, approved=True)
                    self.room_store.memberships[(room_id, participant_id)] = Membership(
                        room_id, participant_id, "viewer"
                    )
                    return {"participantId": participant_id, "status": "approved"}
            raise ApiError(404, "participant_not_found")

    def create_round(self, room_id: str, identity: Identity) -> dict:
        with self._lock:
            self._require_member(room_id, identity)
            participant_ids = tuple(self._approved_participants(room_id))
            if len(participant_ids) < 2:
                raise ApiError(409, "participants_incomplete")
            comparison = ComparisonRound(
                id=f"round_{uuid4().hex}",
                room_id=room_id,
                participants=participant_ids,
            )
            self.rounds[comparison.id] = comparison
            return self.render_round(comparison.id, identity)

    def render_round(self, round_id: str, identity: Identity) -> dict:
        with self._lock:
            comparison = self._get_round(round_id)
            self._require_round_member(comparison, identity)
            result = {
                "id": comparison.id,
                "roomId": comparison.room_id,
                "version": comparison.version,
                "status": comparison.status,
                "questions": [
                    {
                        "topicKey": q.topic_key,
                        "prompt": q.prompt,
                        "choices": list(q.choices),
                        "weight": q.weight,
                    }
                    for q in QUESTIONS
                ],
                "participants": [
                    {
                        "id": participant_id,
                        "displayName": self._display_name(comparison.room_id, participant_id),
                        "isCurrentUser": participant_id == identity.user_id,
                    }
                    for participant_id in comparison.participants
                ],
                "progress": {
                    "submitted": len(comparison.submitted),
                    "required": len(comparison.participants),
                    "consented": sum(
                        1 for value in comparison.consents.values() if value
                    ),
                    "requiredConsent": len(comparison.participants),
                },
                "ownSubmitted": identity.user_id in comparison.submitted,
                "ownConsent": comparison.consents.get(identity.user_id),
                "ownAnswers": [
                    _answer_dict(answer)
                    for answer in comparison.answers.get(identity.user_id, {}).values()
                ],
                "ownConsent": comparison.consents.get(identity.user_id),
                "revealedAnswers": [],
                "compatibility": None,
                "rules": [],
            }
            if comparison.status == "revealed":
                result["revealedAnswers"] = [
                    {
                        "participantId": participant_id,
                        "answers": [
                            _answer_dict(answer)
                            for answer in comparison.answers.get(participant_id, {}).values()
                        ],
                    }
                    for participant_id in comparison.participants
                ]
                result["compatibility"] = self._compatibility(comparison)
                result["rules"] = [self._rule_view(rule, identity.user_id) for rule in comparison.rules.values()]
            return result

    def pending_participants(self, room_id: str, identity: Identity) -> dict:
        with self._lock:
            self._require_host(room_id, identity)
            return {
                "items": [
                    {
                        "participantId": session.participant_id,
                        "displayName": session.display_name,
                        "status": "pending_approval",
                    }
                    for session in self.guest_sessions.values()
                    if session.room_id == room_id and not session.approved
                ]
            }

    def current_round(self, room_id: str, identity: Identity) -> dict:
        with self._lock:
            self._require_member(room_id, identity)
            rounds = [round for round in self.rounds.values() if round.room_id == room_id]
            if not rounds:
                raise ApiError(404, "round_not_found")
            comparison = rounds[-1]
            return self.render_round(comparison.id, identity)

    def submit_answers(
        self,
        round_id: str,
        expected_version: int,
        identity: Identity,
        answers: list[dict],
    ) -> dict:
        with self._lock:
            comparison = self._get_round(round_id)
            self._require_round_member(comparison, identity)
            self._check_version(comparison.version, expected_version, "stale_round")
            if comparison.status in {"revealed", "incomplete", "withdrawn"}:
                raise ApiError(409, "round_closed")
            if comparison.consents.get(identity.user_id) is True:
                raise ApiError(409, "withdraw_consent_first")
            parsed: dict[str, Answer] = {}
            for item in answers:
                topic_key = item["topicKey"]
                question = QUESTION_BY_TOPIC.get(topic_key)
                if question is None or topic_key in parsed:
                    raise ApiError(422, "invalid_answer")
                choice_key = item.get("choiceKey")
                if choice_key is not None and choice_key not in question.choices:
                    raise ApiError(422, "invalid_answer")
                acceptance = item.get("acceptance")
                if acceptance not in {None, "fine", "depends", "not_ok"}:
                    raise ApiError(422, "invalid_answer")
                parsed[topic_key] = Answer(
                    topic_key=topic_key,
                    choice_key=choice_key,
                    last_time=item.get("lastTime"),
                    acceptance=acceptance,
                    note=item.get("note"),
                    non_negotiable=bool(item.get("nonNegotiable", False)),
                )
            if comparison.submitted:
                comparison.version += 1
                comparison.consents.clear()
            comparison.answers[identity.user_id] = parsed
            comparison.submitted.add(identity.user_id)
            comparison.status = (
                "review"
                if comparison.submitted == set(comparison.participants)
                else "answering"
            )
            return self.render_round(round_id, identity)

    def set_consent(
        self,
        round_id: str,
        expected_version: int,
        identity: Identity,
        consented: bool,
    ) -> dict:
        with self._lock:
            comparison = self._get_round(round_id)
            self._require_round_member(comparison, identity)
            self._check_version(comparison.version, expected_version, "stale_round")
            if comparison.status in {"revealed", "incomplete", "withdrawn"}:
                raise ApiError(409, "round_closed")
            if identity.user_id not in comparison.submitted:
                raise ApiError(409, "answers_required")
            if not consented:
                comparison.consents[identity.user_id] = False
                comparison.status = "incomplete"
            else:
                comparison.consents[identity.user_id] = True
                if comparison.submitted == set(comparison.participants) and all(
                    comparison.consents.get(participant_id) is True
                    for participant_id in comparison.participants
                ):
                    comparison.status = "revealed"
                else:
                    comparison.status = "review"
            return self.render_round(round_id, identity)

    def create_rule(
        self,
        round_id: str,
        identity: Identity,
        topic_key: str,
        text: str,
    ) -> dict:
        with self._lock:
            comparison = self._get_round(round_id)
            self._require_round_member(comparison, identity)
            if comparison.status != "revealed":
                raise ApiError(409, "reveal_required")
            if topic_key not in QUESTION_BY_TOPIC or not text.strip():
                raise ApiError(422, "invalid_rule")
            rule = HouseRule(
                id=f"rule_{uuid4().hex}",
                round_id=round_id,
                topic_key=topic_key,
                text=text.strip(),
            )
            comparison.rules[rule.id] = rule
            return self._rule_view(rule, identity.user_id)

    def edit_rule(
        self,
        rule_id: str,
        identity: Identity,
        expected_version: int,
        text: str,
    ) -> dict:
        with self._lock:
            rule, comparison = self._rule_and_round(rule_id)
            self._require_round_member(comparison, identity)
            self._check_version(rule.version, expected_version, "stale_rule")
            if comparison.status != "revealed" or not text.strip():
                raise ApiError(409, "invalid_rule_edit")
            rule.version += 1
            rule.text = text.strip()
            rule.decisions.clear()
            rule.status = "draft"
            return self._rule_view(rule, identity.user_id)

    def approve_rule(
        self,
        rule_id: str,
        identity: Identity,
        expected_version: int,
        decision: str,
        reason: str | None,
    ) -> dict:
        with self._lock:
            rule, comparison = self._rule_and_round(rule_id)
            self._require_round_member(comparison, identity)
            self._check_version(rule.version, expected_version, "stale_rule")
            if decision not in {"approve", "pass"}:
                raise ApiError(422, "invalid_rule_decision")
            if decision == "pass" and not (reason and reason.strip()):
                raise ApiError(422, "pass_reason_required")
            rule.decisions[identity.user_id] = (
                decision,
                reason.strip() if decision == "pass" and reason else None,
            )
            if all(
                rule.decisions.get(participant_id, (None, None))[0] == "approve"
                for participant_id in comparison.participants
            ):
                rule.status = "approved"
            elif any(decision_value[0] == "pass" for decision_value in rule.decisions.values()):
                rule.status = "needs_discussion"
            else:
                rule.status = "draft"
            return self._rule_view(rule, identity.user_id)

    def _check_invite(self, invite, secret: str) -> None:
        self._check_invite_metadata(invite)
        if not hmac.compare_digest(invite.digest, _invite_digest(secret)):
            raise ApiError(404, "invite_invalid")

    def _check_invite_metadata(self, invite) -> None:
        if invite is None:
            raise ApiError(404, "invite_invalid")
        if invite.used_at is not None:
            raise ApiError(409, "invite_used")
        if invite.expires_at <= _now():
            raise ApiError(410, "invite_expired")

    def _approved_participants(self, room_id: str) -> list[str]:
        participant_ids = [
            user_id for (membership_room, user_id), _ in self.room_store.memberships.items()
            if membership_room == room_id
        ]
        for session in self.guest_sessions.values():
            if session.room_id == room_id and session.approved:
                participant_ids.append(session.participant_id)
        return sorted(set(participant_ids))

    def _require_host(self, room_id: str, identity: Identity) -> None:
        membership = self.room_store.memberships.get((room_id, identity.user_id))
        if membership is None or membership.role != "host":
            raise ApiError(403, "forbidden")

    def _require_member(self, room_id: str, identity: Identity) -> None:
        if not identity.adult or identity.user_id not in self._approved_participants(room_id):
            raise ApiError(403, "forbidden")

    def _require_round_member(self, comparison: ComparisonRound, identity: Identity) -> None:
        if identity.user_id not in comparison.participants:
            raise ApiError(403, "forbidden")

    def _get_round(self, round_id: str) -> ComparisonRound:
        comparison = self.rounds.get(round_id)
        if comparison is None:
            raise ApiError(404, "round_not_found")
        return comparison

    def _rule_and_round(self, rule_id: str) -> tuple[HouseRule, ComparisonRound]:
        for comparison in self.rounds.values():
            if rule_id in comparison.rules:
                return comparison.rules[rule_id], comparison
        raise ApiError(404, "rule_not_found")

    def _check_version(self, actual: int, expected: int, code: str) -> None:
        if actual != expected:
            raise ApiError(409, code)

    def _display_name(self, room_id: str, participant_id: str) -> str:
        if participant_id == "user_host":
            return "Asha"
        if participant_id == "user_viewer":
            return "Neel"
        for session in self.guest_sessions.values():
            if session.room_id == room_id and session.participant_id == participant_id:
                return session.display_name
        return "Resident"

    def _rule_view(self, rule: HouseRule, caller_id: str) -> dict:
        caller_decision = rule.decisions.get(caller_id)
        return {
            "id": rule.id,
            "roundId": rule.round_id,
            "topicKey": rule.topic_key,
            "text": rule.text,
            "version": rule.version,
            "status": rule.status,
            "approvals": sum(
                1 for decision in rule.decisions.values() if decision[0] == "approve"
            ),
            "requiredApprovals": len(self.rounds[rule.round_id].participants),
            "myDecision": caller_decision[0] if caller_decision else None,
            "myPrivatePassReason": (
                caller_decision[1]
                if caller_decision and caller_decision[0] == "pass"
                else None
            ),
        }

    def _compatibility(self, comparison: ComparisonRound) -> dict:
        pair_scores = []
        conflicts = []
        for index, left_id in enumerate(comparison.participants):
            for right_id in comparison.participants[index + 1 :]:
                left_to_right, left_conflicts, left_coverage = self._directional_score(
                    comparison, left_id, right_id
                )
                right_to_left, right_conflicts, right_coverage = self._directional_score(
                    comparison, right_id, left_id
                )
                pair_conflicts = left_conflicts + right_conflicts
                conflicts.extend(
                    {
                        "leftParticipantId": left_id,
                        "rightParticipantId": right_id,
                        **conflict,
                    }
                    for conflict in pair_conflicts
                )
                coverage = min(left_coverage, right_coverage)
                score = None if coverage < 80 else min(left_to_right, right_to_left)
                pair_scores.append(
                    {
                        "leftParticipantId": left_id,
                        "rightParticipantId": right_id,
                        "leftToRight": left_to_right,
                        "rightToLeft": right_to_left,
                        "score": score,
                        "coverage": coverage,
                        "needsMoreAnswers": coverage < 80,
                    }
                )
        ranked = [pair for pair in pair_scores if pair["score"] is not None]
        weakest = min(ranked, key=lambda pair: pair["score"]) if ranked else None
        return {
            "status": "needs_more_answers" if any(pair["needsMoreAnswers"] for pair in pair_scores) else "ready",
            "pairScores": pair_scores,
            "weakestPair": weakest,
            "conflicts": conflicts,
        }

    def _directional_score(
        self, comparison: ComparisonRound, source_id: str, target_id: str
    ) -> tuple[int, list[dict], int]:
        source_answers = comparison.answers.get(source_id, {})
        target_answers = comparison.answers.get(target_id, {})
        points = 0
        answered_weight = 0
        conflicts = []
        for question in QUESTIONS:
            source = source_answers.get(question.topic_key)
            target = target_answers.get(question.topic_key)
            if source is None or target is None or source.choice_key is None or target.choice_key is None:
                continue
            answered_weight += question.weight
            if source.choice_key == target.choice_key:
                points += question.weight
                continue
            if source.non_negotiable or target.non_negotiable or target.acceptance == "not_ok":
                conflicts.append(
                    {
                        "topicKey": question.topic_key,
                        "severity": "firm",
                        "kind": "dealbreaker",
                        "message": "The current answers describe a firm boundary.",
                    }
                )
                continue
            if target.acceptance == "depends":
                points += question.weight // 2
                conflicts.append(
                    {
                        "topicKey": question.topic_key,
                        "severity": "open",
                        "kind": "difference",
                        "message": "The answers differ and need a household rule.",
                    }
                )
                continue
            points += question.weight
        directional = round(points * 100 / answered_weight) if answered_weight else 0
        coverage = round(answered_weight * 100 / sum(question.weight for question in QUESTIONS))
        return directional, conflicts, coverage
