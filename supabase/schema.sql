-- MISSION EARTH initial schema blueprint
-- Review and apply only after configuring Supabase Auth and RLS policies.
-- Points must be issued by trusted server-side functions, never directly by browser clients.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null,
  avatar_url text,
  city text,
  country text,
  role text not null default 'member' check (role in ('member','team_leader','moderator','admin')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.missions (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text not null,
  category text not null check (category in ('cleanliness','prevent_waste','help_others','nature','other')),
  points integer not null check (points between 0 and 500),
  difficulty text not null default 'easy' check (difficulty in ('easy','medium','hard')),
  evidence_required boolean not null default true,
  status text not null default 'draft' check (status in ('draft','active','paused','archived')),
  created_at timestamptz not null default now()
);

create table if not exists public.mission_submissions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  mission_id uuid not null references public.missions(id),
  description text,
  evidence_object_path text,
  status text not null default 'pending' check (status in ('pending','approved','rejected','needs_more_info')),
  reviewer_id uuid references public.profiles(id),
  review_note text,
  submitted_at timestamptz not null default now(),
  reviewed_at timestamptz
);

create table if not exists public.point_transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  points integer not null check (points <> 0),
  transaction_type text not null check (transaction_type in ('mission_award','road_report_award','reward_redemption','admin_adjustment','reversal')),
  reference_id uuid,
  description text not null,
  idempotency_key text unique,
  created_at timestamptz not null default now()
);

create table if not exists public.badges (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  name text not null,
  description text not null,
  icon text
);

create table if not exists public.user_badges (
  user_id uuid not null references public.profiles(id) on delete cascade,
  badge_id uuid not null references public.badges(id),
  awarded_at timestamptz not null default now(),
  primary key (user_id, badge_id)
);

create table if not exists public.teams (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  description text,
  city text,
  created_by uuid references public.profiles(id),
  created_at timestamptz not null default now()
);

create table if not exists public.team_members (
  team_id uuid not null references public.teams(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  role text not null default 'member' check (role in ('member','leader')),
  joined_at timestamptz not null default now(),
  primary key (team_id, user_id)
);

create table if not exists public.road_reports (
  id uuid primary key default gen_random_uuid(),
  category text not null check (category in ('pothole','road_damage','possible_construction','obstruction','missing_barrier','other')),
  description text,
  latitude double precision not null check (latitude between -90 and 90),
  longitude double precision not null check (longitude between -180 and 180),
  severity text not null default 'unverified' check (severity in ('unverified','low','medium','high')),
  status text not null default 'pending' check (status in ('pending','under_review','verified','resolved','duplicate','rejected')),
  created_by uuid references public.profiles(id),
  created_at timestamptz not null default now(),
  resolved_at timestamptz
);

create table if not exists public.road_observations (
  id uuid primary key default gen_random_uuid(),
  road_report_id uuid references public.road_reports(id) on delete set null,
  submitted_by uuid references public.profiles(id) on delete set null,
  source text not null check (source in ('manual','ai_camera','community_confirmation')),
  media_object_path text,
  ai_model_version text,
  ai_confidence numeric check (ai_confidence between 0 and 1),
  observed_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.rewards (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text,
  points_cost integer not null check (points_cost > 0),
  sponsor_name text,
  inventory integer,
  status text not null default 'draft' check (status in ('draft','active','paused','ended')),
  created_at timestamptz not null default now()
);

create table if not exists public.redemptions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  reward_id uuid not null references public.rewards(id),
  points_spent integer not null check (points_spent > 0),
  status text not null default 'pending' check (status in ('pending','approved','fulfilled','rejected','cancelled')),
  created_at timestamptz not null default now()
);

create table if not exists public.moderation_actions (
  id uuid primary key default gen_random_uuid(),
  moderator_id uuid not null references public.profiles(id),
  target_type text not null check (target_type in ('mission_submission','road_report','user','redemption')),
  target_id uuid not null,
  action text not null,
  reason text,
  created_at timestamptz not null default now()
);

create index if not exists mission_submissions_user_idx on public.mission_submissions(user_id, submitted_at desc);
create index if not exists mission_submissions_status_idx on public.mission_submissions(status, submitted_at desc);
create index if not exists road_reports_status_idx on public.road_reports(status, created_at desc);
create index if not exists road_reports_location_idx on public.road_reports(latitude, longitude);
create index if not exists road_observations_report_idx on public.road_observations(road_report_id);
create index if not exists point_transactions_user_idx on public.point_transactions(user_id, created_at desc);

-- SECURITY TODO BEFORE PRODUCTION:
-- 1. Enable RLS on every public table.
-- 2. Add policies: members read public active missions; members read/update only their own profile;
--    members insert their own submissions/reports; members read only their own private evidence.
-- 3. Restrict review, reward inventory and point ledger writes to trusted server-side functions.
-- 4. Do not expose service-role keys in browser code.
-- 5. Store evidence in private buckets and use signed URLs; strip EXIF and blur faces/plates.
-- 6. Add age/guardian-consent flows and data-retention/deletion policies before serving minors.
-- 7. Add spatial deduplication and moderation before any road report is shown as verified.
