-- RLS tests for the foundation tables. Run with: supabase test db
begin;
create extension if not exists pgtap with schema extensions;

select plan(20);

-- Two users; the signup trigger creates their profile + settings.
insert into auth.users (id, email, raw_user_meta_data) values
  ('11111111-1111-4111-8111-111111111111', 'a@example.test', '{"name":"Ana"}'),
  ('22222222-2222-4222-8222-222222222222', 'b@example.test', '{"name":"Budi"}');

select is((select name from public.profiles where id = '11111111-1111-4111-8111-111111111111'),
  'Ana', 'signup trigger creates profile with name');
select is((select count(*)::int from public.user_settings), 2,
  'signup trigger creates user_settings');
select is((select count(*)::int from public.categories where user_id is null), 13,
  'built-in categories exist');

-- User B owns one private category.
insert into public.categories (id, user_id, name, kind)
values ('33333333-3333-4333-8333-333333333333', '22222222-2222-4222-8222-222222222222', 'Kopi', 'expense');

-- ---- act as user A -------------------------------------------------------
set local role authenticated;
select set_config('request.jwt.claims',
  '{"sub":"11111111-1111-4111-8111-111111111111","role":"authenticated"}', true);

select is((select count(*)::int from public.profiles), 1, 'A sees only own profile');
select is((select count(*)::int from public.user_settings), 1, 'A sees only own settings');
select is((select count(*)::int from public.categories), 13, 'A sees built-ins, not B''s category');

select lives_ok(
  $$ update public.profiles set name = 'Ana B' where id = '11111111-1111-4111-8111-111111111111' $$,
  'A can rename own profile');
select is((select name from public.profiles), 'Ana B', 'rename applied');

select throws_ok(
  $$ update public.profiles set plan = 'premium' where id = '11111111-1111-4111-8111-111111111111' $$,
  '42501', null, 'A cannot change own plan');

select throws_ok(
  $$ insert into public.profiles (id) values (gen_random_uuid()) $$,
  '42501', null, 'A cannot insert profiles');

update public.profiles set name = 'hacked' where id = '22222222-2222-4222-8222-222222222222';
update public.user_settings set theme_mode = 'light' where user_id = '22222222-2222-4222-8222-222222222222';
update public.categories set name = 'hacked' where id = '33333333-3333-4333-8333-333333333333';
update public.categories set name = 'hacked' where id = '00000000-0000-4000-8000-000000000101';

select lives_ok(
  $$ insert into public.categories (name, kind) values ('Jajan', 'expense') $$,
  'A can create own category (user_id defaults to auth.uid())');

select throws_ok(
  $$ insert into public.categories (user_id, name, kind)
     values ('22222222-2222-4222-8222-222222222222', 'Spoof', 'expense') $$,
  '42501', null, 'A cannot create a category for B');

select throws_ok(
  $$ insert into public.categories (user_id, name, kind) values (null, 'Fake builtin', 'expense') $$,
  '42501', null, 'A cannot create a built-in category');

select throws_ok(
  $$ delete from public.categories where user_id = '11111111-1111-4111-8111-111111111111' $$,
  '42501', null, 'clients cannot hard-delete categories');

select throws_ok(
  $$ insert into public.user_settings (user_id) values ('22222222-2222-4222-8222-222222222222') $$,
  '42501', null, 'A cannot create settings for B');

-- ---- act as anon ---------------------------------------------------------
reset role;
set local role anon;
select set_config('request.jwt.claims', '{"role":"anon"}', true);
select is((select count(*)::int from public.profiles), 0, 'anon sees no profiles');
select is((select count(*)::int from public.categories), 0, 'anon sees no categories');

-- ---- verify B's data untouched (as superuser) ----------------------------
reset role;
select is((select name from public.profiles where id = '22222222-2222-4222-8222-222222222222'),
  'Budi', 'B profile unchanged by A');
select is((select theme_mode from public.user_settings where user_id = '22222222-2222-4222-8222-222222222222'),
  'system', 'B settings unchanged by A');
select ok(
  (select bool_and(name <> 'hacked') from public.categories),
  'neither B''s category nor built-ins were changed by A');

select * from finish();
rollback;
