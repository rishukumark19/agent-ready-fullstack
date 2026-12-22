# 06. Database

The database is the part of the product that is hardest to change later and most expensive to get wrong. Code can be redeployed in a minute; lost or leaked data cannot be taken back.

This guide assumes Postgres (Supabase by default). The design rules apply to any Postgres host.

## Rules for the AI

1. Design the schema from the spec and the permission matrix before writing any query. Show it to the owner (tables, columns, relations, constraints) and get approval.
2. Every schema change is a migration file in git. Never change a hosted database through the dashboard, and never edit a migration that has already been applied anywhere shared. Write a new one.
3. Every table in a client-reachable schema gets Row Level Security enabled in the same migration that creates it, with one policy per operation and an explicit role.
4. Constraints are mandatory, not optional: primary key, foreign keys, `not null`, `unique`, `check`. If a rule must always be true, the database enforces it.
5. Never run `drop`, `truncate`, `delete` or `update` without a precise `where`, or a database reset, against anything but the local database without explicit approval. State what will be lost first.
6. Local development and tests never use the production database or its keys.
7. After each schema change: regenerate TypeScript types, update seed data, add or update RLS tests.
8. Explain each table and policy to the owner in one or two plain sentences.

## Schema design rules

| Topic | Rule |
| --- | --- |
| Naming | `snake_case`, plural table names (`bookings`), singular column names, foreign keys as `<thing>_id` |
| Primary key | `uuid` with `default gen_random_uuid()`, or `bigint generated always as identity`. Use identity columns, not `serial` ([PostgreSQL wiki](https://wiki.postgresql.org/wiki/Don%27t_Do_This)) |
| Time | `timestamptz`, never `timestamp` without time zone ([PostgreSQL wiki](https://wiki.postgresql.org/wiki/Don%27t_Do_This)). Store UTC, format in the UI |
| Text | `text` with a `check` on length where needed, not `varchar(n)` or `char(n)` by default ([PostgreSQL wiki](https://wiki.postgresql.org/wiki/Don%27t_Do_This)) |
| Money | Integer in the smallest unit (paise, cents) or `numeric`, plus a currency column. Never `float`, never the `money` type ([PostgreSQL wiki](https://wiki.postgresql.org/wiki/Don%27t_Do_This)) |
| Status fields | `text` with a `check (status in (...))`, or an enum type if values are stable |
| Booleans | `not null default false`. A nullable boolean has three states |
| Ownership | Every user-owned row has an owner column referencing the user, `not null` |
| Audit columns | `created_at timestamptz not null default now()` and `updated_at` maintained by a trigger |
| Foreign keys | Always declared, with a deliberate `on delete` action. Postgres does not index the referencing column automatically, so add the index yourself ([PostgreSQL docs](https://www.postgresql.org/docs/current/ddl-constraints.html)) |
| Deleting | Decide per table: hard delete, or soft delete with `deleted_at`. Soft delete means every query and policy must filter it |
| JSON | `jsonb` only for truly unstructured data. If you filter or join on it, it should be a column |
| Queries | Prefer `not exists` over `not in` with a subquery; use half-open ranges (`>=` start, `<` end) for time, not `between` ([PostgreSQL wiki](https://wiki.postgresql.org/wiki/Don%27t_Do_This)) |

## A complete table, the right way

A pattern to adapt. It is also saved in `ai-docs/templates/config/rls-policies.sql`.

```sql
create table public.bookings (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null default auth.uid() references auth.users (id) on delete cascade,
  resource_id uuid not null references public.resources (id) on delete restrict,
  starts_at   timestamptz not null,
  ends_at     timestamptz not null,
  status      text not null default 'pending'
              check (status in ('pending', 'confirmed', 'cancelled')),
  note        text check (char_length(note) <= 2000),
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  constraint bookings_time_order check (ends_at > starts_at)
);

-- Foreign key and policy columns need their own indexes.
create index bookings_user_id_idx on public.bookings (user_id);
create index bookings_resource_id_idx on public.bookings (resource_id);

alter table public.bookings enable row level security;

create policy "bookings_select_own" on public.bookings
  for select to authenticated
  using ((select auth.uid()) = user_id);

create policy "bookings_insert_own" on public.bookings
  for insert to authenticated
  with check ((select auth.uid()) = user_id);

create policy "bookings_update_own" on public.bookings
  for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "bookings_delete_own" on public.bookings
  for delete to authenticated
  using ((select auth.uid()) = user_id);

-- RLS decides which ROWS. Column privileges decide which COLUMNS.
-- Users may edit their note, but not status, owner or times.
revoke update on public.bookings from authenticated;
grant update (note) on public.bookings to authenticated;
```

Why each part is there, from the [Supabase RLS guide](https://supabase.com/docs/guides/database/postgres/row-level-security):

- One policy per operation. Postgres does not accept several operations in one `for` clause.
- `to authenticated` is explicit. Without `to`, a policy applies to `public`, which includes signed-out (`anon`) requests.
- `(select auth.uid())` instead of bare `auth.uid()` lets Postgres evaluate it once per statement rather than once per row.
- `update` needs both `using` (which existing rows) and `with check` (what the row may become). Without `with check`, a user could reassign a row to someone else.
- Columns used in policies are indexed, or every query becomes slow as the table grows.

The last two lines matter and are often missed: an "update own row" policy lets a user change every column of that row, including `status`. Limit columns with privileges, or do the write on the server.

## Roles and admin checks

- Never authorize from `raw_user_meta_data` / `user_metadata`. Users can change it themselves through `auth.updateUser()` ([Supabase RLS guide](https://supabase.com/docs/guides/database/postgres/row-level-security)).
- Keep roles in a table that clients cannot write to, and check it through a helper function.

```sql
create schema if not exists private;

create table public.user_roles (
  user_id uuid primary key references auth.users (id) on delete cascade,
  role    text not null check (role in ('staff', 'admin'))
);
alter table public.user_roles enable row level security;
-- No policies on purpose: clients cannot read or write this table.

create or replace function private.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.user_roles
    where user_id = (select auth.uid())
      and role = 'admin'
  );
$$;

revoke all on function private.is_admin() from public, anon, authenticated;
grant usage on schema private to authenticated;
grant execute on function private.is_admin() to authenticated;

create policy "bookings_select_admin" on public.bookings
  for select to authenticated
  using ((select private.is_admin()));
```

A `security definer` function runs with its creator's rights, so it bypasses RLS. Supabase's guidance: set `search_path = ''`, schema-qualify every name, and never create such a function in a schema exposed through the Data API ([Supabase RLS guide](https://supabase.com/docs/guides/database/postgres/row-level-security)). That is why it lives in `private`.

## Things that bypass RLS

Know these, because each one has caused real leaks:

- The secret key (legacy `service_role`). It bypasses RLS entirely and must stay in server code ([Supabase API keys](https://supabase.com/docs/guides/getting-started/api-keys)).
- Views. They bypass RLS by default; on Postgres 15 and later create them with `security_invoker = true` ([Supabase RLS guide](https://supabase.com/docs/guides/database/postgres/row-level-security)).
- `security definer` functions (above).
- A direct Postgres connection from server code through an ORM, which normally connects as a privileged role. Then authorization is entirely the job of your server code (see `08-backend-and-api.md`).
- Default grants. Policies do not remove table privileges; revoke what a role should not have ([Supabase RLS guide](https://supabase.com/docs/guides/database/postgres/row-level-security)).

## Rules the database should enforce for you

| Business rule | Mechanism |
| --- | --- |
| No two accounts with the same email or slug | `unique` index (use `lower(email)` or `citext` for case-insensitive) |
| No double booking of a slot | Exclusion constraint (below) or a unique index on the slot |
| Stock never below zero | `check (stock >= 0)` and a single `update ... set stock = stock - 1 where stock > 0` |
| A payment is processed once | `unique` on the provider's payment or event id |
| Several writes succeed or fail together | One transaction, usually a Postgres function called through RPC |

```sql
create extension if not exists btree_gist with schema extensions;

alter table public.bookings
  add constraint bookings_no_overlap
  exclude using gist (
    resource_id with =,
    tstzrange(starts_at, ends_at) with &&
  )
  where (status <> 'cancelled');
```

"Check then insert" in application code is a race condition: two requests both pass the check and both insert. Only a constraint or a lock prevents that.

## Migrations workflow (Supabase CLI)

Commands from the [Supabase managing-environments guide](https://supabase.com/docs/guides/deployment/managing-environments). Confirm flags with `supabase --help` for the installed CLI version.

| Step | Command |
| --- | --- |
| One-time setup | `supabase init`, then `supabase start` (local stack in Docker) |
| New migration | `supabase migration new <name>` and write the SQL |
| Or capture local changes | `supabase db diff -f <name>`, then read the generated SQL |
| Rebuild local database from migrations and `supabase/seed.sql` | `supabase db reset` |
| Regenerate types | `supabase gen types typescript` into a committed file |
| Link a hosted project | `supabase link --project-ref <id>` |
| Apply to the hosted project | `supabase db push` (from CI, after review) |

Rules:

- `supabase db reset` is for the local database only.
- Production migrations run from CI or a deliberate manual step after merge, never from an agent session.
- Use separate hosted projects for staging and production; the staging project must be created fresh so migrations apply cleanly ([Supabase managing-environments guide](https://supabase.com/docs/guides/deployment/managing-environments)).

### Changing a live schema safely

Use expand, migrate, contract. Never rename or drop in one step on a live table.

1. Expand: add the new column or table, nullable or with a default. Deploy.
2. Migrate: write to both, backfill old rows in batches. Deploy code that reads the new shape.
3. Contract: once nothing reads the old shape, drop it in a later migration.

Take a backup before any migration that rewrites or deletes data, and write down how to roll back.

## Performance basics

- Index what you filter, join and sort by. Check slow queries with `explain analyze` rather than guessing.
- Select only the columns you need; never `select *` into a client response.
- Paginate every list. No unbounded queries.
- Avoid N+1: fetch related rows in one query (join or nested select), not one query per row.
- Serverless and edge code that opens direct Postgres connections must use the pooler in transaction mode (port 6543), where prepared statements are not supported; with Drizzle and postgres.js set `prepare: false` ([Supabase connection guide](https://supabase.com/docs/guides/database/connecting-to-postgres)).
- Review the Supabase Performance Advisor before launch and load-test in staging if you expect real traffic ([Supabase production checklist](https://supabase.com/docs/guides/deployment/going-into-prod.md)). Also clear the warnings in the dashboard's Security Advisor.

## Seed data, backups, deletion

- `supabase/seed.sql` holds fake development data only. Never real customer data, never production dumps on a laptop.
- Backups: Supabase Free has no automatic backups; Pro includes daily backups kept for 7 days ([Supabase pricing](https://supabase.com/pricing)). Point-in-time recovery restores to a chosen moment and is recommended once the database is expected to exceed 4 GB ([Supabase production checklist](https://supabase.com/docs/guides/deployment/going-into-prod.md)).
- A backup that has never been restored is a hope, not a backup. Test a restore before launch and note the steps in `HANDOVER.md`.
- Plan how a user's data is exported and deleted (see `20-legal-and-privacy.md`). `on delete cascade` from the user row is the simplest correct start.

## How to verify

- [ ] Every table in `public` has RLS enabled and at least one policy, or is deliberately closed.
- [ ] Signed out: cannot read or write private data. User A: cannot read, update or delete user B's rows. User: cannot change protected columns. Each has an automated test.
- [ ] `supabase db reset` rebuilds the database from zero without errors.
- [ ] Generated types are committed and match the schema.
- [ ] Foreign keys and policy columns are indexed.
