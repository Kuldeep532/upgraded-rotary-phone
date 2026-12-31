-- Keep the small online service bounded even when several players create rooms at once.
create or replace function public.create_jungle_team_with_limit(p_leader_id uuid)
returns table(team_id uuid, team_status text)
language plpgsql
security definer
set search_path = public
as $$
declare
  active_count integer;
  created_team_id uuid;
  created_status text;
begin
  perform pg_advisory_xact_lock(hashtext('jungle_survivor_active_team_rooms'));

  select count(*) into active_count
  from public.game_teams
  where status in ('lobby', 'started');

  if active_count >= 4 then
    raise exception 'TEAM_CAPACITY_REACHED';
  end if;

  insert into public.game_teams (leader_id)
  values (p_leader_id)
  returning id, status into created_team_id, created_status;

  insert into public.game_team_members (team_id, user_id, member_state)
  values (created_team_id, p_leader_id, 'accepted');

  return query select created_team_id, created_status;
end;
$$;

revoke all on function public.create_jungle_team_with_limit(uuid) from public, anon, authenticated;
grant execute on function public.create_jungle_team_with_limit(uuid) to service_role;
