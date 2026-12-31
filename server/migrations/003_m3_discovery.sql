-- M3 account, profile, listing and discovery state.
-- No exact address or private work location is stored in this slice.
create table if not exists otp_challenge (
    id uuid primary key default gen_random_uuid(),
    phone_hash text not null,
    code_digest text not null,
    expires_at timestamptz not null,
    attempts integer not null default 0,
    used_at timestamptz,
    created_at timestamptz not null default now()
);

create table if not exists user_profile (
    user_id text primary key references app_user(id),
    display_name text not null,
    intent text not null check (intent in ('need_room', 'have_room', 'rent_together', 'found_someone')),
    home_city text,
    move_in_date date,
    updated_at timestamptz not null default now()
);

create table if not exists user_preference (
    user_id text not null references app_user(id),
    topic_key text not null,
    does_key text,
    accepts_key text,
    hard_limit boolean not null default false,
    note text,
    updated_at timestamptz not null default now(),
    primary key (user_id, topic_key)
);

create table if not exists listing (
    id text primary key,
    owner_id text not null references app_user(id),
    revision integer not null default 1 check (revision > 0),
    locality text not null,
    city text not null,
    state_code text not null,
    room_type text not null check (room_type in ('private_room', 'shared_room', 'entire_flat')),
    available_from date not null,
    residents integer not null check (residents >= 0),
    description text,
    status text not null check (status in ('draft', 'live', 'closed', 'expired')),
    confirmed_at timestamptz,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

create table if not exists listing_cost_item (
    id uuid primary key default gen_random_uuid(),
    listing_id text not null references listing(id),
    bucket text not null check (bucket in ('monthly', 'upfront')),
    item_key text not null,
    amount_paise bigint check (amount_paise >= 0),
    unique (listing_id, bucket, item_key)
);

create table if not exists listing_preference (
    listing_id text not null references listing(id),
    topic_key text not null,
    does_key text,
    accepts_key text,
    hard_limit boolean not null default false,
    note text,
    primary key (listing_id, topic_key)
);

create table if not exists saved_listing (
    user_id text not null references app_user(id),
    listing_id text not null references listing(id),
    created_at timestamptz not null default now(),
    primary key (user_id, listing_id)
);

create index if not exists listing_discovery_idx
    on listing (status, state_code, city, locality, available_from);
create index if not exists saved_listing_user_idx on saved_listing(user_id, created_at desc);
