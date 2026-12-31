import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "npm:@supabase/supabase-js@2";

const URL = Deno.env.get("SUPABASE_URL") ?? "";
const secrets = JSON.parse(Deno.env.get("SUPABASE_SECRET_KEYS") ?? "{}");
const SERVICE_KEY = secrets["default"] ?? Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";
const KEY = "sb_publishable_7uUT1Hx6rRj7Nv6N9qa7og_-dqxZ4j3";
const admin = createClient(URL, SERVICE_KEY, { auth: { autoRefreshToken: false, persistSession: false } });
const authClient = createClient(URL, KEY, { auth: { autoRefreshToken: false, persistSession: false } });
const cors = { "Access-Control-Allow-Origin": "*", "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type", "Access-Control-Allow-Methods": "POST, OPTIONS" };
const reply = (data: unknown, status = 200) => new Response(JSON.stringify(data), { status, headers: { ...cors, "Content-Type": "application/json" } });
const clean = (v: unknown, max = 60) => typeof v === "string" ? v.trim().slice(0, max) : "";
const internalEmail = (u: string) => `${u.toLowerCase()}@accounts.jungle-survival.invalid`;
const usernameOK = (u: string) => /^[A-Za-z0-9]{3,20}$/.test(u);
const passwordOK = (p: unknown): p is string => typeof p === "string" && p.length >= 8 && p.length <= 72;

async function signedIn(req: Request) {
  const token = req.headers.get("authorization")?.replace(/^Bearer\s+/i, "") ?? "";
  if (!token) return null;
  const { data, error } = await admin.auth.getUser(token);
  return error || !data.user ? null : data.user;
}
const MAX_ACTIVE_TEAMS = 4;

async function activeTeamCount() {
  const { count, error } = await admin.from("game_teams")
    .select("id", { count: "exact", head: true })
    .in("status", ["lobby", "started"]);
  if (error) throw error;
  return count ?? 0;
}

