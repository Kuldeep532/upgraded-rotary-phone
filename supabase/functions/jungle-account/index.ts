import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "npm:@supabase/supabase-js@2";

const SUPABASE_URL = Deno.env.get("SUPABASE_URL") ?? "";
const secretKeys = JSON.parse(Deno.env.get("SUPABASE_SECRET_KEYS") ?? "{}");
const SUPABASE_SECRET_KEY =
  secretKeys["default"] ?? Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";

const SUPABASE_PUBLISHABLE_KEY = "sb_publishable_7uUT1Hx6rRj7Nv6N9qa7og_-dqxZ4j3";
const admin = createClient(SUPABASE_URL, SUPABASE_SECRET_KEY, {
  auth: { autoRefreshToken: false, persistSession: false },
});
const authClient = createClient(SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY, {
  auth: { autoRefreshToken: false, persistSession: false },
});

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};
const json = (data: unknown, status = 200) =>
  new Response(JSON.stringify(data), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });

const cleanUsername = (value: unknown) =>
  typeof value === "string" ? value.trim() : "";
const validUsername = (value: string) => /^[A-Za-z0-9]{3,20}$/.test(value);
const validPassword = (value: unknown): value is string =>
  typeof value === "string" && value.length >= 8 && value.length <= 72;
const internalEmail = (username: string) =>
  `${username.toLowerCase()}@accounts.jungle-survival.invalid`;

const cleanEmail = (value: unknown) =>
  typeof value === "string" ? value.trim().toLowerCase() : "";
const validEmail = (value: string) =>
  /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value) && value.length <= 254;
const cleanFullName = (value: unknown) =>
  typeof value === "string" ? value.trim().slice(0, 60) : "";

async function getProfileByUsername(username: string) {
  const { data, error } = await admin
    .from("game_profiles")
    .select("user_id,username,gender,character_id,profile_kind,badge_label,animal_companion,companion_name")
    .ilike("username", username)
    .maybeSingle();
  if (error) throw error;
  return data;
}

async function getPrivateProfile(userId: string) {
  const { data, error } = await admin
    .from("game_profile_private")
    .select("email,full_name")
    .eq("user_id", userId)
    .maybeSingle();
  if (error) throw error;
  return data ?? { email: null, full_name: null };
}

async function makeSession(usernameInput: string, password: string, emailInput = "") {
  let profile = null;
  let privateProfile = null;
  let username = usernameInput;

  if (usernameInput) {
    profile = await getProfileByUsername(usernameInput);
    if (!profile) return json({ error: "LOGIN_DETAILS_NOT_MATCH" }, 401);
    privateProfile = await getPrivateProfile(profile.user_id);
  } else if (emailInput) {
    const { data, error } = await admin
      .from("game_profile_private")
      .select("user_id,email,full_name")
      .ilike("email", emailInput)
      .maybeSingle();
    if (error) throw error;
    if (!data) return json({ error: "LOGIN_DETAILS_NOT_MATCH" }, 401);
    privateProfile = data;
    const { data: found, error: profileError } = await admin
      .from("game_profiles")
      .select("user_id,username,gender,character_id,profile_kind,badge_label,animal_companion,companion_name")
      .eq("user_id", data.user_id)
      .maybeSingle();
    if (profileError) throw profileError;
    profile = found;
    username = String(found?.username ?? "");
  }

  if (!profile || !username) return json({ error: "LOGIN_DETAILS_NOT_MATCH" }, 401);
  if (emailInput && String(privateProfile?.email ?? "").toLowerCase() !== emailInput.toLowerCase()) {
    return json({ error: "LOGIN_DETAILS_NOT_MATCH" }, 401);
  }

  const authEmail = String(privateProfile?.email || internalEmail(username));
  const { data, error } = await authClient.auth.signInWithPassword({
    email: authEmail,
    password,
  });
  if (error || !data.session) {
    if (String(error?.message ?? "").toLowerCase().includes("banned")) {
      return json({ error: "ACCOUNT_DISABLED" }, 403);
    }
    return json({ error: "LOGIN_DETAILS_NOT_MATCH" }, 401);
  }
  if (data.user?.app_metadata?.account_disabled === true) {
    await authClient.auth.signOut();
    return json({ error: "ACCOUNT_DISABLED" }, 403);
  }
  if (username.toLowerCase() === "kuldeep" &&
      data.user?.app_metadata?.role !== "admin" &&
      data.user?.app_metadata?.is_admin !== true) {
    await authClient.auth.signOut();
    return json({ error: "LOGIN_DETAILS_NOT_MATCH" }, 401);
  }

  return json({
    session: {
      access_token: data.session.access_token,
      refresh_token: data.session.refresh_token,
      expires_at: data.session.expires_at,
    },
    profile: {
      ...profile,
      email: privateProfile?.email ?? null,
      full_name: privateProfile?.full_name ?? null,
      is_admin: data.user.app_metadata?.role === "admin" || data.user.app_metadata?.is_admin === true,
      is_account_manager: data.user.app_metadata?.role === "account_manager" || data.user.app_metadata?.is_account_manager === true,
    },
  });
}

