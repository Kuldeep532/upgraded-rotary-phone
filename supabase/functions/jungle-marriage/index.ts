import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "npm:@supabase/supabase-js@2";

const URL = Deno.env.get("SUPABASE_URL") ?? "";
const secrets = JSON.parse(Deno.env.get("SUPABASE_SECRET_KEYS") ?? "{}");
const SERVICE_KEY = secrets["default"] ?? Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";
const KEY = "sb_publishable_7uUT1Hx6rRj7Nv6N9qa7og_-dqxZ4j3";
const admin = createClient(URL, SERVICE_KEY, { auth: { autoRefreshToken: false, persistSession: false } });
const cors = { "Access-Control-Allow-Origin": "*", "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type", "Access-Control-Allow-Methods": "POST, OPTIONS" };
const reply = (data: unknown, status = 200) => new Response(JSON.stringify(data), { status, headers: { ...cors, "Content-Type": "application/json" } });
const clean = (v: unknown, max = 60) => typeof v === "string" ? v.trim().slice(0, max) : "";

async function requirePlayer(req: Request) {
  const token = req.headers.get("authorization")?.replace(/^Bearer\s+/i, "") ?? "";
  if (!token) return null;
  const { data, error } = await admin.auth.getUser(token);
  if (error || !data.user || data.user.app_metadata?.account_disabled === true) return null;
  const { data: profile, error: profileError } = await admin.from("game_profiles")
    .select("user_id,username,profile_kind").eq("user_id", data.user.id).maybeSingle();
  if (profileError || !profile || profile.profile_kind === "guest") return null;
  return { user: data.user, profile };
}
async function isPartner(marriageId: string, userId: string) {
  const { data, error } = await admin.from("game_marriages").select("*").eq("id", marriageId).maybeSingle();
  if (error) throw error;
  if (!data || data.partner_one_id !== userId && data.partner_two_id !== userId) return null;
  return data;
}
async function handle(req: Request, body: Record<string, unknown>) {
  const auth = await requirePlayer(req);
  if (!auth) return reply({ error: "SIGN_IN_REQUIRED" }, 401);
  const user = auth.user;
  const profile = auth.profile;
  const action = clean(body.action, 32);

  // Presence is refreshed by the game while an online player is in the lobby or world.
  await admin.from("game_online_presence").upsert({ user_id: user.id, last_seen_at: new Date().toISOString() }, { onConflict: "user_id" });

  if (action === "presence") {
    const { count, error } = await admin.from("game_online_presence").select("user_id", { count: "exact", head: true })
      .gte("last_seen_at", new Date(Date.now() - 90000).toISOString());
    if (error) throw error;
    return reply({ success: true, online_players: count ?? 0 });
  }
  if (action === "search_players") {
    const query = clean(body.query, 24);
    if (query.length < 2) return reply({ players: [] });
    const { data, error } = await admin.from("game_profiles").select("username,profile_kind")
      .neq("profile_kind", "guest").neq("user_id", user.id).ilike("username", "%" + query + "%").limit(10);
    if (error) throw error;
    return reply({ players: data ?? [] });
  }
  if (action === "propose") {
    const username = clean(body.username, 20);
    if (!/^[A-Za-z0-9]{3,20}$/.test(username)) return reply({ error: "PLAYER_NOT_FOUND" }, 400);
    const { data: target, error } = await admin.from("game_profiles").select("user_id,username,profile_kind")
      .ilike("username", username).maybeSingle();
    if (error) throw error;
    if (!target || target.profile_kind === "guest" || target.user_id === user.id) return reply({ error: "PLAYER_NOT_FOUND" }, 404);
    const { data: active, error: activeError } = await admin.from("game_marriages").select("id")
      .in("status", ["scheduled", "live", "completed"])
      .or("partner_one_id.eq." + user.id + ",partner_two_id.eq." + user.id + ",partner_one_id.eq." + target.user_id + ",partner_two_id.eq." + target.user_id).limit(1);
    if (activeError) throw activeError;
    if ((active ?? []).length) return reply({ error: "PLAYER_ALREADY_MARRIED" }, 409);
    const { data: proposal, error: proposalError } = await admin.from("game_marriage_proposals")
      .insert({ proposer_id: user.id, recipient_id: target.user_id }).select("id,status").single();
    if (proposalError?.code === "23505") return reply({ error: "PROPOSAL_ALREADY_PENDING" }, 409);
    if (proposalError) throw proposalError;
    return reply({ success: true, proposal_id: proposal.id, recipient_username: target.username });
  }
  if (action === "respond") {
    const proposalId = clean(body.proposal_id, 64);
    const accept = body.accept === true;
    const { data: proposal, error } = await admin.from("game_marriage_proposals").select("*")
      .eq("id", proposalId).eq("recipient_id", user.id).eq("status", "pending").maybeSingle();
    if (error) throw error;
    if (!proposal) return reply({ error: "PROPOSAL_NOT_AVAILABLE" }, 404);
    if (!accept) {
      await admin.from("game_marriage_proposals").update({ status: "declined", responded_at: new Date().toISOString() }).eq("id", proposal.id);
      return reply({ success: true, accepted: false });
    }
    const first = [proposal.proposer_id, proposal.recipient_id].sort()[0];
    const second = [proposal.proposer_id, proposal.recipient_id].sort()[1];
    const { data: marriage, error: marriageError } = await admin.from("game_marriages")
      .insert({ partner_one_id: first, partner_two_id: second, status: "scheduled" }).select("id,status").single();
    if (marriageError?.code === "23505") return reply({ error: "PLAYER_ALREADY_MARRIED" }, 409);
    if (marriageError) throw marriageError;
    await admin.from("game_marriage_proposals").update({ status: "accepted", responded_at: new Date().toISOString() }).eq("id", proposal.id);
    return reply({ success: true, accepted: true, marriage_id: marriage.id });
  }
  if (action === "start_ceremony") {
    const marriageId = clean(body.marriage_id, 64);
    const marriage = await isPartner(marriageId, user.id);
    if (!marriage) return reply({ error: "MARRIAGE_NOT_FOUND" }, 404);
    if (marriage.status !== "scheduled") return reply({ error: "CEREMONY_NOT_AVAILABLE" }, 409);
    const { error } = await admin.from("game_marriages").update({ status: "live", ceremony_started_at: new Date().toISOString() })
      .eq("id", marriageId).eq("status", "scheduled");
    if (error) throw error;
    const onlineSince = new Date(Date.now() - 90000).toISOString();
    const { data: online, error: onlineError } = await admin.from("game_online_presence").select("user_id").gte("last_seen_at", onlineSince);
    if (onlineError) throw onlineError;
    const guests = (online ?? []).filter((p) => p.user_id !== marriage.partner_one_id && p.user_id !== marriage.partner_two_id);
    if (guests.length) {
      const { error: inviteError } = await admin.from("game_marriage_invitations").upsert(
        guests.map((p) => ({ marriage_id: marriageId, invitee_id: p.user_id, status: "invited" })),
        { onConflict: "marriage_id,invitee_id", ignoreDuplicates: true }
      );
      if (inviteError) throw inviteError;
    }
    return reply({ success: true, invited_players: guests.length, status: "live" });
  }
  if (action === "advance_stage") {
    const marriageId = clean(body.marriage_id, 64);
    const marriage = await isPartner(marriageId, user.id);
    if (!marriage) return reply({ error: "MARRIAGE_NOT_FOUND" }, 404);
    if (marriage.status !== "live") return reply({ error: "CEREMONY_NOT_LIVE" }, 409);
    const nextStep = Number(marriage.ceremony_step ?? 0) + 1;
    if (nextStep > 7) return reply({ error: "ALL_RITUAL_STAGES_COMPLETE" }, 409);
    const { error } = await admin.from("game_marriages").update({ ceremony_step: nextStep })
      .eq("id", marriageId).eq("status", "live").eq("ceremony_step", nextStep - 1);
    if (error) throw error;
    return reply({ success: true, ceremony_step: nextStep });
  }
  if (action === "complete_ceremony") {
    const marriageId = clean(body.marriage_id, 64);
    const marriage = await isPartner(marriageId, user.id);
    if (!marriage) return reply({ error: "MARRIAGE_NOT_FOUND" }, 404);
    if (marriage.status !== "live") return reply({ error: "CEREMONY_NOT_LIVE" }, 409);
    const started = Date.parse(String(marriage.ceremony_started_at ?? ""));
    if (!Number.isFinite(started) || Date.now() - started < 60000 || Number(marriage.ceremony_step ?? 0) < 7) return reply({ error: "CEREMONY_TOO_SHORT" }, 409);
    const { error } = await admin.from("game_marriages").update({ status: "completed", ceremony_completed_at: new Date().toISOString() })
      .eq("id", marriageId).eq("status", "live");
    if (error) throw error;
    return reply({ success: true, status: "completed" });
  }
  if (action === "status") {
    const { data: proposals, error: proposalError } = await admin.from("game_marriage_proposals").select("*")
      .or("proposer_id.eq." + user.id + ",recipient_id.eq." + user.id).order("created_at", { ascending: false }).limit(20);
    if (proposalError) throw proposalError;
    const { data: marriages, error: marriageError } = await admin.from("game_marriages").select("*")
      .or("partner_one_id.eq." + user.id + ",partner_two_id.eq." + user.id).order("created_at", { ascending: false }).limit(10);
    if (marriageError) throw marriageError;
    const { data: invitations, error: inviteError } = await admin.from("game_marriage_invitations")
      .select("id,marriage_id,status,created_at").eq("invitee_id", user.id).in("status", ["invited", "viewed"]).order("created_at", { ascending: false }).limit(20);
    if (inviteError) throw inviteError;
    return reply({ user_id: user.id, username: profile.username, proposals: proposals ?? [], marriages: marriages ?? [], invitations: invitations ?? [] });
  }
  if (action === "view") {
    const marriageId = clean(body.marriage_id, 64);
    const { data: invite, error } = await admin.from("game_marriage_invitations").select("id")
      .eq("marriage_id", marriageId).eq("invitee_id", user.id).in("status", ["invited", "viewed"]).maybeSingle();
    if (error) throw error;
    if (!invite) return reply({ error: "WEDDING_INVITATION_REQUIRED" }, 403);
    await admin.from("game_marriage_invitations").update({ status: "viewed" }).eq("id", invite.id);
    const { data: marriage, error: marriageError } = await admin.from("game_marriages").select("id,status,ceremony_started_at,ceremony_step")
      .eq("id", marriageId).maybeSingle();
    if (marriageError) throw marriageError;
    const { count, error: blessingError } = await admin.from("game_marriage_blessings")
      .select("id", { count: "exact", head: true }).eq("marriage_id", marriageId);
    if (blessingError) throw blessingError;
    return reply({ success: true, marriage, blessings: count ?? 0 });
  }
  if (action === "bless") {
    const marriageId = clean(body.marriage_id, 64);
    const blessing = clean(body.blessing, 180) || "May your journey together be filled with kindness, respect and happiness.";
    const { data: invite, error } = await admin.from("game_marriage_invitations").select("id")
      .eq("marriage_id", marriageId).eq("invitee_id", user.id).in("status", ["invited", "viewed", "blessed"]).maybeSingle();
    if (error) throw error;
    if (!invite) return reply({ error: "WEDDING_INVITATION_REQUIRED" }, 403);
    const { error: saveError } = await admin.from("game_marriage_blessings").upsert(
      { marriage_id: marriageId, sender_id: user.id, blessing }, { onConflict: "marriage_id,sender_id" });
    if (saveError) throw saveError;
    await admin.from("game_marriage_invitations").update({ status: "blessed" }).eq("id", invite.id);
    return reply({ success: true });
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
    console.error("jungle-marriage", error);
    return reply({ error: "MARRIAGE_SERVICE_UNAVAILABLE" }, 500);
  }
});