async function currentTeam(userId: string) {
  const { data: memberships, error } = await admin.from("game_team_members").select("team_id,member_state").eq("user_id", userId).limit(10);
  if (error) throw error;
  for (const membership of memberships ?? []) {
    const { data: team, error: teamError } = await admin.from("game_teams").select("*").eq("id", membership.team_id).in("status", ["lobby", "started"]).maybeSingle();
    if (teamError) throw teamError;
    if (team) return team;
  }
  return null;
}
async function requirePlayer(req: Request) {
  const user = await signedIn(req);
  if (!user) return { error: reply({ error: "SIGN_IN_REQUIRED" }, 401) };
  if (user.app_metadata?.account_disabled === true) {
    return { error: reply({ error: "ACCOUNT_DISABLED" }, 403) };
  }
  const { data: profile, error } = await admin.from("game_profiles").select("user_id,username,profile_kind,badge_label,character_id").eq("user_id", user.id).maybeSingle();
  if (error || !profile) return { error: reply({ error: "PLAYER_PROFILE_NOT_FOUND" }, 403) };
  return { user, profile };
}
async function handle(req: Request, body: Record<string, unknown>) {
  const action = clean(body.action, 32);
  if (action === "admin_create") {
    const actor = await signedIn(req);
    if (!actor || !((actor.app_metadata ?? {}).role === "admin" || (actor.app_metadata ?? {}).is_admin === true)) return reply({ error: "ADMIN_ACCESS_REQUIRED" }, 403);
    const username = clean(body.username, 20);
    const password = body.password;
    const gender = clean(body.gender, 8);
    const fullName = clean(body.full_name, 60);
    if (!usernameOK(username) || !passwordOK(password) || !["male", "female"].includes(gender)) return reply({ error: "ACCOUNT_DETAILS_INVALID" }, 400);
    const { data: existing, error: existingError } = await admin.from("game_profiles").select("user_id").ilike("username", username).maybeSingle();
    if (existingError) throw existingError;
    if (existing) return reply({ error: "USERNAME_TAKEN" }, 409);
    const { data: reserved, error: reservedError } = await admin.from("reserved_special_profiles").select("username,gender,character_id,badge_label,claimed_by").ilike("username", username).maybeSingle();
    if (reservedError) throw reservedError;
    if (reserved?.claimed_by) return reply({ error: "SPECIAL_PROFILE_ALREADY_ASSIGNED" }, 409);
    const isSpecial = !!reserved;
    const characterId = isSpecial ? String(reserved.character_id) : (clean(body.character_id, 32) || (gender === "female" ? "aarohi" : "arjun"));
    const animal = username.toLowerCase() === "kavya" ? "aira" : username.toLowerCase() === "kavyanshu" ? "kavyanshu_german_shepherd" : "";
    const { data: created, error: createError } = await admin.auth.admin.createUser({
      email: internalEmail(username), password, email_confirm: true,
      user_metadata: { username, full_name: fullName },
      app_metadata: { role: "player" },
    });
    if (createError || !created.user) return reply({ error: "ACCOUNT_COULD_NOT_BE_CREATED" }, 409);
    const id = created.user.id;
    const { error: profileError } = await admin.from("game_profiles").insert({
      user_id: id, username, gender: isSpecial ? reserved.gender : gender, character_id: characterId,
      profile_kind: isSpecial ? "special" : "player", badge_label: isSpecial ? reserved.badge_label : "Player",
      animal_companion: animal, companion_name: animal === "aira" ? "Aira" : animal ? "Kavyanshu's German Shepherd" : "",
    });
    if (profileError) {
      await admin.auth.admin.deleteUser(id);
      if (profileError.code === "23505") return reply({ error: "USERNAME_TAKEN" }, 409);
      throw profileError;
    }
    const { error: privateError } = await admin.from("game_profile_private").insert({ user_id: id, full_name: fullName || null });
    if (privateError) {
      await admin.from("game_profiles").delete().eq("user_id", id);
      await admin.auth.admin.deleteUser(id);
      throw privateError;
    }
    if (reserved) await admin.from("reserved_special_profiles").update({ claimed_by: id, password_hash: null, password_salt: null }).eq("username", reserved.username).is("claimed_by", null);
    return reply({ success: true, username, character_id: characterId, animal_companion: animal, message: "Account created. Share its username and temporary password privately with the player." });
  }

  const auth = await requirePlayer(req);
  if (auth.error) return auth.error;
  const user = auth.user!;
  const profile = auth.profile!;
  if (profile.profile_kind === "guest") return reply({ error: "ONLINE_ACCOUNT_REQUIRED" }, 403);

  if (action === "presence_ping") {
    const { error } = await admin.from("game_online_presence").upsert({
      user_id: user.id,
      last_seen_at: new Date().toISOString(),
    }, { onConflict: "user_id" });
    if (error) throw error;
    return reply({ success: true });
  }
  if (action === "following_online_players") {
    const { data: links, error: linksError } = await admin.from("game_player_connections")
      .select("followed_id").eq("follower_id", user.id).limit(100);
    if (linksError) throw linksError;
    const followedIds = [...new Set((links ?? []).map((row: { followed_id: string }) => row.followed_id))];
    if (!followedIds.length) return reply({ players: [] });
    const cutoff = new Date(Date.now() - 90_000).toISOString();
    const { data: presence, error: presenceError } = await admin.from("game_online_presence")
      .select("user_id").in("user_id", followedIds).gte("last_seen_at", cutoff).limit(100);
    if (presenceError) throw presenceError;
    const onlineIds = [...new Set((presence ?? []).map((row: { user_id: string }) => row.user_id))];
    if (!onlineIds.length) return reply({ players: [] });
    const { data: players, error: playersError } = await admin.from("game_profiles")
      .select("username,character_id,badge_label,profile_kind").in("user_id", onlineIds)
      .neq("profile_kind", "guest").limit(100);
    if (playersError) throw playersError;
    return reply({ players: (players ?? []).map((player) => ({ ...player, online: true })) });
  }
  if (action === "following_players") {
    const { data: links, error: linksError } = await admin.from("game_player_connections")
      .select("followed_id").eq("follower_id", user.id).limit(100);
    if (linksError) throw linksError;
    const followedIds = [...new Set((links ?? []).map((row: { followed_id: string }) => row.followed_id))];
    if (!followedIds.length) return reply({ players: [] });
    const { data: players, error: playersError } = await admin.from("game_profiles")
      .select("username,character_id,badge_label,profile_kind").in("user_id", followedIds)
      .neq("profile_kind", "guest").limit(100);
    if (playersError) throw playersError;
    return reply({ players: players ?? [] });
  }
  if (action === "search_players") {
    const term = clean(body.query, 24);
    if (term.length < 2) return reply({ players: [] });
    const { data, error } = await admin.from("game_profiles").select("username,character_id,badge_label,profile_kind").neq("profile_kind", "guest").ilike("username", `%${term}%`).neq("user_id", user.id).limit(10);
    if (error) throw error;
    return reply({ players: data ?? [] });
  }
  if (action === "create_team") {
    const existing = await currentTeam(user.id);
    if (existing) return reply({ error: "ALREADY_IN_TEAM" }, 409);
    const activeTeams = await activeTeamCount();
    if (activeTeams >= MAX_ACTIVE_TEAMS) {
      return reply({ error: "TEAM_CAPACITY_REACHED", message: "All four online team rooms are currently in use. Please try again when a team finishes." }, 409);
    }
    const { data: team, error } = await admin.from("game_teams").insert({ leader_id: user.id }).select("*").single();
    if (error) throw error;
    const { error: memberError } = await admin.from("game_team_members").insert({ team_id: team.id, user_id: user.id, member_state: "accepted" });
    if (memberError) throw memberError;
    return reply({ team_id: team.id, status: "lobby" });
  }
  if (action === "invite") {
    const team = await currentTeam(user.id);
    if (!team || team.status !== "lobby") return reply({ error: "NO_ACTIVE_TEAM" }, 404);
    const username = clean(body.username, 20);
    const { data: target, error } = await admin.from("game_profiles").select("user_id,username,profile_kind").ilike("username", username).maybeSingle();
    if (error) throw error;
    if (!target) return reply({ error: "PLAYER_NOT_FOUND" }, 404);
    if (target.profile_kind === "guest") return reply({ error: "ONLINE_ACCOUNT_REQUIRED" }, 403);
    if (target.user_id === user.id) return reply({ error: "CANNOT_INVITE_SELF" }, 400);
    const { data: link, error: linkError } = await admin.from("game_player_connections").select("id")
      .or("and(follower_id.eq." + user.id + ",followed_id.eq." + target.user_id + "),and(follower_id.eq." + target.user_id + ",followed_id.eq." + user.id + ")").limit(1);
    if (linkError) throw linkError;
    if (!(link ?? []).length) return reply({ error: "CONNECTION_REQUIRED" }, 403);
    const { data: inviterMembership, error: inviterMembershipError } = await admin.from("game_team_members").select("member_state").eq("team_id", team.id).eq("user_id", user.id).maybeSingle();
    if (inviterMembershipError) throw inviterMembershipError;
    if (!inviterMembership || !["accepted", "ready"].includes(String(inviterMembership.member_state))) return reply({ error: "TEAM_MEMBERSHIP_REQUIRED" }, 403);
    const { count, error: countError } = await admin.from("game_team_members").select("*", { count: "exact", head: true }).eq("team_id", team.id);
    if (countError) throw countError;
    if ((count ?? 0) >= 4) return reply({ error: "TEAM_FULL" }, 409);
    const otherTeam = await currentTeam(target.user_id);
    if (otherTeam) return reply({ error: "PLAYER_ALREADY_IN_TEAM" }, 409);
    const { data: invite, error: inviteError } = await admin.from("game_team_invitations").insert({ team_id: team.id, inviter_id: user.id, invitee_id: target.user_id }).select("id").single();
    if (inviteError) {
      if (inviteError.code === "23505") return reply({ error: "INVITATION_ALREADY_SENT" }, 409);
      throw inviteError;
    }
    return reply({ success: true, invitation_id: invite.id, username: target.username });
  }
  if (action === "respond_invite") {
    const inviteId = clean(body.invitation_id, 64);
    const accept = body.accept === true;
    const { data: invite, error } = await admin.from("game_team_invitations").select("*").eq("id", inviteId).eq("invitee_id", user.id).eq("status", "pending").maybeSingle();
    if (error) throw error;
    if (!invite) return reply({ error: "INVITATION_NOT_AVAILABLE" }, 404);
    if (accept) {
      const otherTeam = await currentTeam(user.id);
      if (otherTeam) return reply({ error: "ALREADY_IN_TEAM" }, 409);
      const { count } = await admin.from("game_team_members").select("*", { count: "exact", head: true }).eq("team_id", invite.team_id);
      if ((count ?? 0) >= 4) return reply({ error: "TEAM_FULL" }, 409);
      const { error: addError } = await admin.from("game_team_members").insert({ team_id: invite.team_id, user_id: user.id, member_state: "accepted" });
      if (addError) throw addError;
    }
    const { error: updateError } = await admin.from("game_team_invitations").update({ status: accept ? "accepted" : "declined", responded_at: new Date().toISOString() }).eq("id", invite.id);
    if (updateError) throw updateError;
    return reply({ success: true, accepted: accept });
  }
  if (action === "ready") {
    const team = await currentTeam(user.id);
    if (!team || team.status !== "lobby") return reply({ error: "NO_ACTIVE_TEAM" }, 404);
    const state = body.ready === true ? "ready" : "accepted";
    const { error } = await admin.from("game_team_members").update({ member_state: state }).eq("team_id", team.id).eq("user_id", user.id);
    if (error) throw error;
    return reply({ success: true, ready: state === "ready" });
  }
  if (action === "leave_team") {
    const team = await currentTeam(user.id);
    if (!team) return reply({ success: true, left: true });
    if (team.leader_id === user.id) {
      const { error } = await admin.from("game_teams").update({ status: "cancelled" }).eq("id", team.id);
      if (error) throw error;
    } else {
      const { error } = await admin.from("game_team_members").delete().eq("team_id", team.id).eq("user_id", user.id);
      if (error) throw error;
    }
    return reply({ success: true, left: true });
  }
  if (action === "finish") {
    const { data: memberships, error: membershipError } = await admin.from("game_team_members")
      .select("team_id,joined_at").eq("user_id", user.id)
      .in("member_state", ["accepted", "ready"])
      .order("joined_at", { ascending: false }).limit(10);
    if (membershipError) throw membershipError;
    let team = null;
    for (const membership of memberships ?? []) {
      const { data: candidate, error: teamError } = await admin.from("game_teams")
        .select("id,status,started_at,mission_seed").eq("id", membership.team_id)
        .eq("status", "started").maybeSingle();
      if (teamError) throw teamError;
      if (candidate) { team = candidate; break; }
    }
    if (!team) return reply({ error: "NO_ACTIVE_TEAM" }, 404);
    const completed = body.completed === true;
    if (completed) {
      const submittedSeed = Number(body.mission_seed ?? 0);
      if (!Number.isSafeInteger(submittedSeed) || submittedSeed <= 0 || submittedSeed !== Number(team.mission_seed)) {
        return reply({ error: "MISSION_SESSION_MISMATCH" }, 403);
      }
      const startedAt = team.started_at ? Date.parse(String(team.started_at)) : NaN;
      if (!Number.isFinite(startedAt) || Date.now() - startedAt < 90000) {
        return reply({ error: "MISSION_COMPLETION_TOO_EARLY" }, 409);
      }
      const { data: member, error: memberReadError } = await admin.from("game_team_members")
        .select("completed_at,member_state").eq("team_id", team.id).eq("user_id", user.id).maybeSingle();
      if (memberReadError) throw memberReadError;
      if (!member || !["accepted", "ready"].includes(String(member.member_state))) {
        return reply({ error: "TEAM_MEMBERSHIP_REQUIRED" }, 403);
      }
      if (member.completed_at) return reply({ error: "MISSION_ALREADY_RECORDED" }, 409);
      const { error: memberFinishError } = await admin.from("game_team_members")
        .update({ completed_at: new Date().toISOString() })
        .eq("team_id", team.id).eq("user_id", user.id).is("completed_at", null);
      if (memberFinishError) throw memberFinishError;
      const { data: teamMembers, error: teamMembersError } = await admin.from("game_team_members")
        .select("completed_at,member_state").eq("team_id", team.id)
        .in("member_state", ["accepted", "ready"]);
      if (teamMembersError) throw teamMembersError;
      const everyoneCompleted = (teamMembers ?? []).length >= 2 &&
        (teamMembers ?? []).every((item) => item.completed_at !== null);
      if (everyoneCompleted) {
        const { error: finishError } = await admin.from("game_teams")
          .update({ status: "finished" }).eq("id", team.id).eq("status", "started");
        if (finishError) throw finishError;
      }
      return reply({
        success: true,
        completed: true,
        team_id: team.id,
        status: everyoneCompleted ? "finished" : "started",
        awaiting_teammates: !everyoneCompleted
      });
    }
    const { error: cancelError } = await admin.from("game_teams")
      .update({ status: "cancelled" }).eq("id", team.id).eq("status", "started");
    if (cancelError) throw cancelError;
    return reply({ success: true, completed: false, team_id: team.id, status: "cancelled" });
  }
  if (action === "start") {
    const team = await currentTeam(user.id);
    if (!team || team.leader_id !== user.id || team.status !== "lobby") return reply({ error: "TEAM_LEADER_REQUIRED" }, 403);
    const { data: members, error } = await admin.from("game_team_members").select("member_state").eq("team_id", team.id);
    if (error) throw error;
    if ((members ?? []).length < 2) return reply({ error: "NEED_MORE_PLAYERS" }, 409);
    if ((members ?? []).some((m) => m.member_state !== "ready")) return reply({ error: "TEAM_NOT_READY" }, 409);
    const seed = crypto.getRandomValues(new Uint32Array(1))[0] % 2147483647;
    const { error: updateError } = await admin.from("game_teams").update({ status: "started", mission_seed: seed, started_at: new Date().toISOString() }).eq("id", team.id);
    if (updateError) throw updateError;
    return reply({ success: true, mission_seed: seed, team_id: team.id });
  }
  if (action === "status") {
    const team = await currentTeam(user.id);
    const { data: invites, error: inviteError } = await admin.from("game_team_invitations").select("id,team_id,inviter_id,created_at").eq("invitee_id", user.id).eq("status", "pending").order("created_at", { ascending: false }).limit(10);
    if (inviteError) throw inviteError;
    const inviteRows = [];
    for (const inv of invites ?? []) {
      const [{ data: inviter }, { data: teamInfo }] = await Promise.all([
        admin.from("game_profiles").select("username").eq("user_id", inv.inviter_id).maybeSingle(),
        admin.from("game_teams").select("status").eq("id", inv.team_id).maybeSingle(),
      ]);
      if (teamInfo?.status === "lobby") inviteRows.push({ ...inv, inviter_username: inviter?.username ?? "Player" });
    }
    if (!team) return reply({ team: null, invitations: inviteRows, active_teams: await activeTeamCount(), max_active_teams: MAX_ACTIVE_TEAMS });
    const { data: members, error: memberError } = await admin.from("game_team_members").select("user_id,member_state").eq("team_id", team.id);
    if (memberError) throw memberError;
    const memberRows = [];
    for (const member of members ?? []) {
      const { data: p } = await admin.from("game_profiles").select("username,character_id,animal_companion,companion_name,profile_kind").eq("user_id", member.user_id).maybeSingle();
      if (p?.profile_kind !== "guest") memberRows.push({ ...member, username: p?.username ?? "Player", character_id: p?.character_id ?? "arjun", animal_companion: p?.animal_companion ?? "", companion_name: p?.companion_name ?? "" });
    }
    const myMember = (members ?? []).find((m) => m.user_id === user.id);
    const allReady = (members ?? []).length >= 2 && (members ?? []).every((m) => m.member_state === "ready");
    return reply({
      team: {
        id: team.id, leader_id: team.leader_id, status: team.status, mission_seed: team.mission_seed,
        members: memberRows, is_leader: team.leader_id === user.id,
        my_state: myMember?.member_state ?? "accepted", all_ready: allReady,
      },
      invitations: inviteRows,
      active_teams: await activeTeamCount(),
      max_active_teams: MAX_ACTIVE_TEAMS,
    });
  }
  return reply({ error: "ACTION_NOT_SUPPORTED" }, 400);
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return reply({ error: "METHOD_NOT_ALLOWED" }, 405);
  if (!URL || !SERVICE_KEY) return reply({ error: "SERVICE_NOT_READY" }, 503);
  try {
    const body = await req.json().catch(() => ({})) as Record<string, unknown>;
    return await handle(req, body);
  } catch (error) {
    console.error("jungle-team", error);
    return reply({ error: "TEAM_SERVICE_UNAVAILABLE" }, 500);
  }
});
