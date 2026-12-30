create table if not exists public.game_online_presence (
  user_id uuid primary key references auth.users(id) on delete cascade,
  last_seen_at timestamptz not null default now()
);
create index if not exists game_online_presence_last_seen_idx on public.game_online_presence(last_seen_at);
create table if not exists public.game_marriage_proposals (
  id uuid primary key default gen_random_uuid(),
  proposer_id uuid not null references auth.users(id) on delete cascade,
  recipient_id uuid not null references auth.users(id) on delete cascade,
  status text not null default 'pending' check (status in ('pending','accepted','declined','cancelled')),
  created_at timestamptz not null default now(),
  responded_at timestamptz,
  check (proposer_id <> recipient_id)
);
create unique index if not exists game_marriage_one_pending_pair_idx
  on public.game_marriage_proposals(least(proposer_id, recipient_id), greatest(proposer_id, recipient_id))
  where status = 'pending';
create index if not exists game_marriage_proposals_recipient_idx
  on public.game_marriage_proposals(recipient_id, status, created_at desc);
create table if not exists public.game_marriages (
  id uuid primary key default gen_random_uuid(),
  partner_one_id uuid not null references auth.users(id) on delete cascade,
  partner_two_id uuid not null references auth.users(id) on delete cascade,
  status text not null default 'scheduled' check (status in ('scheduled','live','completed','cancelled')),
  ceremony_started_at timestamptz,
  ceremony_completed_at timestamptz,
  created_at timestamptz not null default now(),
  check (partner_one_id <> partner_two_id),
  check (partner_one_id < partner_two_id)
);
create unique index if not exists game_marriage_one_active_per_player_idx
  on public.game_marriages(partner_one_id) where status in ('scheduled','live','completed');
create unique index if not exists game_marriage_one_active_per_player_two_idx
  on public.game_marriages(partner_two_id) where status in ('scheduled','live','completed');
create table if not exists public.game_marriage_invitations (
  id uuid primary key default gen_random_uuid(),
  marriage_id uuid not null references public.game_marriages(id) on delete cascade,
  invitee_id uuid not null references auth.users(id) on delete cascade,
  status text not null default 'invited' check (status in ('invited','viewed','blessed','declined')),
  created_at timestamptz not null default now(),
  unique (marriage_id, invitee_id)
);
create index if not exists game_marriage_invites_player_idx on public.game_marriage_invitations(invitee_id, status);
create table if not exists public.game_marriage_blessings (
  id uuid primary key default gen_random_uuid(),
  marriage_id uuid not null references public.game_marriages(id) on delete cascade,
  sender_id uuid not null references auth.users(id) on delete cascade,
  blessing text not null default 'May your journey together be filled with kindness, respect and happiness.',
  created_at timestamptz not null default now(),
  unique (marriage_id, sender_id)
);
alter table public.game_online_presence enable row level security;
alter table public.game_marriage_proposals enable row level security;
alter table public.game_marriages enable row level security;
alter table public.game_marriage_invitations enable row level security;
alter table public.game_marriage_blessings enable row level security;
revoke all on public.game_online_presence from anon, authenticated;
revoke all on public.game_marriage_proposals from anon, authenticated;
revoke all on public.game_marriages from anon, authenticated;
revoke all on public.game_marriage_invitations from anon, authenticated;
revoke all on public.game_marriage_blessings from anon, authenticated;
