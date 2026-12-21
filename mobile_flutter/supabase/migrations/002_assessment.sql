-- =============================================================
-- LinguaPlay — levels, placement/weekly tests, shared question bank
-- Run once in: Supabase Dashboard → SQL Editor → New query → Run
-- (safe to run more than once)
-- =============================================================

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
