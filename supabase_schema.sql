-- SafeStep Supabase PostgreSQL Schema
-- Includes Auth profiles (user, admin, super_admin),
-- user-scoped history_logs, admin-managed scenarios, and scam_guide_videos.
-- Run this script in your Supabase project's SQL Editor.

-- 0. Clean reset if migrating from the initial anonymous schema
-- (Uncomment the next 3 lines ONLY if you want to drop old tables first)
-- drop table if exists public.scam_guide_videos cascade;
-- drop table if exists public.scenarios cascade;
-- drop table if exists public.history_logs cascade;

-- 1. Users / Profiles table (linked to Supabase Auth)
create table if not exists public.users (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  full_name text,
  role text not null default 'user'
    check (role in ('user', 'admin', 'super_admin')),
  last_active timestamptz not null default now(),
  app_version text,
  platform text,
  created_at timestamptz not null default now()
);

-- If public.users already existed from earlier setup, ensure new columns exist
alter table public.users add column if not exists email text;
alter table public.users add column if not exists full_name text;
alter table public.users add column if not exists role text not null default 'user';

-- Helper function to check admin / super_admin role safely in RLS
create or replace function public.is_admin_user()
returns boolean
language sql
security definer
stable
as $$
  select exists (
    select 1 from public.users
    where id = auth.uid()
      and role in ('admin', 'super_admin')
  );
$$;

-- Helper function to check super_admin role safely in RLS & RPCs
create or replace function public.is_super_admin_user()
returns boolean
language sql
security definer
stable
as $$
  select exists (
    select 1 from public.users
    where id = auth.uid()
      and role = 'super_admin'
  );
$$;

-- Trigger: auto-create profile row when a user signs up (Email or Google OAuth)
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  requested_role text;
  display_name text;
begin
  requested_role := coalesce(new.raw_user_meta_data->>'role', 'user');
  -- Prevent self-registration as admin/super_admin from client metadata
  if requested_role not in ('user') then
    requested_role := 'user';
  end if;

  display_name := coalesce(
    new.raw_user_meta_data->>'full_name',
    new.raw_user_meta_data->>'name',
    split_part(coalesce(new.email, ''), '@', 1)
  );

  insert into public.users (id, email, full_name, role)
  values (new.id, new.email, display_name, requested_role)
  on conflict (id) do update
    set email = excluded.email,
        full_name = coalesce(nullif(excluded.full_name, ''), public.users.full_name);

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- 2. Simulation History Logs (per authenticated user)
create table if not exists public.history_logs (
  user_id uuid not null references public.users(id) on delete cascade,
  id bigint not null,
  date text not null,
  score integer not null,
  total integer not null,
  shields integer not null,
  status text not null,
  results jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now(),
  primary key (user_id, id)
);

create index if not exists idx_history_logs_user_id_desc
  on public.history_logs (user_id, id desc);

-- 3. Admin-Managed & Seeded Scenarios (shared across all users)
create table if not exists public.scenarios (
  user_id uuid references public.users(id) on delete set null,
  id bigint not null,
  is_active boolean not null default true,
  is_default boolean not null default false,
  difficulty text not null default 'easy'
    check (difficulty in ('easy', 'medium', 'hard')),
  type text not null,
  category text not null,
  technique text not null default 'Social Engineering',
  sender text not null,
  timestamp text not null default 'Terkini',
  message text not null,
  is_scam boolean not null default true,
  explanation text not null default '',
  recommended_actions jsonb not null default '[]'::jsonb,
  reply_options jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now(),
  primary key (id)
);

-- Ensure existing deployments allow nullable user_id for seeded scenarios
alter table public.scenarios alter column user_id drop not null;
alter table public.scenarios add column if not exists is_default boolean not null default false;
alter table public.scenarios add column if not exists difficulty text not null default 'easy';

-- If scenarios already had a composite primary key (user_id, id), keep compatible
create index if not exists idx_scenarios_id
  on public.scenarios (id desc);

