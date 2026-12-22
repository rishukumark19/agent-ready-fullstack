-- Starter pgTAP negative + positive isolation test (run via: supabase test db).
-- Extend with anonymous access, cross-tenant reads/updates/deletes, and revoked
-- membership checks. Always keep positive controls (denying everyone != isolation).

begin;
create extension if not exists pgtap with schema extensions;
set local search_path = public, extensions;
select plan(8);

-- Newer/older Supabase Auth schemas may require extra NOT NULL columns on auth.users
-- (such as instance_id, aud, role, email). Populate those if this minimal insert errors.
insert into auth.users (id) values ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa');
insert into app_private.tenants (id) values
  ('11111111-1111-4111-8111-111111111111'),
  ('22222222-2222-4222-8222-222222222222');
insert into app_private.memberships (tenant_id, user_id, status) values
  ('11111111-1111-4111-8111-111111111111', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', 'active');
insert into public.projects (tenant_id, id, name) values
  ('11111111-1111-4111-8111-111111111111', '11111111-1111-4111-8111-111111111111', 'own'),
  ('22222222-2222-4222-8222-222222222222', '22222222-2222-4222-8222-222222222222', 'other');

select is(
  (select count(*)::int from pg_policies
   where schemaname = 'public' and (tablename, policyname) in
     (('projects', 'project_read'), ('projects', 'project_insert'),
      ('tasks', 'task_read'), ('tasks', 'task_insert'))),
  4, 'all required policies exist'
);

set local role authenticated;
set local request.jwt.claims =
  '{"sub":"aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa","role":"authenticated"}';

select is((select count(*)::int from public.projects where name = 'own'), 1, 'own project visible');
select is((select count(*)::int from public.projects where name = 'other'), 0, 'other project hidden');

select lives_ok(
  $$insert into public.projects (tenant_id, name) values ('11111111-1111-4111-8111-111111111111', 'own insert')$$,
  'own project insert allowed'
);
select throws_ok(
  $$insert into public.projects (tenant_id, name) values ('22222222-2222-4222-8222-222222222222', 'bad')$$,
  '42501', null, 'cross-tenant project insert denied'
);
select lives_ok(
  $$insert into public.tasks (tenant_id, project_id, title) values ('11111111-1111-4111-8111-111111111111', '11111111-1111-4111-8111-111111111111', 'ok')$$,
  'own task insert allowed'
);
select throws_ok(
  $$insert into public.tasks (tenant_id, project_id, title) values ('22222222-2222-4222-8222-222222222222', '22222222-2222-4222-8222-222222222222', 'bad')$$,
  '42501', null, 'cross-tenant task insert denied'
);
select throws_ok(
  $$insert into public.tasks (tenant_id, project_id, title) values ('11111111-1111-4111-8111-111111111111', '22222222-2222-4222-8222-222222222222', 'bad link')$$,
  '23503', null, 'same-tenant label cannot link to another tenant project'
);

select * from finish();
rollback;
