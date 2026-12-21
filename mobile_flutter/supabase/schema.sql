-- =============================================================
-- LinguaPlay — Supabase schema
-- Run once in: Supabase Dashboard → SQL Editor → New query → Run
-- =============================================================

-- ---------- Profiles ----------
create table if not exists public.profiles (
  id uuid primary key references auth.users on delete cascade,
  display_name text not null default 'Learner',
  created_at timestamptz not null default now()
);

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, display_name)
  values (new.id, coalesce(nullif(new.raw_user_meta_data->>'display_name', ''), split_part(new.email, '@', 1)))
  on conflict (id) do nothing;
  return new;
end $$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ---------- Videos (shared library) ----------
create table if not exists public.videos (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users on delete cascade,
  lang text not null default 'en',
  source text not null check (source in ('youtube', 'local')),
  youtube_id text,
  local_path text,
  title text not null,
  channel text,
  thumbnail_url text,
  duration_sec int,
  level text,
  cues jsonb not null default '[]'::jsonb,   -- [{ "s": startMs, "e": endMs, "t": "text" }]
  cue_count int not null default 0,
  is_shared boolean not null default true,
  created_at timestamptz not null default now()
);
create index if not exists videos_lang_idx on public.videos (lang, created_at desc);

create table if not exists public.video_progress (
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  video_id uuid not null references public.videos on delete cascade,
  position_ms int not null default 0,
  completed boolean not null default false,
  updated_at timestamptz not null default now(),
  primary key (user_id, video_id)
);

-- ---------- Saved words (personal, SRS) ----------
create table if not exists public.words (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  lang text not null default 'en',
  word text not null,
  lemma text not null,
  ipa text,
  pos text,
  meaning_ar text,
  meaning_en text,
  context text,
  source_type text,          -- 'video' | 'book' | 'manual'
  source_title text,
  ease real not null default 2.5,
  interval_days int not null default 0,
  reps int not null default 0,
  lapses int not null default 0,
  due_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  unique (user_id, lang, lemma)
);
create index if not exists words_due_idx on public.words (user_id, lang, due_at);

-- ---------- AI dictionary cache (shared, saves API calls) ----------
create table if not exists public.dictionary_cache (
  lang text not null,
  key text not null,
  data jsonb not null,
  created_at timestamptz not null default now(),
  primary key (lang, key)
);

-- ---------- Book reading progress (personal) ----------
create table if not exists public.book_progress (
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  book_key text not null,           -- 'gutenberg:1234' | 'local:<hash>'
  lang text not null default 'en',
  title text not null,
  author text,
  cover_url text,
  source_url text,
  paragraph int not null default 0,
  total int not null default 0,
  updated_at timestamptz not null default now(),
  primary key (user_id, book_key)
);

-- ---------- Daily activity (XP / streaks / leaderboard) ----------
create table if not exists public.daily_activity (
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  day date not null,
  xp int not null default 0,
  minutes int not null default 0,
  words_added int not null default 0,
  reviews int not null default 0,
  primary key (user_id, day)
);

create or replace function public.add_activity(
  p_day date, p_xp int default 0, p_minutes int default 0,
  p_words int default 0, p_reviews int default 0)
returns void language sql security definer set search_path = public as $$
  insert into public.daily_activity (user_id, day, xp, minutes, words_added, reviews)
  values (auth.uid(), p_day, p_xp, p_minutes, p_words, p_reviews)
  on conflict (user_id, day) do update set
    xp = daily_activity.xp + excluded.xp,
    minutes = daily_activity.minutes + excluded.minutes,
    words_added = daily_activity.words_added + excluded.words_added,
    reviews = daily_activity.reviews + excluded.reviews;
$$;

create or replace function public.get_leaderboard(p_since date)
returns table (user_id uuid, display_name text, xp bigint)
language sql security definer stable set search_path = public as $$
  select p.id, p.display_name, coalesce(sum(a.xp), 0)::bigint
  from public.profiles p
  left join public.daily_activity a on a.user_id = p.id and a.day >= p_since
  group by p.id, p.display_name
  order by 3 desc;
$$;

grant execute on function public.add_activity(date, int, int, int, int) to authenticated;
grant execute on function public.get_leaderboard(date) to authenticated;

