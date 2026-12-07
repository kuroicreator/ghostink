-- GhostInk shared series storage with publisher-only writes.
-- Run this in the Supabase SQL Editor for your project.

create table if not exists public.publisher_allowlist (
  user_id uuid primary key references auth.users(id) on delete cascade,
  added_at timestamptz not null default now()
);

create table if not exists public.series (
  id text primary key,
  owner_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  author text not null,
  genre text not null,
  synopsis text not null,
  chapters jsonb not null default '[]'::jsonb,
  likes integer not null default 0,
  views integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.publisher_allowlist enable row level security;
alter table public.series enable row level security;

-- The allowlist is managed only by the project owner through the Supabase dashboard/SQL editor.
revoke all on public.publisher_allowlist from anon, authenticated;

-- RLS policies use this function to check publisher membership without exposing the allowlist.
create or replace function public.is_ghostink_publisher()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.publisher_allowlist
    where user_id = (select auth.uid())
  );
$$;

revoke all on function public.is_ghostink_publisher() from public;
grant execute on function public.is_ghostink_publisher() to authenticated;

-- Anyone may read published series. Only allowlisted accounts may create, edit, or remove them.
drop policy if exists "Series are publicly readable" on public.series;
create policy "Series are publicly readable"
  on public.series for select
  to anon, authenticated
  using (true);

drop policy if exists "Publishers may insert their own series" on public.series;
create policy "Publishers may insert their own series"
  on public.series for insert
  to authenticated
  with check ((select auth.uid()) = owner_id and (select public.is_ghostink_publisher()));

drop policy if exists "Publishers may update their own series" on public.series;
create policy "Publishers may update their own series"
  on public.series for update
  to authenticated
  using ((select auth.uid()) = owner_id and (select public.is_ghostink_publisher()))
  with check ((select auth.uid()) = owner_id and (select public.is_ghostink_publisher()));

drop policy if exists "Publishers may delete their own series" on public.series;
create policy "Publishers may delete their own series"
  on public.series for delete
  to authenticated
  using ((select auth.uid()) = owner_id and (select public.is_ghostink_publisher()));

grant select on public.series to anon, authenticated;
grant insert, update, delete on public.series to authenticated;
