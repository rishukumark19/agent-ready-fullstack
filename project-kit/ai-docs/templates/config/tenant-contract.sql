-- Starter pattern to adapt and test locally before any hosted project.
-- Hardened multi-tenant schema using app_private (outside exposed API schemas),
-- composite (tenant_id, id) foreign keys, SECURITY DEFINER helper with fixed
-- search_path, explicit revoke-all + least-privilege grants, and RLS.

-- Pick ONE non-exposed helper schema name per project (`private` as in rls-policies.sql,
-- or `app_private` here) so helpers stay consistent across migrations.
-- Note: only SELECT and INSERT are granted below; add UPDATE/DELETE grants and policies explicitly.

begin;

create schema if not exists app_private;
revoke all on schema app_private from public, anon, authenticated;
grant usage on schema app_private to authenticated;

create table app_private.tenants (
  id         uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now()
);

create table app_private.memberships (
  tenant_id  uuid not null references app_private.tenants(id) on delete cascade,
  user_id    uuid not null references auth.users(id) on delete cascade,
  status     text not null default 'active' check (status in ('active', 'suspended')),
  created_at timestamptz not null default now(),
  primary key (tenant_id, user_id)
);
revoke all on all tables in schema app_private from public, anon, authenticated;

-- Assign ownership of this function to a dedicated non-login role that can
-- ONLY read app_private.memberships (not modify it) where your host allows it.
create or replace function app_private.is_member(p_tenant uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from app_private.memberships m
    where m.tenant_id = p_tenant
      and m.user_id = (select auth.uid())
      and m.status = 'active'
  );
$$;

revoke all on function app_private.is_member(uuid) from public, anon, authenticated;
grant execute on function app_private.is_member(uuid) to authenticated;

-- Composite PK (tenant_id, id) lets child tables enforce tenant-consistent FKs
-- so a row in Tenant A can NEVER reference a parent row belonging to Tenant B.
create table public.projects (
  tenant_id  uuid not null references app_private.tenants(id) on delete cascade,
  id         uuid not null default gen_random_uuid(),
  name       text not null check (char_length(name) between 1 and 120),
  created_at timestamptz not null default now(),
  primary key (tenant_id, id)
);

create table public.tasks (
  tenant_id  uuid not null,
  id         uuid not null default gen_random_uuid(),
  project_id uuid not null,
  title      text not null check (char_length(title) between 1 and 200),
  created_at timestamptz not null default now(),
  primary key (tenant_id, id),
  foreign key (tenant_id, project_id)
    references public.projects(tenant_id, id) on delete cascade
);

create index tasks_project_idx on public.tasks(tenant_id, project_id);

-- Lock down default grants BEFORE adding RLS policies.
revoke all on public.projects, public.tasks from public, anon, authenticated;
grant select, insert on public.projects, public.tasks to authenticated;

alter table public.projects enable row level security;
alter table public.tasks enable row level security;

create policy project_read on public.projects
  for select to authenticated
  using ((select app_private.is_member(tenant_id)));

create policy project_insert on public.projects
  for insert to authenticated
  with check ((select app_private.is_member(tenant_id)));

create policy task_read on public.tasks
  for select to authenticated
  using ((select app_private.is_member(tenant_id)));

create policy task_insert on public.tasks
  for insert to authenticated
  with check ((select app_private.is_member(tenant_id)));

commit;