-- =============================================================
-- Row Level Security
-- =============================================================
alter table public.profiles enable row level security;
alter table public.videos enable row level security;
alter table public.video_progress enable row level security;
alter table public.words enable row level security;
alter table public.dictionary_cache enable row level security;
alter table public.book_progress enable row level security;
alter table public.daily_activity enable row level security;

-- profiles: everyone in the group can see names, only you edit yours
drop policy if exists "profiles read" on public.profiles;
create policy "profiles read" on public.profiles for select to authenticated using (true);
drop policy if exists "profiles update own" on public.profiles;
create policy "profiles update own" on public.profiles for update to authenticated
  using (id = auth.uid()) with check (id = auth.uid());

-- videos: shared ones visible to all; local ones only to owner
drop policy if exists "videos read" on public.videos;
create policy "videos read" on public.videos for select to authenticated
  using (is_shared or owner_id = auth.uid());
drop policy if exists "videos insert" on public.videos;
create policy "videos insert" on public.videos for insert to authenticated
  with check (owner_id = auth.uid());
drop policy if exists "videos modify own" on public.videos;
create policy "videos modify own" on public.videos for update to authenticated
  using (owner_id = auth.uid()) with check (owner_id = auth.uid());
drop policy if exists "videos delete own" on public.videos;
create policy "videos delete own" on public.videos for delete to authenticated
  using (owner_id = auth.uid());

-- personal tables: owner only
drop policy if exists "video_progress own" on public.video_progress;
create policy "video_progress own" on public.video_progress for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

drop policy if exists "words own" on public.words;
create policy "words own" on public.words for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

drop policy if exists "book_progress own" on public.book_progress;
create policy "book_progress own" on public.book_progress for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

drop policy if exists "activity read own" on public.daily_activity;
create policy "activity read own" on public.daily_activity for select to authenticated
  using (user_id = auth.uid());

-- dictionary cache: shared read + insert
drop policy if exists "dict read" on public.dictionary_cache;
create policy "dict read" on public.dictionary_cache for select to authenticated using (true);
drop policy if exists "dict insert" on public.dictionary_cache;
create policy "dict insert" on public.dictionary_cache for insert to authenticated with check (true);

-- ---------- Each user's CEFR level ----------
alter table public.profiles add column if not exists cefr_level text;
alter table public.profiles add column if not exists level_score real;          -- 0 (A1 start) … 6 (C2 top)
alter table public.profiles add column if not exists level_updated_at timestamptz;
-- One level per learning language: {"en": {"level":"B2","score":3.4,"at":"..."}, "fr": {...}}
alter table public.profiles add column if not exists levels jsonb not null default '{}'::jsonb;

-- ---------- Shared question bank ----------
-- Questions the AI writes are stored here, so everyone reuses them
-- and the free Gemini quota is spent only once per question.
create table if not exists public.question_bank (
  id uuid primary key default gen_random_uuid(),
  lang text not null default 'en',
  skill text not null check (skill in ('grammar', 'vocabulary', 'reading', 'listening', 'writing', 'speaking')),
  level text not null check (level in ('A1', 'A2', 'B1', 'B2', 'C1', 'C2')),
  style text not null default 'general',
  data jsonb not null,
  created_by uuid default auth.uid() references auth.users on delete set null,
  created_at timestamptz not null default now()
);
create index if not exists question_bank_lookup_idx
  on public.question_bank (lang, skill, level, style);

-- ---------- Test results (placement / weekly / practice) ----------
create table if not exists public.test_results (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  lang text not null default 'en',
  kind text not null check (kind in ('placement', 'weekly', 'practice')),
  skill text,                -- null for full tests
  style text,
  level text,                -- resulting CEFR level
  score real,                -- 0..6 for full tests, 0..1 for practice
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);
create index if not exists test_results_user_idx
  on public.test_results (user_id, lang, kind, created_at desc);

alter table public.question_bank enable row level security;
alter table public.test_results enable row level security;

drop policy if exists "bank read" on public.question_bank;
create policy "bank read" on public.question_bank for select to authenticated using (true);
drop policy if exists "bank insert" on public.question_bank;
create policy "bank insert" on public.question_bank for insert to authenticated
  with check (created_by = auth.uid());

drop policy if exists "results own" on public.test_results;
create policy "results own" on public.test_results for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
