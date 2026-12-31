-- Apply with a PostgreSQL migration runner. Money is integer INR paise.
create extension if not exists pgcrypto;

create table if not exists app_user (
    id text primary key,
    phone_hash text unique,
    is_adult boolean not null,
    created_at timestamptz not null default now()
);

create table if not exists room (
    id text primary key,
    revision integer not null check (revision > 0),
    locality text not null,
    city text not null,
    state_code text not null,
    room_type text not null,
    residents integer not null check (residents >= 0),
    status text not null check (status in ('live', 'closed')),
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

create table if not exists room_membership (
    room_id text not null references room(id),
    user_id text not null references app_user(id),
    role text not null check (role in ('host', 'viewer')),
    primary key (room_id, user_id)
);

create table if not exists room_cost_item (
    id uuid primary key default gen_random_uuid(),
    room_id text not null references room(id),
    revision integer not null,
    bucket text not null check (bucket in ('monthly', 'upfront')),
    item_key text not null,
    amount_paise bigint check (amount_paise >= 0),
    unique (room_id, revision, bucket, item_key)
);

create table if not exists guest_invite (
    id uuid primary key default gen_random_uuid(),
    room_id text not null references room(id),
    secret_digest text not null unique,
    issued_by text not null references app_user(id),
    expires_at timestamptz not null,
    used_at timestamptz,
    created_at timestamptz not null default now()
);

create index if not exists guest_invite_active_idx
    on guest_invite (room_id, expires_at)
    where used_at is null;
