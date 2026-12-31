-- M2 Tuesday Test state. All participant and answer access is authorised in
-- the service layer; these tables keep the same invariants in PostgreSQL.
create table if not exists comparison_round (
    id uuid primary key default gen_random_uuid(),
    room_id text not null references room(id),
    version integer not null default 1 check (version > 0),
    status text not null check (status in ('answering', 'review', 'revealed', 'incomplete', 'withdrawn')),
    participant_ids text[] not null,
    created_at timestamptz not null default now(),
    closed_at timestamptz
);

create table if not exists comparison_answer (
    round_id uuid not null references comparison_round(id),
    -- May be an authenticated user or an approved restricted guest session.
    participant_id text not null,
    topic_key text not null,
    choice_key text,
    last_time text,
    acceptance text check (acceptance in ('fine', 'depends', 'not_ok')),
    note text,
    non_negotiable boolean not null default false,
    updated_at timestamptz not null default now(),
    primary key (round_id, participant_id, topic_key)
);

create table if not exists comparison_consent (
    round_id uuid not null references comparison_round(id),
    participant_id text not null,
    round_version integer not null,
    consented boolean not null,
    created_at timestamptz not null default now(),
    primary key (round_id, participant_id, round_version)
);

create table if not exists house_rule (
    id uuid primary key default gen_random_uuid(),
    round_id uuid not null references comparison_round(id),
    topic_key text not null,
    rule_version integer not null default 1 check (rule_version > 0),
    text_value text not null,
    status text not null check (status in ('draft', 'needs_discussion', 'approved')),
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

create table if not exists house_rule_decision (
    rule_id uuid not null references house_rule(id),
    -- May be an authenticated user or an approved restricted guest session.
    participant_id text not null,
    rule_version integer not null,
    decision text not null check (decision in ('approve', 'pass')),
    private_reason text,
    created_at timestamptz not null default now(),
    primary key (rule_id, participant_id, rule_version)
);

create table if not exists guest_session (
    id uuid primary key default gen_random_uuid(),
    room_id text not null references room(id),
    participant_id text not null unique,
    session_digest text not null unique,
    display_name text not null,
    approved_at timestamptz,
    expires_at timestamptz not null,
    created_at timestamptz not null default now()
);

create index if not exists comparison_round_room_idx on comparison_round(room_id, created_at desc);
create index if not exists comparison_answer_round_idx on comparison_answer(round_id, participant_id);
