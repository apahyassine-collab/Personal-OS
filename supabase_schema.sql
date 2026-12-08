-- ============================================================================
-- PERSONAL OS — Multi-User SaaS Database Schema (Supabase PostgreSQL)
-- Run this in the Supabase SQL Editor. Creates all user-owned tables with RLS.
-- ============================================================================

create table if not exists public.profiles (
  id uuid references auth.users on delete cascade not null primary key,
  email text,
  user_name text default 'Student',
  avatar_url text,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create table if not exists public.user_settings (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references auth.users on delete cascade not null unique,
  study_daily_goal_min integer default 180,
  gym_weekly_goal integer default 4,
  timer_auto_in_progress boolean default true,
  timer_sound boolean default true,
  sidebar_collapsed boolean default false,
  journal_pin_hash text,
  journal_lock_on_start boolean default false,
  dismissed_notifications jsonb default '[]'::jsonb,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create table if not exists public.study_subjects (
  id text not null,
  user_id uuid references auth.users on delete cascade not null,
  code text,
  name text not null,
  full_name text,
  color text,
  description text,
  created_at timestamptz default now(),
  updated_at timestamptz default now(),
  primary key (user_id, id)
);

create table if not exists public.study_lessons (
  id text not null,
  user_id uuid references auth.users on delete cascade not null,
  subject_id text not null,
  semester integer default 1,
  category text,
  "order" integer default 0,
  title text not null,
  status text default 'not_started',
  exercises_status text default 'not_started',
  exercises_completed_count integer default 0,
  understanding text default 'not_yet',
  notes text default '',
  created_at timestamptz default now(),
  updated_at timestamptz default now(),
  primary key (user_id, id)
);

create table if not exists public.study_sessions (
  id text not null,
  user_id uuid references auth.users on delete cascade not null,
  lesson_id text not null,
  subject_id text not null,
  started_at bigint not null,
  ended_at bigint not null,
  duration_ms integer not null default 0,
  date_key text not null,
  note text default '',
  created_at timestamptz default now(),
  primary key (user_id, id)
);

create index if not exists idx_study_sessions_user_date on public.study_sessions(user_id, date_key);
create index if not exists idx_study_sessions_user_lesson on public.study_sessions(user_id, lesson_id);

create table if not exists public.study_lesson_timers (
  user_id uuid references auth.users on delete cascade not null,
  lesson_id text not null,
  status text default 'idle',
  accumulated_ms integer default 0,
  started_at bigint,
  session_started_at bigint,
  session_id text,
  updated_at timestamptz default now(),
  primary key (user_id, lesson_id)
);

create table if not exists public.gym_exercises (
  id text not null,
  user_id uuid references auth.users on delete cascade not null,
  name text not null,
  muscle_group text,
  equipment text,
  is_custom boolean default false,
  created_at timestamptz default now(),
  primary key (user_id, id)
);

create table if not exists public.gym_routines (
  id text not null,
  user_id uuid references auth.users on delete cascade not null,
  name text not null,
  notes text default '',
  exercises jsonb default '[]'::jsonb,
  created_at timestamptz default now(),
  updated_at timestamptz default now(),
  primary key (user_id, id)
);

create table if not exists public.gym_workouts (
  id text not null,
  user_id uuid references auth.users on delete cascade not null,
  title text not null,
  date_key text not null,
  duration_min integer default 45,
  notes text default '',
  entries jsonb default '[]'::jsonb,
  created_at bigint default (extract(epoch from now()) * 1000)::bigint,
  updated_at timestamptz default now(),
  primary key (user_id, id)
);

create index if not exists idx_gym_workouts_user_date on public.gym_workouts(user_id, date_key);

create table if not exists public.journal_entries (
  id text not null,
  user_id uuid references auth.users on delete cascade not null,
  title text default '',
  content text default '',
  category text default 'Daily',
  tags text[] default '{}',
  date_key text not null,
  history jsonb default '[]'::jsonb,
  created_at bigint default (extract(epoch from now()) * 1000)::bigint,
  updated_at bigint default (extract(epoch from now()) * 1000)::bigint,
  primary key (user_id, id)
);

create index if not exists idx_journal_entries_user_date on public.journal_entries(user_id, date_key);

create table if not exists public.games_items (
  id text not null,
  user_id uuid references auth.users on delete cascade not null,
  title text not null,
  status text default 'backlog',
  genre text default 'General',
  platform text default 'PC',
  rating numeric default 0,
  playtime_hours numeric default 0,
  cover_url text default '',
  review text default '',
  date_added bigint,
  updated_at bigint default (extract(epoch from now()) * 1000)::bigint,
  primary key (user_id, id)
);

create table if not exists public.user_themes (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references auth.users on delete cascade not null unique,
  active_theme_id text default 'obsidian-graphite',
  custom_css text default '',
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create table if not exists public.custom_themes (
  id text not null,
  user_id uuid references auth.users on delete cascade not null,
  name text not null,
  mode text default 'dark',
  font_id text default 'system-sans',
  tokens jsonb default '{}'::jsonb,
  builtin boolean default false,
  created_at timestamptz default now(),
  updated_at timestamptz default now(),
  primary key (user_id, id)
);

-- ============================================================================
-- ROW LEVEL SECURITY (RLS)
-- Every user-owned table: users can only see/modify their own rows via auth.uid().
-- ============================================================================

alter table public.profiles enable row level security;
alter table public.user_settings enable row level security;
alter table public.study_subjects enable row level security;
alter table public.study_lessons enable row level security;
alter table public.study_sessions enable row level security;
alter table public.study_lesson_timers enable row level security;
alter table public.gym_exercises enable row level security;
alter table public.gym_routines enable row level security;
alter table public.gym_workouts enable row level security;
alter table public.journal_entries enable row level security;
alter table public.games_items enable row level security;
alter table public.user_themes enable row level security;
alter table public.custom_themes enable row level security;

create policy "Users can view their own profile" on public.profiles for select using (auth.uid() = id);
create policy "Users can insert their own profile" on public.profiles for insert with check (auth.uid() = id);
create policy "Users can update their own profile" on public.profiles for update using (auth.uid() = id) with check (auth.uid() = id);

create policy "Users can manage their own settings" on public.user_settings for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "Users can manage their own study subjects" on public.study_subjects for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "Users can manage their own study lessons" on public.study_lessons for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "Users can manage their own study sessions" on public.study_sessions for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "Users can manage their own lesson timers" on public.study_lesson_timers for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "Users can manage their own gym exercises" on public.gym_exercises for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "Users can manage their own gym routines" on public.gym_routines for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "Users can manage their own gym workouts" on public.gym_workouts for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "Users can manage their own journal entries" on public.journal_entries for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "Users can manage their own games items" on public.games_items for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "Users can manage their own themes" on public.user_themes for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "Users can manage their own custom themes" on public.custom_themes for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- Auto-update updated_at helper
create or replace function public.update_updated_at_column()
returns trigger as $$
begin
  new.updated_at = now();
  return new;
end;
$$ language plpgsql;

drop trigger if exists update_profiles_updated_at on public.profiles;
create trigger update_profiles_updated_at before update on public.profiles for each row execute procedure public.update_updated_at_column();

drop trigger if exists update_user_settings_updated_at on public.user_settings;
create trigger update_user_settings_updated_at before update on public.user_settings for each row execute procedure public.update_updated_at_column();

drop trigger if exists update_study_lessons_updated_at on public.study_lessons;
create trigger update_study_lessons_updated_at before update on public.study_lessons for each row execute procedure public.update_updated_at_column();

drop trigger if exists update_study_lesson_timers_updated_at on public.study_lesson_timers;
create trigger update_study_lesson_timers_updated_at before update on public.study_lesson_timers for each row execute procedure public.update_updated_at_column();

drop trigger if exists update_gym_routines_updated_at on public.gym_routines;
create trigger update_gym_routines_updated_at before update on public.gym_routines for each row execute procedure public.update_updated_at_column();

drop trigger if exists update_gym_workouts_updated_at on public.gym_workouts;
create trigger update_gym_workouts_updated_at before update on public.gym_workouts for each row execute procedure public.update_updated_at_column();

drop trigger if exists update_user_themes_updated_at on public.user_themes;
create trigger update_user_themes_updated_at before update on public.user_themes for each row execute procedure public.update_updated_at_column();

drop trigger if exists update_custom_themes_updated_at on public.custom_themes;
create trigger update_custom_themes_updated_at before update on public.custom_themes for each row execute procedure public.update_updated_at_column();
