-- Short-lived online presence for optional player discovery.
-- This table stores no phone number, contact data, device identifier or location.
create table if not exists public.game_player_presence (
  user_id uuid primary key references auth.users(id) on delete cascade,
  last_seen timestamptz not null default now()
);

create index if not exists game_player_presence_last_seen_idx
  on public.game_player_presence (last_seen desc);

alter table public.game_player_presence enable row level security;
revoke all on table public.game_player_presence from anon, authenticated;
grant all on table public.game_player_presence to service_role;