async function bootstrapAdminLogin(username: string, password: string) {
  if (username.toLowerCase() !== "kuldeep") return json({ error: "LOGIN_DETAILS_NOT_MATCH" }, 401);
  const { data: special, error: specialError } = await admin.rpc("verify_special_profile", { p_username: username, p_password: password });
  if (specialError) throw specialError;
  if (!special) return json({ error: "LOGIN_DETAILS_NOT_MATCH" }, 401);
  const { data: reserved, error: reservedError } = await admin.from("reserved_special_profiles")
    .select("username,gender,character_id,badge_label,claimed_by")
    .ilike("username", "Kuldeep").maybeSingle();
  if (reservedError) throw reservedError;
  if (!reserved || reserved.claimed_by) return json({ error: "LOGIN_DETAILS_NOT_MATCH" }, 401);
  const { data: created, error: createError } = await admin.auth.admin.createUser({
    email: internalEmail("Kuldeep"), password, email_confirm: true,
    user_metadata: { username: "Kuldeep", full_name: "Kuldeep" },
    app_metadata: { role: "admin", is_admin: true },
  });
  if (createError || !created.user) return json({ error: "ACCOUNT_COULD_NOT_BE_CREATED" }, 409);
  const userId = created.user.id;
  const { error: profileError } = await admin.from("game_profiles").insert({
    user_id: userId, username: "Kuldeep", gender: reserved.gender,
    character_id: reserved.character_id, profile_kind: "special",
    badge_label: "Player", animal_companion: "", companion_name: "",
  });
  if (profileError) {
    await admin.auth.admin.deleteUser(userId);
    throw profileError;
  }
  const { error: privateError } = await admin.from("game_profile_private").insert({ user_id: userId, full_name: "Kuldeep" });
  if (privateError) {
    await admin.from("game_profiles").delete().eq("user_id", userId);
    await admin.auth.admin.deleteUser(userId);
    throw privateError;
  }
  const { data: claimed, error: claimError } = await admin.from("reserved_special_profiles")
    .update({ claimed_by: userId, password_hash: null, password_salt: null })
    .eq("username", "Kuldeep").is("claimed_by", null).select("username").maybeSingle();
  if (claimError || !claimed) {
    await admin.from("game_profile_private").delete().eq("user_id", userId);
    await admin.from("game_profiles").delete().eq("user_id", userId);
    await admin.auth.admin.deleteUser(userId);
    return json({ error: "SPECIAL_PROFILE_CLAIM_FAILED" }, 409);
  }
  return await makeSession("Kuldeep", password);
}

