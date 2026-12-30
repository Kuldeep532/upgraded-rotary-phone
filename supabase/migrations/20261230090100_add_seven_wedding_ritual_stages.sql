alter table public.game_marriages add column if not exists ceremony_step smallint not null default 0 check (ceremony_step between 0 and 7);
