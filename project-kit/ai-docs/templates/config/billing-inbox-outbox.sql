-- Starter durable webhook inbox + transactional outbox + 4 separate money
-- state streams (payment, refund, dispute, settlement). Pattern to adapt.
-- Never collapse capture, refund, dispute and settlement into one order_status enum.

begin;

create schema if not exists billing;
revoke all on schema billing from public, anon, authenticated;

-- 1. Raw verified webhook inbox: persist BEFORE acking 200.
-- Derive account_id from a trusted provider-account mapping, never webhook body.
create table billing.inbox (
  provider     text not null,
  account_id   uuid not null,
  event_id     text not null,
  event_type   text not null,
  payload      jsonb not null,
  received_at  timestamptz not null default now(),
  processed_at timestamptz,
  primary key (provider, account_id, event_id)
);
create index inbox_pending on billing.inbox(received_at)
  where processed_at is null;

-- 2. Transactional outbox: claim with FOR UPDATE SKIP LOCKED + lease_token.
-- Perform external side effect (email, fulfillment, refund) AFTER commit,
-- then mark sent_at ONLY if lease_token still matches.
create table billing.outbox (
  id           bigint generated always as identity primary key,
  provider     text not null,
  account_id   uuid not null,
  effect_key   text not null,
  topic        text not null,
  body         jsonb not null,
  available_at timestamptz not null default now(),
  lease_until  timestamptz,
  lease_token  uuid,
  attempts     integer not null default 0,
  sent_at      timestamptz,
  unique (provider, account_id, effect_key)
);
create index outbox_pending on billing.outbox(available_at, id)
  where sent_at is null;

-- 3. Four independent state streams with monotonic version anti-regression.
create table billing.payment (
  provider     text not null,
  account_id   uuid not null,
  object_id    text not null,
  state        text not null check (state in ('pending', 'authorized', 'captured', 'failed', 'cancelled')),
  version      bigint not null check (version >= 0),
  amount_minor bigint not null check (amount_minor >= 0),
  currency     text not null check (currency ~ '^[A-Z]{3}$'),
  primary key (provider, account_id, object_id)
);

create table billing.refund (
  provider     text not null,
  account_id   uuid not null,
  object_id    text not null,
  payment_id   text not null,
  state        text not null check (state in ('pending', 'succeeded', 'failed', 'cancelled')),
  version      bigint not null check (version >= 0),
  amount_minor bigint not null check (amount_minor > 0),
  primary key (provider, account_id, object_id),
  foreign key (provider, account_id, payment_id)
    references billing.payment(provider, account_id, object_id)
);

create table billing.dispute (
  provider   text not null,
  account_id uuid not null,
  object_id  text not null,
  payment_id text not null,
  state      text not null check (state in ('open', 'under_review', 'won', 'lost')),
  version    bigint not null check (version >= 0),
  primary key (provider, account_id, object_id),
  foreign key (provider, account_id, payment_id)
    references billing.payment(provider, account_id, object_id)
);

create table billing.settlement (
  provider   text not null,
  account_id uuid not null,
  object_id  text not null,
  state      text not null check (state in ('pending', 'paid', 'failed', 'reversed')),
  version    bigint not null check (version >= 0),
  net_minor  bigint not null,
  currency   text not null check (currency ~ '^[A-Z]{3}$'),
  primary key (provider, account_id, object_id)
);

revoke all on all tables in schema billing from public, anon, authenticated;
commit;

-- Example worker capture guard CTE (anti-regression + idempotent outbox):
-- Never trust arrival order or webhook timestamps as object revision;
-- serialize per-object reconciliation if the provider lacks a reliable revision.
/*
with advanced as (
  update billing.payment
     set state = 'captured', version = $5
   where provider = $1 and account_id = $2 and object_id = $4
     and version < $5 and state in ('pending', 'authorized')
     and amount_minor = $6 and currency = $7
  returning provider, account_id, object_id
)
insert into billing.outbox(provider, account_id, effect_key, topic, body)
select provider, account_id, 'fulfill:' || object_id, 'order.fulfill',
       jsonb_build_object('payment_id', object_id, 'source_event', $3)
from advanced
on conflict (provider, account_id, effect_key) do nothing;
*/