async function refresh(body: Record<string, unknown>) {
  const token = typeof body.refresh_token === "string" ? body.refresh_token : "";
  if (!token) return json({ error: "SESSION_EXPIRED" }, 401);
  const { data, error } = await authClient.auth.refreshSession({ refresh_token: token });
  if (error || !data.session || !data.user) return json({ error: "SESSION_EXPIRED" }, 401);
  if (data.user.app_metadata?.account_disabled === true) {
    await authClient.auth.signOut();
    return json({ error: "ACCOUNT_DISABLED" }, 403);
  }
  const { data: profile, error: profileError } = await admin
    .from("game_profiles")
    .select("user_id,username,gender,character_id,profile_kind,badge_label,animal_companion,companion_name")
    .eq("user_id", data.user.id)
    .maybeSingle();
  if (profileError || !profile) return json({ error: "PROFILE_NOT_FOUND" }, 404);
  const privateProfile = await getPrivateProfile(data.user.id);
  return json({
    session: {
      access_token: data.session.access_token,
      refresh_token: data.session.refresh_token,
      expires_at: data.session.expires_at,
    },
    profile: { ...profile, email: privateProfile.email, full_name: privateProfile.full_name, is_admin: data.user.app_metadata?.role === "admin" || data.user.app_metadata?.is_admin === true, is_account_manager: data.user.app_metadata?.role === "account_manager" || data.user.app_metadata?.is_account_manager === true },
  });
}

async function updateProfile(req: Request, body: Record<string, unknown>) {
  const token = req.headers.get("authorization")?.replace(/^Bearer\s+/i, "") ?? "";
  if (!token) return json({ error: "SIGN_IN_REQUIRED" }, 401);
  const { data: userData, error: userError } = await admin.auth.getUser(token);
  if (userError || !userData.user) return json({ error: "SIGN_IN_REQUIRED" }, 401);
  const userId = userData.user.id;
  const existingPrivate = await getPrivateProfile(userId);
  const fullName = cleanFullName(body.full_name) || String(existingPrivate.full_name ?? "");
  const email = cleanEmail(body.email) || String(existingPrivate.email ?? "");
  if (body.email !== undefined && body.email !== "" && !validEmail(email)) return json({ error: "EMAIL_FORMAT" }, 400);

  if (email && email.toLowerCase() !== String(existingPrivate.email ?? "").toLowerCase()) {
    const { data: owner, error: ownerError } = await admin
      .from("game_profile_private")
      .select("user_id")
      .ilike("email", email)
      .neq("user_id", userId)
      .maybeSingle();
    if (ownerError) throw ownerError;
    if (owner) return json({ error: "EMAIL_ALREADY_USED" }, 409);

    const { error: authUpdateError } = await admin.auth.admin.updateUserById(userId, {
      email,
      email_confirm: true,
    });
    if (authUpdateError) return json({ error: "EMAIL_COULD_NOT_BE_SAVED" }, 400);
  }

  const { error: privateError } = await admin.from("game_profile_private").upsert({
    user_id: userId,
    email: email || null,
    full_name: fullName || null,
    email_added_at: email ? new Date().toISOString() : null,
    updated_at: new Date().toISOString(),
  }, { onConflict: "user_id" });
  if (privateError) throw privateError;

  const { data: profile } = await admin.from("game_profiles")
    .select("user_id,username,gender,character_id,profile_kind,badge_label,animal_companion,companion_name")
    .eq("user_id", userId).maybeSingle();
  return json({ profile: { ...profile, email: email || null, full_name: fullName || null, is_admin: userData.user.app_metadata?.role === "admin" || userData.user.app_metadata?.is_admin === true, is_account_manager: userData.user.app_metadata?.role === "account_manager" || userData.user.app_metadata?.is_account_manager === true } });
}

async function updatePassword(req: Request, body: Record<string, unknown>) {
  const token = req.headers.get("authorization")?.replace(/^Bearer\s+/i, "") ?? "";
  if (!token) return json({ error: "SIGN_IN_REQUIRED" }, 401);
  const { data, error } = await admin.auth.getUser(token);
  if (error || !data.user) return json({ error: "SIGN_IN_REQUIRED" }, 401);
  if (!validPassword(body.password)) return json({ error: "PASSWORD_DETAILS_INVALID" }, 400);
  const { error: updateError } = await admin.auth.admin.updateUserById(data.user.id, {
    password: body.password,
  });
  if (updateError) return json({ error: "PASSWORD_COULD_NOT_BE_CHANGED" }, 400);
  return json({ success: true });
}

