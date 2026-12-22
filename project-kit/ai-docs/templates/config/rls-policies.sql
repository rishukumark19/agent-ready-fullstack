-- rls-policies.sql
-- Pattern for a user-owned table with Row Level Security, plus a safe admin check.
-- Same code as ai-docs/guides/06-database.md; read that guide for the reason behind each line.
--
-- How to use:
--   1. Do not run this file as it is. Copy the parts you need into a NEW migration file
--      (supabase migration new <name>), rename "bookings" and the columns, and adapt the rules
--      to the permission matrix in ai-docs/project/SPEC.md.
--   2. Apply locally from a clean reset, then test with two users: user B must not be able
--      to read, update or delete user A's rows.
--   3. This is a pattern. Check the current Supabase documentation before relying on any detail.
--
-- The example references public.resources; replace it with your own related table.

-- ---------------------------------------------------------------------------
-- 1. A user-owned table: constraints, indexes, RLS, one policy per operation,
--    and column privileges so users cannot edit every field of their own row.
-- ---------------------------------------------------------------------------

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

-- ---------------------------------------------------------------------------
-- 2. Roles and an admin check that users cannot tamper with.
--    Roles live in a table clients cannot write to. The helper function is
--    "security definer", so it lives in a schema that is NOT exposed to the API.
-- ---------------------------------------------------------------------------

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

-- ---------------------------------------------------------------------------
-- 3. Checklist before this migration is finished
-- ---------------------------------------------------------------------------
-- [ ] RLS is enabled on every new table.
-- [ ] Every policy names its role (to authenticated / to anon). None is left on the default.
-- [ ] Update policies have both "using" and "with check".
-- [ ] Columns used in policies and every foreign key column are indexed.
-- [ ] Users cannot change owner, status, role, price or similar columns on their own rows.
-- [ ] No policy uses "true" on private data.
-- [ ] A test proves a second user and a signed-out request are refused.