-- 4. Admin-Managed YouTube Videos for Panduan Penipuan
create table if not exists public.scam_guide_videos (
  guide_title text primary key,
  youtube_video_id text not null,
  youtube_video_title text not null,
  updated_by uuid references public.users(id) on delete set null,
  updated_at timestamptz not null default now()
);

-- 5. Admin-Managed Berita Terkini for Panduan Penipuan
create table if not exists public.scam_guide_news (
  id bigint generated always as identity primary key,
  guide_title text not null,
  title text not null,
  news_date text not null,
  image_url text not null default '',
  article_url text not null,
  created_by uuid references public.users(id) on delete set null,
  created_at timestamptz not null default now()
);

create index if not exists idx_scam_guide_news_guide_created
  on public.scam_guide_news (guide_title, created_at desc, id desc);

-- 5b. Panduan Penipuan Information (Scam Types & Communication Guides)
create table if not exists public.scam_guides (
  id bigint generated always as identity primary key,
  title text unique not null,
  section_type text not null
    check (section_type in ('scam_type', 'communication_guide')),
  sort_order integer not null default 0,
  is_active boolean not null default true,
  icon_key text not null default 'shield_alert',
  theme_color_key text not null default 'muted',
  definition text not null,
  how_it_works jsonb not null default '[]'::jsonb,
  warning_signs jsonb not null default '[]'::jsonb,
  what_to_do jsonb not null default '[]'::jsonb,
  if_already_scammed jsonb not null default '[]'::jsonb,
  reporting_contacts jsonb not null default '[]'::jsonb,
  youtube_video_id text,
  youtube_video_title text,
  example_image_path text,
  example_sender text,
  example_message text,
  example_warning_notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_scam_guides_section_order
  on public.scam_guides (section_type, sort_order asc, id asc);

-- 6. Table Privileges & Row Level Security (RLS)
grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on table public.users to anon, authenticated;
grant select, insert, update, delete on table public.history_logs to anon, authenticated;
grant select, insert, update, delete on table public.scenarios to anon, authenticated;
grant select, insert, update, delete on table public.scam_guide_videos to anon, authenticated;
grant select, insert, update, delete on table public.scam_guide_news to anon, authenticated;
grant select, insert, update, delete on table public.scam_guides to anon, authenticated;

alter table public.users enable row level security;
alter table public.history_logs enable row level security;
alter table public.scenarios enable row level security;
alter table public.scam_guide_videos enable row level security;
alter table public.scam_guide_news enable row level security;
alter table public.scam_guides enable row level security;

-- Drop old open policies if they exist
drop policy if exists "Allow anon full access to users" on public.users;
drop policy if exists "Allow anon full access to history_logs" on public.history_logs;
drop policy if exists "Allow anon full access to custom_scenarios" on public.scenarios;

-- Users policies: users can read/update their own profile; admins can read all
drop policy if exists "Users can view own profile" on public.users;
create policy "Users can view own profile"
  on public.users for select
  to authenticated
  using (auth.uid() = id or public.is_admin_user());

drop policy if exists "Users can update own profile" on public.users;
create policy "Users can update own profile"
  on public.users for update
  to authenticated
  using (auth.uid() = id)
  with check (auth.uid() = id);

drop policy if exists "Users can insert own profile" on public.users;
create policy "Users can insert own profile"
  on public.users for insert
  to authenticated
  with check (auth.uid() = id);

-- History Logs policies: strictly scoped to the logged-in user
drop policy if exists "Users can manage own history_logs" on public.history_logs;
create policy "Users can manage own history_logs"
  on public.history_logs for all
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- Scenarios policies: everyone can read; only admin/super_admin can write
drop policy if exists "Anyone can read scenarios" on public.scenarios;
create policy "Anyone can read scenarios"
  on public.scenarios for select
  to anon, authenticated
  using (true);

drop policy if exists "Admins can insert scenarios" on public.scenarios;
create policy "Admins can insert scenarios"
  on public.scenarios for insert
  to authenticated
  with check (public.is_admin_user());

drop policy if exists "Admins can update scenarios" on public.scenarios;
create policy "Admins can update scenarios"
  on public.scenarios for update
  to authenticated
  using (public.is_admin_user())
  with check (public.is_admin_user());

drop policy if exists "Admins can delete scenarios" on public.scenarios;
create policy "Admins can delete scenarios"
  on public.scenarios for delete
  to authenticated
  using (public.is_admin_user());

-- Scam Guide Videos policies: everyone can read; only admin/super_admin can write
drop policy if exists "Anyone can read scam_guide_videos" on public.scam_guide_videos;
create policy "Anyone can read scam_guide_videos"
  on public.scam_guide_videos for select
  to anon, authenticated
  using (true);

drop policy if exists "Admins can insert scam_guide_videos" on public.scam_guide_videos;
create policy "Admins can insert scam_guide_videos"
  on public.scam_guide_videos for insert
  to authenticated
  with check (public.is_admin_user());

drop policy if exists "Admins can update scam_guide_videos" on public.scam_guide_videos;
create policy "Admins can update scam_guide_videos"
  on public.scam_guide_videos for update
  to authenticated
  using (public.is_admin_user())
  with check (public.is_admin_user());

drop policy if exists "Admins can delete scam_guide_videos" on public.scam_guide_videos;
create policy "Admins can delete scam_guide_videos"
  on public.scam_guide_videos for delete
  to authenticated
  using (public.is_admin_user());

-- Scam Guide News policies: everyone can read; only admin/super_admin can write
drop policy if exists "Anyone can read scam_guide_news" on public.scam_guide_news;
create policy "Anyone can read scam_guide_news"
  on public.scam_guide_news for select
  to anon, authenticated
  using (true);

drop policy if exists "Admins can insert scam_guide_news" on public.scam_guide_news;
create policy "Admins can insert scam_guide_news"
  on public.scam_guide_news for insert
  to authenticated
  with check (public.is_admin_user());

drop policy if exists "Admins can update scam_guide_news" on public.scam_guide_news;
create policy "Admins can update scam_guide_news"
  on public.scam_guide_news for update
  to authenticated
  using (public.is_admin_user())
  with check (public.is_admin_user());

drop policy if exists "Admins can delete scam_guide_news" on public.scam_guide_news;
create policy "Admins can delete scam_guide_news"
  on public.scam_guide_news for delete
  to authenticated
  using (public.is_admin_user());

-- Scam Guides policies: everyone can read; only admin/super_admin can write
drop policy if exists "Anyone can read scam_guides" on public.scam_guides;
create policy "Anyone can read scam_guides"
  on public.scam_guides for select
  to anon, authenticated
  using (true);

drop policy if exists "Admins can insert scam_guides" on public.scam_guides;
create policy "Admins can insert scam_guides"
  on public.scam_guides for insert
  to authenticated
  with check (public.is_admin_user());

drop policy if exists "Admins can update scam_guides" on public.scam_guides;
create policy "Admins can update scam_guides"
  on public.scam_guides for update
  to authenticated
  using (public.is_admin_user())
  with check (public.is_admin_user());

drop policy if exists "Admins can delete scam_guides" on public.scam_guides;
create policy "Admins can delete scam_guides"
  on public.scam_guides for delete
  to authenticated
  using (public.is_admin_user());

-- 7. Super Admin RPC Functions (User & Admin Management)
create or replace function public.super_admin_promote_created_admin(
  target_user_id uuid,
  target_full_name text default null
)
returns void
language plpgsql
security definer
set search_path = public, auth
as $$
begin
  if not public.is_super_admin_user() then
    raise exception 'Akses ditolak: hanya Super Admin dibenarkan.';
  end if;

  update auth.users
  set email_confirmed_at = coalesce(email_confirmed_at, now())
  where id = target_user_id;

  update public.users
  set role = 'admin',
      full_name = coalesce(nullif(trim(target_full_name), ''), full_name)
  where id = target_user_id;
end;
$$;

create or replace function public.super_admin_update_user(
  target_user_id uuid,
  new_full_name text,
  new_role text
)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if not public.is_super_admin_user() then
    raise exception 'Akses ditolak: hanya Super Admin dibenarkan.';
  end if;

  if new_role not in ('user', 'admin', 'super_admin') then
    raise exception 'Peranan tidak sah.';
  end if;

  if target_user_id = auth.uid() and new_role <> 'super_admin' then
    raise exception 'Anda tidak boleh menurunkan peranan akaun anda sendiri.';
  end if;

  update public.users
  set full_name = coalesce(nullif(trim(new_full_name), ''), full_name),
      role = new_role
  where id = target_user_id;
end;
$$;

create or replace function public.super_admin_delete_user(
  target_user_id uuid
)
returns void
language plpgsql
security definer
set search_path = public, auth
as $$
begin
  if not public.is_super_admin_user() then
    raise exception 'Akses ditolak: hanya Super Admin dibenarkan.';
  end if;

  if target_user_id = auth.uid() then
    raise exception 'Anda tidak boleh memadam akaun anda sendiri.';
  end if;

  delete from auth.users where id = target_user_id;
end;
$$;

create or replace function public.delete_own_account()
returns void
language plpgsql
security definer
set search_path = public, auth
as $$
begin
  if auth.uid() is null then
    raise exception 'Pengguna tidak log masuk.';
  end if;

  if public.is_super_admin_user() then
    raise exception 'Akaun Super Admin tidak boleh dipadam sendiri.';
  end if;

  delete from auth.users where id = auth.uid();
end;
$$;

grant execute on function public.is_super_admin_user() to authenticated;
grant execute on function public.super_admin_promote_created_admin(uuid, text) to authenticated;
grant execute on function public.super_admin_update_user(uuid, text, text) to authenticated;
grant execute on function public.super_admin_delete_user(uuid) to authenticated;
grant execute on function public.delete_own_account() to authenticated;

-- 8. User Module Best Scores & Scoreboard (Leaderboard excluding admin & super_admin)
create table if not exists public.user_module_scores (
  user_id uuid not null references public.users(id) on delete cascade,
  module_id text not null,
  best_score integer not null default 0,
  updated_at timestamptz not null default now(),
  primary key (user_id, module_id)
);

create index if not exists idx_user_module_scores_module
  on public.user_module_scores (module_id, best_score desc);

grant select, insert, update, delete on table public.user_module_scores to authenticated;
alter table public.user_module_scores enable row level security;

drop policy if exists "Users can manage own module scores" on public.user_module_scores;
create policy "Users can manage own module scores"
  on public.user_module_scores for all
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- Public/Authenticated Scoreboard RPC: sums best_score across all modules except 'all',
-- and strictly excludes 'admin' and 'super_admin' accounts.
create or replace function public.get_scoreboard(limit_count integer default 50)
returns table (
  rank bigint,
  user_id uuid,
  display_name text,
  total_score integer,
  modules_played integer
)
language sql
security definer
set search_path = public
stable
as $$
  select
    dense_rank() over (order by coalesce(sum(s.best_score), 0) desc) as rank,
    u.id as user_id,
    coalesce(
      nullif(trim(u.full_name), ''),
      nullif(split_part(coalesce(u.email, ''), '@', 1), ''),
      'Pengguna'
    ) as display_name,
    coalesce(sum(s.best_score), 0)::integer as total_score,
    count(s.module_id)::integer as modules_played
  from public.users u
  inner join public.user_module_scores s
    on s.user_id = u.id
   and s.module_id <> 'all'
  where u.role = 'user'
  group by u.id, u.full_name, u.email
  having coalesce(sum(s.best_score), 0) > 0
  order by total_score desc, min(s.updated_at) asc, display_name asc
  limit greatest(coalesce(limit_count, 50), 1);
$$;

grant execute on function public.get_scoreboard(integer) to anon, authenticated;