async function adminAccountAction(req: Request, body: Record<string, unknown>) {
  const auth = await isKuldeepPowerAdmin(req);
  if (auth.error) return auth.error;
  const action = String(body.action ?? "");
  if (action === "admin_list_accounts") {
    const [{ data: profiles, error: profileError }, { data: users, error: usersError }] = await Promise.all([
      admin.from("game_profiles").select("user_id,username,character_id,profile_kind,badge_label").order("username"),
      admin.auth.admin.listUsers({ page: 1, perPage: 1000 }),
    ]);
    if (profileError || usersError) throw profileError ?? usersError;
    const byId = new Map((users?.users ?? []).map((user: any) => [user.id, user]));
    const accounts = (profiles ?? []).map((profile: any) => {
      const user: any = byId.get(profile.user_id);
      return {
        username: profile.username,
        character_id: profile.character_id,
        profile_kind: profile.profile_kind,
        role: user?.app_metadata?.role ?? "player",
        disabled: user?.app_metadata?.account_disabled === true,
        created_at: user?.created_at ?? null,
      };
    });
    return json({ success: true, accounts });
  }
  if (action === "admin_set_account_status") {
    const username = cleanUsername(body.username);
    const disabled = body.disabled === true;
    if (!validUsername(username) || username.toLowerCase() === "kuldeep") {
      return json({ error: "ACCOUNT_STATUS_CHANGE_NOT_ALLOWED" }, 403);
    }
    const target = await getProfileByUsername(username);
    if (!target) return json({ error: "PLAYER_NOT_FOUND" }, 404);
    const { data: targetUser, error: targetError } = await admin.auth.admin.getUserById(target.user_id);
    if (targetError || !targetUser.user) return json({ error: "PLAYER_NOT_FOUND" }, 404);
    const metadata = targetUser.user.app_metadata ?? {};
    if (metadata.role === "admin" || metadata.is_admin === true) {
      return json({ error: "ADMIN_ACCOUNT_PROTECTED" }, 403);
    }
    const { error: updateError } = await admin.auth.admin.updateUserById(target.user_id, {
      app_metadata: { ...metadata, account_disabled: disabled },
      ban_duration: disabled ? "876000h" : "none",
    });
    if (updateError) throw updateError;
    return json({ success: true, username, disabled });
  }
  return json({ error: "ADMIN_ACTION_NOT_SUPPORTED" }, 400);
}

async function requestPasswordReset(body: Record<string, unknown>) {
  const username = cleanUsername(body.username);
  const email = cleanEmail(body.email);
  if (!username && !email) return json({ error: "RESET_DETAILS_REQUIRED" }, 400);

  let targetEmail = email;
  if (username) {
    const profile = await getProfileByUsername(username);
    if (!profile) return json({ message: "If this account has a recovery email, a reset message will be sent." });
    const privateProfile = await getPrivateProfile(profile.user_id);
    targetEmail = String(privateProfile.email ?? "");
    if (email && targetEmail.toLowerCase() !== email) {
      return json({ message: "If this account has a recovery email, a reset message will be sent." });
    }
  }
  if (!validEmail(targetEmail)) {
    return json({ error: "RECOVERY_EMAIL_REQUIRED" }, 400);
  }
  const { error } = await authClient.auth.resetPasswordForEmail(targetEmail, {
    redirectTo: "junglesurvival://auth/reset",
  });
  if (error) {
    console.error("password-reset", error);
    return json({ message: "If this account has a recovery email, a reset message will be sent." });
  }
  return json({ message: "If this account has a recovery email, a reset message will be sent." });
}



const POWER_IDS = [
  "verdant_rift", "guardian_pulse", "chrono_veil", "nature_bind",
  "aegis_link", "skybreak_flight", "rescue_beacon", "nexus_surge",
];

