-- Run this in Supabase SQL Editor. It creates the shared data model and row-level security.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  role text not null default 'student' check (role in ('student','instructor','admin')),
  created_at timestamptz not null default now()
);
create table if not exists public.subjects (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  name_ar text,
  code text,
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now()
);
create table if not exists public.lectures (
  id uuid primary key default gen_random_uuid(),
  subject_id uuid not null references public.subjects(id) on delete cascade,
  title text not null,
  title_ar text,
  created_at timestamptz not null default now()
);
create table if not exists public.questions (
  id uuid primary key default gen_random_uuid(),
  lecture_id uuid not null references public.lectures(id) on delete cascade,
  text text not null,
  options jsonb not null check (jsonb_typeof(options)='array' and jsonb_array_length(options)=5),
  correct integer not null check (correct between 0 and 4),
  explanation text,
  created_at timestamptz not null default now()
);
create table if not exists public.attempts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  lecture_id uuid not null references public.lectures(id) on delete cascade,
  score integer not null,
  total integer not null,
  mode text not null check (mode in ('practice','exam')),
  created_at timestamptz not null default now()
);

create or replace function public.is_staff()
returns boolean language sql stable security definer set search_path=public
as $$ select exists(select 1 from public.profiles where id=auth.uid() and role in ('instructor','admin')); $$;

alter table public.profiles enable row level security;
alter table public.subjects enable row level security;
alter table public.lectures enable row level security;
alter table public.questions enable row level security;
alter table public.attempts enable row level security;

create policy "profiles readable by owner or staff" on public.profiles for select using (id=auth.uid() or public.is_staff());
-- Profile role is intentionally not user-editable; admins promote instructors through the SQL editor.
create policy "subjects visible to signed-in users" on public.subjects for select to authenticated using (true);
create policy "staff manage subjects" on public.subjects for all to authenticated using (public.is_staff()) with check (public.is_staff());
create policy "lectures visible to signed-in users" on public.lectures for select to authenticated using (true);
create policy "staff manage lectures" on public.lectures for all to authenticated using (public.is_staff()) with check (public.is_staff());
create policy "questions visible to signed-in users" on public.questions for select to authenticated using (true);
create policy "staff manage questions" on public.questions for all to authenticated using (public.is_staff()) with check (public.is_staff());
create policy "students read own attempts" on public.attempts for select to authenticated using (user_id=auth.uid() or public.is_staff());
create policy "students create own attempts" on public.attempts for insert to authenticated with check (user_id=auth.uid());

-- Create a profile automatically when a user signs up.
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path=public
as $$ begin insert into public.profiles(id,full_name) values(new.id, coalesce(new.raw_user_meta_data->>'full_name','')); return new; end; $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users for each row execute procedure public.handle_new_user();

-- IMPORTANT: promote your first instructor/admin manually from the Supabase SQL editor:
-- update public.profiles set role='admin' where id='YOUR_AUTH_USER_UUID';
