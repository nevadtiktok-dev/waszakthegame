-- Ranking gwiazdek. Uruchom RAZ w Supabase: SQL Editor -> New query -> wklej -> Run.
create table if not exists public.leaderboard (
  user_id uuid primary key references auth.users(id) on delete cascade,
  nick text not null,
  gold int not null default 0 check (gold between 0 and 50),
  ruby int not null default 0 check (ruby between 0 and 50),
  updated_at timestamptz not null default now()
);

alter table public.leaderboard enable row level security;

drop policy if exists "ranking: kazdy moze czytac" on public.leaderboard;
create policy "ranking: kazdy moze czytac" on public.leaderboard for select using (true);

drop policy if exists "ranking: wstawiam tylko swoj wiersz" on public.leaderboard;
create policy "ranking: wstawiam tylko swoj wiersz" on public.leaderboard for insert to authenticated with check (auth.uid() = user_id);

drop policy if exists "ranking: zmieniam tylko swoj wiersz" on public.leaderboard;
create policy "ranking: zmieniam tylko swoj wiersz" on public.leaderboard for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);

grant select on public.leaderboard to anon, authenticated;
grant insert, update on public.leaderboard to authenticated;
