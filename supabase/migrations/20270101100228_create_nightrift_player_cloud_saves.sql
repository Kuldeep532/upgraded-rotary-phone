create table if not exists public.game_player_saves (
  user_id uuid primary key references auth.users(id) on delete cascade,
  save_data jsonb not null,
  saved_unix bigint not null default extract(epoch from now())::bigint,
  updated_at timestamptz not null default now(),
  constraint game_player_saves_payload_object check (jsonb_typeof(save_data) = 'object')
);
alter table public.game_player_saves enable row level security;
revoke all on table public.game_player_saves from anon;
grant select, insert, update on table public.game_player_saves to authenticated;
drop policy if exists "Players can read their own NIGHTRIFT save" on public.game_player_saves;
create policy "Players can read their own NIGHTRIFT save" on public.game_player_saves for select to authenticated using ((select auth.uid()) = user_id);
drop policy if exists "Players can create their own NIGHTRIFT save" on public.game_player_saves;
create policy "Players can create their own NIGHTRIFT save" on public.game_player_saves for insert to authenticated with check ((select auth.uid()) = user_id);
drop policy if exists "Players can update their own NIGHTRIFT save" on public.game_player_saves;
create policy "Players can update their own NIGHTRIFT save" on public.game_player_saves for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create index if not exists game_player_saves_updated_at_idx on public.game_player_saves (updated_at desc);