async function signedInUser(req: Request) {
  const token = req.headers.get("authorization")?.replace(/^Bearer\s+/i, "") ?? "";
  if (!token) return { error: json({ error: "SIGN_IN_REQUIRED" }, 401) };
  const { data, error } = await admin.auth.getUser(token);
  if (error || !data.user) return { error: json({ error: "SIGN_IN_REQUIRED" }, 401) };
  if (data.user.app_metadata?.account_disabled === true) {
    return { error: json({ error: "ACCOUNT_DISABLED" }, 403) };
  }
  const { data: profile, error: profileError } = await admin.from("game_profiles")
    .select("user_id,username,character_id,profile_kind,badge_label")
    .eq("user_id", data.user.id).maybeSingle();
  if (profileError || !profile) return { error: json({ error: "PROFILE_NOT_FOUND" }, 404) };
  return { user: data.user, profile };
}

async function isKuldeepPowerAdmin(req: Request) {
  const auth = await signedInUser(req);
  if (auth.error) return auth;
  const metadata = auth.user.app_metadata ?? {};
  const permitted = String(auth.profile.username).toLowerCase() === "kuldeep" &&
    (metadata.role === "admin" || metadata.is_admin === true);
  if (!permitted) return { error: json({ error: "POWER_ASSIGNMENT_ADMIN_ONLY" }, 403) };
  return auth;
}

async function hasVerifiedTeamMission(userId: string) {
  const { data: memberships, error } = await admin.from("game_team_members")
    .select("team_id,game_teams!inner(status)")
    .eq("user_id", userId)
    .not("completed_at", "is", null)
    .eq("game_teams.status", "finished");
  if (error) throw error;
  for (const membership of memberships ?? []) {
    const { data: members, error: memberError } = await admin.from("game_team_members")
      .select("user_id,completed_at")
      .eq("team_id", membership.team_id)
      .not("completed_at", "is", null);
    if (memberError) throw memberError;
    if ((members ?? []).some((member: {user_id:string}) => member.user_id !== userId)) return true;
  }
  return false;
}

