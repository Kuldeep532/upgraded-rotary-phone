import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "npm:@supabase/supabase-js@2";

const URL = Deno.env.get("SUPABASE_URL") ?? "";
const secrets = JSON.parse(Deno.env.get("SUPABASE_SECRET_KEYS") ?? "{}");
const SERVICE_KEY = secrets["default"] ?? Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";
const KEY = "sb_publishable_7uUT1Hx6rRj7Nv6N9qa7og_-dqxZ4j3";
const admin = createClient(URL, SERVICE_KEY, { auth: { autoRefreshToken: false, persistSession: false } });
const cors = { "Access-Control-Allow-Origin": "*", "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type", "Access-Control-Allow-Methods": "POST, OPTIONS" };
const reply = (data: unknown, status = 200) => new Response(JSON.stringify(data), { status, headers: { ...cors, "Content-Type": "application/json" } });
const DAY_MS = 86400000;
const CAMPAIGN_DAYS = 1825;
const TOTAL_MISSIONS = 100000;

async function handle(req: Request, body: Record<string, unknown>) {
  const token = req.headers.get("authorization")?.replace(/^Bearer\s+/i, "") ?? "";
  if (!token) return reply({ error: "SIGN_IN_REQUIRED" }, 401);
  const { data: authData, error: authError } = await admin.auth.getUser(token);
  const user = authData.user;
  if (authError || !user) return reply({ error: "SIGN_IN_REQUIRED" }, 401);
  if (user.app_metadata?.account_disabled === true) return reply({ error: "ACCOUNT_DISABLED" }, 403);
  const { data: profile, error: profileError } = await admin.from("game_profiles")
    .select("user_id").eq("user_id", user.id).maybeSingle();
  if (profileError || !profile) return reply({ error: "PLAYER_PROFILE_NOT_FOUND" }, 403);

  const { error: createError } = await admin.from("game_campaign_progress")
    .upsert({ user_id: user.id }, { onConflict: "user_id", ignoreDuplicates: true });
  if (createError) throw createError;
  const { data: progress, error: readError } = await admin.from("game_campaign_progress")
    .select("campaign_started_at,completed_missions,active_mission,active_mission_started_at")
    .eq("user_id", user.id).single();
  if (readError || !progress) throw readError ?? new Error("Campaign progress unavailable");

  const startedAt = Date.parse(String(progress.campaign_started_at));
  const elapsedDays = Math.max(0, Math.floor((Date.now() - startedAt) / DAY_MS));
  const unlockedMissions = Math.min(TOTAL_MISSIONS, 1 + Math.floor(elapsedDays * TOTAL_MISSIONS / CAMPAIGN_DAYS));
  const completed = Number(progress.completed_missions ?? 0);
  const active = Number(progress.active_mission ?? 0);
  const action = String(body.action ?? "status");
  const missionIndex = Number(body.mission_index ?? 0);

  if (action === "begin") {
    if (!Number.isSafeInteger(missionIndex) || missionIndex !== completed + 1) {
      return reply({ error: "MISSION_ORDER_INVALID", completed_missions: completed, next_mission: completed + 1 }, 409);
    }
    if (missionIndex > unlockedMissions) {
      return reply({ error: "MISSION_NOT_RELEASED", unlocked_missions: unlockedMissions, completed_missions: completed, next_release_in_seconds: Math.max(0, Math.ceil((DAY_MS - ((Date.now() - startedAt) % DAY_MS)) / 1000)) }, 403);
    }
    if (active > 0 && active !== missionIndex) {
      return reply({ error: "ANOTHER_MISSION_ACTIVE", active_mission: active }, 409);
    }
    if (active === missionIndex) {
      return reply({ success: true, mission_index: missionIndex, already_active: true, unlocked_missions: unlockedMissions, completed_missions: completed });
    }
    const { error: beginError } = await admin.from("game_campaign_progress")
      .update({ active_mission: missionIndex, active_mission_started_at: new Date().toISOString(), updated_at: new Date().toISOString() })
      .eq("user_id", user.id).eq("completed_missions", completed).eq("active_mission", 0);
    if (beginError) throw beginError;
    return reply({ success: true, mission_index: missionIndex, unlocked_missions: unlockedMissions, completed_missions: completed });
  }

  if (action === "complete") {
    if (!Number.isSafeInteger(missionIndex) || active !== missionIndex || missionIndex !== completed + 1) {
      return reply({ error: "MISSION_SESSION_INVALID", completed_missions: completed, active_mission: active }, 409);
    }
    const missionStartedAt = Date.parse(String(progress.active_mission_started_at ?? ""));
    if (!Number.isFinite(missionStartedAt) || Date.now() - missionStartedAt < 90000) {
      return reply({ error: "MISSION_COMPLETION_TOO_EARLY" }, 409);
    }
    const { data: updated, error: updateError } = await admin.from("game_campaign_progress")
      .update({ completed_missions: missionIndex, active_mission: 0, active_mission_started_at: null, updated_at: new Date().toISOString() })
      .eq("user_id", user.id).eq("completed_missions", completed).eq("active_mission", missionIndex)
      .select("completed_missions").maybeSingle();
    if (updateError) throw updateError;
    if (!updated) return reply({ error: "MISSION_SESSION_INVALID" }, 409);
    return reply({ success: true, completed_missions: missionIndex, unlocked_missions: unlockedMissions, days_elapsed: elapsedDays, days_remaining: Math.max(0, CAMPAIGN_DAYS - elapsedDays) });
  }

  if (action !== "status") return reply({ error: "ACTION_NOT_SUPPORTED" }, 400);
  return reply({
    success: true,
    world_name: "Niharika Earth",
    total_missions: TOTAL_MISSIONS,
    campaign_days: CAMPAIGN_DAYS,
    days_elapsed: elapsedDays,
    days_remaining: Math.max(0, CAMPAIGN_DAYS - elapsedDays),
    unlocked_missions: unlockedMissions,
    completed_missions: completed,
    next_mission: completed + 1,
    active_mission: active
  });
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return reply({ error: "METHOD_NOT_ALLOWED" }, 405);
  try {
    const body = await req.json();
    if (!body || typeof body !== "object" || Array.isArray(body)) return reply({ error: "REQUEST_INVALID" }, 400);
    return await handle(req, body as Record<string, unknown>);
  } catch {
    return reply({ error: "CAMPAIGN_SERVICE_UNAVAILABLE" }, 500);
  }
});
