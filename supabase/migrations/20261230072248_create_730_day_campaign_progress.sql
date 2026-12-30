create table if not exists public.game_campaign_progress (
  user_id uuid primary key references auth.users(id) on delete cascade,
  campaign_started_at timestamptz not null default now(),
  completed_missions integer not null default 0 check (completed_missions >= 0 and completed_missions <= 10000),
  active_mission integer not null default 0 check (active_mission >= 0 and active_mission <= 10000),
  active_mission_started_at timestamptz,
  updated_at timestamptz not null default now()
);
alter table public.game_campaign_progress enable row level security;
revoke all on public.game_campaign_progress from anon, authenticated;
comment on table public.game_campaign_progress is 'Server-authoritative 730-day release and completion progress for the Niharika Earth 10,000 mission campaign.';