async function powerAction(req: Request, body: Record<string, unknown>) {
  const action = String(body.action ?? "");
  if (action === "my_powers" || action === "apply_power") {
    const auth = await signedInUser(req);
    if (auth.error) return auth.error;
    if (action === "my_powers") {
      const metadata = auth.user.app_metadata ?? {};
      const isOwnerAdmin = String(auth.profile.username).toLowerCase() === "kuldeep" &&
        (metadata.role === "admin" || metadata.is_admin === true);
      if (isOwnerAdmin) {
        const ownerGrants = POWER_IDS.map((power_id) => ({
          user_id: auth.user.id, power_id, granted_by: auth.user.id, is_active: true,
        }));
        const { error: seedError } = await admin.from("game_power_entitlements")
          .upsert(ownerGrants, { onConflict: "user_id,power_id", ignoreDuplicates: true });
        if (seedError) throw seedError;
      }
      const [{ data: entitlements, error: entitlementError }, { data: applications, error: applicationError }] = await Promise.all([
        admin.from("game_power_entitlements").select("power_id,granted_at").eq("user_id", auth.user.id).eq("is_active", true),
        admin.from("game_power_applications").select("power_id,status,verified_team_mission,review_note,created_at").eq("user_id", auth.user.id),
      ]);
      if (entitlementError || applicationError) throw entitlementError ?? applicationError;
      return json({ success: true, powers: entitlements ?? [], applications: applications ?? [] });
    }
    const powerId = String(body.power_id ?? "");
    if (!POWER_IDS.includes(powerId)) return json({ error: "POWER_NOT_AVAILABLE" }, 400);
    if (["aegis_link", "nexus_surge"].includes(powerId) &&
        String(auth.profile.username).toLowerCase() !== "kuldeep") {
      return json({ error: "POWER_RESERVED_FOR_KULDEEP" }, 403);
    }
    const { data: existing } = await admin.from("game_power_entitlements")
      .select("power_id").eq("user_id", auth.user.id).eq("power_id", powerId).eq("is_active", true).maybeSingle();
    if (existing) return json({ success: true, status: "approved", message: "This power is already assigned to your profile." });
    const verifiedTeamMission = await hasVerifiedTeamMission(auth.user.id);
    const status = verifiedTeamMission ? "eligible" : "needs_team";
    const note = verifiedTeamMission
      ? "A completed mission with another signed-in team member was found. Awaiting Kuldeep's approval."
      : "Complete at least one team mission with another signed-in team member before this application can be considered.";
    const { data, error } = await admin.from("game_power_applications").upsert({
      user_id: auth.user.id, power_id: powerId, status,
      verified_team_mission: verifiedTeamMission, review_note: note,
      reviewed_by: null, reviewed_at: null,
    }, { onConflict: "user_id,power_id" }).select("power_id,status,verified_team_mission,review_note").single();
    if (error) throw error;
    return json({ success: true, application: data });
  }

  if (action === "admin_power_list") {
    const auth = await isKuldeepPowerAdmin(req);
    if (auth.error) return auth.error;
    const { data: waitingApplications, error: waitingError } = await admin.from("game_power_applications")
      .select("id,user_id").eq("status", "needs_team");
    if (waitingError) throw waitingError;
    for (const waiting of waitingApplications ?? []) {
      if (await hasVerifiedTeamMission(waiting.user_id)) {
        const { error: eligibilityError } = await admin.from("game_power_applications").update({
          status: "eligible", verified_team_mission: true,
          review_note: "A completed mission with another signed-in team member was verified. Awaiting Kuldeep's approval.",
        }).eq("id", waiting.id);
        if (eligibilityError) throw eligibilityError;
      }
    }
    const [{ data: applications, error: appError }, { data: entitlements, error: entitlementError }, { data: profiles, error: profileError }] = await Promise.all([
      admin.from("game_power_applications").select("id,user_id,power_id,status,verified_team_mission,review_note,created_at").order("created_at", { ascending: false }),
      admin.from("game_power_entitlements").select("user_id,power_id,granted_at,is_active"),
      admin.from("game_profiles").select("user_id,username,character_id,profile_kind,badge_label").order("username"),
    ]);
    if (appError || entitlementError || profileError) throw appError ?? entitlementError ?? profileError;
    return json({ success: true, applications: applications ?? [], entitlements: entitlements ?? [], profiles: profiles ?? [] });
  }

  if (action === "admin_assign_power" || action === "admin_review_power") {
    const auth = await isKuldeepPowerAdmin(req);
    if (auth.error) return auth.error;
    const powerId = String(body.power_id ?? "");
    if (!POWER_IDS.includes(powerId)) return json({ error: "POWER_NOT_AVAILABLE" }, 400);
    let targetUserId = String(body.user_id ?? "");
    if (!targetUserId) {
      const targetUsername = cleanUsername(body.username);
      if (!targetUsername) return json({ error: "PLAYER_REQUIRED" }, 400);
      const target = await getProfileByUsername(targetUsername);
      if (!target) return json({ error: "PLAYER_NOT_FOUND" }, 404);
      targetUserId = String(target.user_id);
    }
    const { data: targetProfile, error: targetProfileError } = await admin.from("game_profiles")
      .select("username").eq("user_id", targetUserId).maybeSingle();
    if (targetProfileError || !targetProfile) return json({ error: "PLAYER_NOT_FOUND" }, 404);
    if (["aegis_link", "nexus_surge"].includes(powerId) &&
        String(targetProfile.username).toLowerCase() !== "kuldeep") {
      return json({ error: "POWER_RESERVED_FOR_KULDEEP" }, 403);
    }
    if (action === "admin_review_power") {
      const applicationId = String(body.application_id ?? "");
      const decision = String(body.decision ?? "");
      if (!applicationId || !["approve", "decline"].includes(decision)) return json({ error: "REVIEW_DETAILS_INVALID" }, 400);
      const { data: application, error: applicationError } = await admin.from("game_power_applications")
        .select("id,user_id,power_id,status,verified_team_mission").eq("id", applicationId).maybeSingle();
      if (applicationError || !application) return json({ error: "APPLICATION_NOT_FOUND" }, 404);
      if (application.user_id !== targetUserId || application.power_id !== powerId) return json({ error: "APPLICATION_DETAILS_MISMATCH" }, 400);
      if (decision === "approve") {
        const verified = await hasVerifiedTeamMission(targetUserId);
        if (!verified) return json({ error: "VERIFIED_TEAM_MISSION_REQUIRED" }, 403);
        const { error: grantError } = await admin.from("game_power_entitlements").upsert({
          user_id: targetUserId, power_id: powerId, granted_by: auth.user.id, is_active: true,
        }, { onConflict: "user_id,power_id" });
        if (grantError) throw grantError;
      }
      const { error: reviewError } = await admin.from("game_power_applications").update({
        status: decision === "approve" ? "approved" : "declined",
        review_note: decision === "approve" ? "Approved by Kuldeep." : "Declined by Kuldeep.",
        reviewed_by: auth.user.id, reviewed_at: new Date().toISOString(),
      }).eq("id", applicationId);
      if (reviewError) throw reviewError;
      return json({ success: true, decision });
    }
    const enabled = body.enabled !== false;
    if (enabled) {
      if (String(targetProfile.username).toLowerCase() !== "kuldeep") {
        const verified = await hasVerifiedTeamMission(targetUserId);
        if (!verified) return json({ error: "VERIFIED_TEAM_MISSION_REQUIRED" }, 403);
      }
      const { error } = await admin.from("game_power_entitlements").upsert({
        user_id: targetUserId, power_id: powerId, granted_by: auth.user.id, is_active: true,
      }, { onConflict: "user_id,power_id" });
      if (error) throw error;
    } else {
      const { error } = await admin.from("game_power_entitlements").update({ is_active: false })
        .eq("user_id", targetUserId).eq("power_id", powerId);
      if (error) throw error;
    }
    return json({ success: true, enabled, power_id: powerId, user_id: targetUserId });
  }
  return json({ error: "POWER_ACTION_NOT_SUPPORTED" }, 400);
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ error: "METHOD_NOT_ALLOWED" }, 405);
  if (!SUPABASE_URL || !SUPABASE_SECRET_KEY) {
    return json({ error: "ACCOUNT_SERVICE_NOT_READY" }, 503);
  }

  try {
    const body = await req.json().catch(() => ({})) as Record<string, unknown>;
    const action = body.action;
    if (["my_powers", "apply_power", "admin_power_list", "admin_assign_power", "admin_review_power"].includes(String(action))) return await powerAction(req, body);
    if (action === "register") return json({ error: "REGISTRATION_DISABLED" }, 403);
    if (action === "admin_create") {
      const token = req.headers.get("authorization")?.replace(/^Bearer\s+/i, "") ?? "";
      if (!token) return json({ error: "ADMIN_ACCESS_REQUIRED" }, 403);
      const { data: actorData, error: actorError } = await admin.auth.getUser(token);
      const actor = actorData.user;
      const actorMetadata = actor?.app_metadata ?? {};
      const isAdmin = actorMetadata.role === "admin" || actorMetadata.is_admin === true;
      const isAccountManager = actorMetadata.role === "account_manager" || actorMetadata.is_account_manager === true;
      if (actorError || !actor || (!isAdmin && !isAccountManager)) {
        return json({ error: "ACCOUNT_CREATION_ACCESS_REQUIRED" }, 403);
      }
      const username = cleanUsername(body.username);
      if (username.toLowerCase() === "kuldeep") {
        return json({ error: "SPECIAL_PROFILE_BOOTSTRAP_ONLY" }, 403);
      }
      const password = body.password;
      const gender = body.gender === "female" ? "female" : body.gender === "male" ? "male" : "";
      const fullName = cleanFullName(body.full_name);
      if (!validUsername(username) || !validPassword(password) || !gender) return json({ error: "ACCOUNT_DETAILS_INVALID" }, 400);
      const existing = await getProfileByUsername(username);
      if (existing) return json({ error: "USERNAME_TAKEN" }, 409);
      const { data: reserved, error: reservedError } = await admin.from("reserved_special_profiles")
        .select("username,gender,character_id,badge_label,claimed_by,animal_companion,companion_name")
        .ilike("username", username).maybeSingle();
      if (reservedError) throw reservedError;
      if (reserved?.claimed_by) return json({ error: "SPECIAL_PROFILE_ALREADY_ASSIGNED" }, 409);
      if (reserved && !isAdmin) return json({ error: "RESERVED_PROFILE_ADMIN_ONLY" }, 403);
      const isSpecial = !!reserved;
      const isKavyaAccountManager = isAdmin && isSpecial && username.toLowerCase() === "kavya";
      const characterId = isSpecial ? String(reserved.character_id) : (cleanUsername(body.character_id) || (gender === "female" ? "aarohi" : "arjun"));
      const animal = String(reserved?.animal_companion ?? "");
      const authEmail = internalEmail(username);
      const { data: created, error: createError } = await admin.auth.admin.createUser({
        email: authEmail, password, email_confirm: true,
        user_metadata: { username, full_name: fullName },
        app_metadata: isKavyaAccountManager ? { role: "account_manager", is_account_manager: true } : { role: "player" },
      });
      if (createError || !created.user) return json({ error: "ACCOUNT_COULD_NOT_BE_CREATED" }, 409);
      const userId = created.user.id;
      const { error: profileError } = await admin.from("game_profiles").insert({
        user_id: userId, username, gender: isSpecial ? reserved.gender : gender,
        character_id: characterId, profile_kind: isSpecial ? "special" : "player",
        badge_label: isSpecial ? reserved.badge_label : "Player",
        animal_companion: animal, companion_name: String(reserved?.companion_name ?? ""),
      });
      if (profileError) {
        await admin.auth.admin.deleteUser(userId);
        if (profileError.code === "23505") return json({ error: "USERNAME_TAKEN" }, 409);
        throw profileError;
      }
      const { error: privateError } = await admin.from("game_profile_private").insert({ user_id: userId, full_name: fullName || null });
      if (privateError) {
        await admin.from("game_profiles").delete().eq("user_id", userId);
        await admin.auth.admin.deleteUser(userId);
        throw privateError;
      }
      if (reserved) {
        const { data: claimed, error: claimError } = await admin.from("reserved_special_profiles")
          .update({ claimed_by: userId, password_hash: null, password_salt: null })
          .eq("username", reserved.username).is("claimed_by", null).select("username").maybeSingle();
        if (claimError || !claimed) {
          await admin.from("game_profile_private").delete().eq("user_id", userId);
          await admin.from("game_profiles").delete().eq("user_id", userId);
          await admin.auth.admin.deleteUser(userId);
          return json({ error: "SPECIAL_PROFILE_CLAIM_FAILED" }, 409);
        }
      }
      return json({ success: true, username, character_id: characterId, animal_companion: animal });
    }
    if (action === "login") {
      const username = cleanUsername(body.username);
      const email = cleanEmail(body.email);
      if ((!validUsername(username) && !validEmail(email)) || !validPassword(body.password)) {
        return json({ error: "LOGIN_DETAILS_NOT_MATCH" }, 401);
      }
      if (validUsername(username)) {
        const existing = await getProfileByUsername(username);
        if (!existing && username.toLowerCase() === "kuldeep") return await bootstrapAdminLogin(username, body.password as string);
      }
      return await makeSession(validUsername(username) ? username : "", body.password, email);
    }
    if (action === "refresh") return await refresh(body);
    if (action === "update_profile") return await updateProfile(req, body);
    if (action === "request_password_reset") return await requestPasswordReset(body);
    if (action === "update_password") return await updatePassword(req, body);
    if (action === "admin_list_accounts" || action === "admin_set_account_status") return await adminAccountAction(req, body);
    return json({ error: "ACTION_NOT_SUPPORTED" }, 400);
  } catch (error) {
    console.error("jungle-account", error);
    return json({ error: "ACCOUNT_SERVICE_TEMPORARILY_UNAVAILABLE" }, 500);
  }
});
