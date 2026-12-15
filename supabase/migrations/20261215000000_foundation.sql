-- PACE foundation: shared helpers, profiles, user_settings, categories (+ built-in rows).
-- Conventions (see CLAUDE.md):
--   * id uuid primary key, generated on the device (server default only as a fallback)
--   * created_at / updated_at timestamptz; user-owned tables have deleted_at (soft delete)
--   * RLS on every table; policies compare against (select auth.uid())

create schema if not exists private;
revoke all on schema private from public, anon, authenticated;

-- ---------------------------------------------------------------------------
-- updated_at helper
-- Offline-first sync uses last-write-wins on updated_at, so a client-supplied
-- updated_at is kept. Only when the client did not change it do we stamp now().
-- ---------------------------------------------------------------------------
create or replace function private.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.updated_at is not distinct from old.updated_at then
    new.updated_at := now();
  end if;
  return new;
end;
$$;

-- ---------------------------------------------------------------------------
-- profiles: one row per auth.users row
-- ---------------------------------------------------------------------------
create table public.profiles (
  id                uuid primary key references auth.users (id) on delete cascade,
  name              text not null default '' check (char_length(name) <= 100),
  base_currency     char(3) not null default 'IDR',
  locale            text not null default 'id' check (locale in ('id', 'en')),
  biometric_enabled boolean not null default false,
  plan              text not null default 'free' check (plan in ('free', 'premium')),
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now()
);

alter table public.profiles enable row level security;

create policy profiles_select_own on public.profiles
  for select to authenticated
  using ((select auth.uid()) = id);

create policy profiles_update_own on public.profiles
  for update to authenticated
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);

-- Rows are created by the signup trigger and removed with auth.users,
-- so clients get no insert/delete. `plan` is server-controlled: clients may
-- only update the columns listed here.
revoke insert, update, delete on public.profiles from anon, authenticated;
grant update (name, base_currency, locale, biometric_enabled, updated_at)
  on public.profiles to authenticated;

create trigger profiles_set_updated_at
  before update on public.profiles
  for each row execute function private.set_updated_at();

-- ---------------------------------------------------------------------------
-- user_settings
-- ---------------------------------------------------------------------------
create table public.user_settings (
  id                      uuid primary key default gen_random_uuid(),
  user_id                 uuid not null unique default auth.uid()
                            references public.profiles (id) on delete cascade,
  theme_mode              text not null default 'system'
                            check (theme_mode in ('light', 'dark', 'system')),
  style                   text not null default 'hud'
                            check (style in ('hud', 'bold', 'glossy', 'cozy')),
  color_palette           text not null default 'neon'
                            check (color_palette in ('neon', 'pastel', 'ocean', 'forest', 'graphite', 'sand', 'custom')),
  custom_color_hex        text check (custom_color_hex ~ '^#[0-9A-Fa-f]{6}$'),
  reduce_motion           boolean not null default false,
  sound_effect            boolean not null default true,
  persistent_notification boolean not null default false,
  notification_content    text not null default 'today_spend'
                            check (notification_content in ('today_spend', 'safe_to_spend', 'budget_left')),
  home_layout_json        jsonb,
  created_at              timestamptz not null default now(),
  updated_at              timestamptz not null default now(),
  deleted_at              timestamptz
);

alter table public.user_settings enable row level security;

create policy user_settings_select_own on public.user_settings
  for select to authenticated
  using ((select auth.uid()) = user_id);

create policy user_settings_insert_own on public.user_settings
  for insert to authenticated
  with check ((select auth.uid()) = user_id);

create policy user_settings_update_own on public.user_settings
  for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

-- Soft delete only: no client DELETE.
revoke delete on public.user_settings from anon, authenticated;

create trigger user_settings_set_updated_at
  before update on public.user_settings
  for each row execute function private.set_updated_at();

-- ---------------------------------------------------------------------------
-- categories: user_id null = built-in (read-only for everyone)
-- ---------------------------------------------------------------------------
create table public.categories (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid default auth.uid() references public.profiles (id) on delete cascade,
  parent_id  uuid references public.categories (id) on delete restrict,
  name       text not null check (char_length(name) between 1 and 50),
  kind       text not null check (kind in ('income', 'expense')),
  icon       text,
  color      text check (color ~ '^#[0-9A-Fa-f]{6}$'),
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create index categories_user_id_idx on public.categories (user_id);
create index categories_parent_id_idx on public.categories (parent_id);

alter table public.categories enable row level security;

create policy categories_select_builtin_or_own on public.categories
  for select to authenticated
  using (user_id is null or (select auth.uid()) = user_id);

create policy categories_insert_own on public.categories
  for insert to authenticated
  with check ((select auth.uid()) = user_id);

create policy categories_update_own on public.categories
  for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

revoke delete on public.categories from anon, authenticated;

create trigger categories_set_updated_at
  before update on public.categories
  for each row execute function private.set_updated_at();

-- Built-in categories. Fixed ids so every device refers to the same rows.
insert into public.categories (id, user_id, name, kind, icon, sort_order) values
  ('00000000-0000-4000-8000-000000000101', null, 'Makan & Minum', 'expense', 'restaurant',     1),
  ('00000000-0000-4000-8000-000000000102', null, 'Transport',     'expense', 'directions_bus', 2),
  ('00000000-0000-4000-8000-000000000103', null, 'Hiburan',       'expense', 'movie',          3),
  ('00000000-0000-4000-8000-000000000104', null, 'Belanja',       'expense', 'shopping_bag',   4),
  ('00000000-0000-4000-8000-000000000105', null, 'Tagihan',       'expense', 'receipt_long',   5),
  ('00000000-0000-4000-8000-000000000106', null, 'Kesehatan',     'expense', 'medical_services', 6),
  ('00000000-0000-4000-8000-000000000107', null, 'Pendidikan',    'expense', 'school',         7),
  ('00000000-0000-4000-8000-000000000108', null, 'Lainnya',       'expense', 'more_horiz',     8),
  ('00000000-0000-4000-8000-000000000201', null, 'Gaji',          'income',  'payments',       1),
  ('00000000-0000-4000-8000-000000000202', null, 'Freelance',     'income',  'work',           2),
  ('00000000-0000-4000-8000-000000000203', null, 'Investasi',     'income',  'trending_up',    3),
  ('00000000-0000-4000-8000-000000000204', null, 'Hadiah',        'income',  'redeem',         4),
  ('00000000-0000-4000-8000-000000000205', null, 'Lainnya',       'income',  'more_horiz',     5);

-- ---------------------------------------------------------------------------
-- Signup: create profile + settings for every new auth user
-- ---------------------------------------------------------------------------
create or replace function private.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, name)
  values (new.id, left(coalesce(new.raw_user_meta_data ->> 'name', ''), 100));

  insert into public.user_settings (user_id) values (new.id);
  return new;
end;
$$;

revoke execute on function private.handle_new_user() from public, anon, authenticated;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function private.handle_new_user();
