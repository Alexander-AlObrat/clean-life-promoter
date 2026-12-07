// supabase/functions/admin-users/index.ts
// Account management for the admin portal. The service-role key lives ONLY
// here (Supabase injects SUPABASE_SERVICE_ROLE_KEY); it never reaches the app
// or the browser.
//
// Deploy:  supabase functions deploy admin-users
//
// Body (JSON):
//   { action: "create",       full_name, phone?, email?, password, role?, ...profileFields }
//   { action: "set_password", profile_id, password }      // creates the login if missing
//   { action: "set_active",   profile_id, active }
//
// Promoters log in with their phone number: the app maps it to the e-mail
// `<digits>@phone.cleanlife.app` (keep in sync with app/lib/core/auth/auth_service.dart).
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.49.1";

const PHONE_DOMAIN = "phone.cleanlife.app";
const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), { status, headers: { ...cors, "Content-Type": "application/json" } });

const phoneToEmail = (phone: string) => `${phone.replace(/\D/g, "")}@${PHONE_DOMAIN}`;

const PROFILE_FIELDS = [
  "full_name", "phone", "role", "city", "supervisor_id", "supervisor_name", "supervisor_notes",
  "advance_limit", "wallet_balance", "min_bal_for_advance", "shifts", "late_grace_min",
  "daily_target", "biometric_required", "performance_rating",
];

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return json({ ok: true });
  if (req.method !== "POST") return json({ error: "METHOD_NOT_ALLOWED" }, 405);

  const url = Deno.env.get("SUPABASE_URL")!;
  const service = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
  const admin = createClient(url, service, { auth: { persistSession: false } });

  // 1. Identify the caller from their JWT and check their role
  const jwt = (req.headers.get("Authorization") ?? "").replace(/^Bearer\s+/i, "");
  const { data: caller, error: callerErr } = await admin.auth.getUser(jwt);
  if (callerErr || !caller?.user) return json({ error: "UNAUTHORIZED" }, 401);

  const { data: me } = await admin.from("profiles")
    .select("id, role, active").eq("auth_user_id", caller.user.id).maybeSingle();
  if (!me || me.active === false || !["admin", "hr"].includes(me.role)) {
    return json({ error: "FORBIDDEN" }, 403);
  }

  let body: Record<string, any>;
  try { body = await req.json(); } catch { return json({ error: "BAD_JSON" }, 400); }

  const password: string | undefined = body.password;
  if (password !== undefined && (typeof password !== "string" || password.length < 6)) {
    return json({ error: "WEAK_PASSWORD" }, 400);
  }

  try {
    switch (body.action) {
      case "create": {
        const role = body.role ?? "promoter";
        if (role !== "promoter" && me.role !== "admin") return json({ error: "ONLY_ADMIN_CREATES_STAFF" }, 403);
        if (!body.full_name || !password) return json({ error: "MISSING_FIELDS" }, 400);
        const email = role === "promoter"
          ? (body.phone ? phoneToEmail(body.phone) : null)
          : (body.email ?? (body.phone ? phoneToEmail(body.phone) : null));
        if (!email) return json({ error: "PHONE_OR_EMAIL_REQUIRED" }, 400);

        const { data: created, error } = await admin.auth.admin.createUser({
          email, password, email_confirm: true,
          user_metadata: { full_name: body.full_name },
        });
        if (error) return json({ error: error.message.includes("already") ? "ACCOUNT_EXISTS" : error.message }, 400);

        const profile: Record<string, unknown> = { auth_user_id: created.user.id, email, must_change_password: true };
        for (const k of PROFILE_FIELDS) if (body[k] !== undefined) profile[k] = body[k];
        profile.role = role;
        const { data: row, error: pErr } = await admin.from("profiles").insert(profile).select().single();
        if (pErr) {
          await admin.auth.admin.deleteUser(created.user.id);   // keep things consistent
          return json({ error: pErr.message }, 400);
        }
        await admin.from("audit_log").insert({ actor: me.id, action: "account_create", entity: "profiles", entity_id: row.id });
        return json({ ok: true, profile: row });
      }

      case "set_password": {
        if (!body.profile_id || !password) return json({ error: "MISSING_FIELDS" }, 400);
        const { data: p } = await admin.from("profiles").select("*").eq("id", body.profile_id).single();
        if (!p) return json({ error: "NOT_FOUND" }, 404);
        if (p.role !== "promoter" && me.role !== "admin") return json({ error: "FORBIDDEN" }, 403);

        if (p.auth_user_id) {
          const { error } = await admin.auth.admin.updateUserById(p.auth_user_id, { password });
          if (error) return json({ error: error.message }, 400);
        } else {
          // legacy v1 profile without a login: create it now
          const email = p.email ?? (p.phone ? phoneToEmail(p.phone) : null);
          if (!email) return json({ error: "PHONE_OR_EMAIL_REQUIRED" }, 400);
          const { data: created, error } = await admin.auth.admin.createUser({ email, password, email_confirm: true });
          if (error) return json({ error: error.message.includes("already") ? "ACCOUNT_EXISTS" : error.message }, 400);
          await admin.from("profiles").update({ auth_user_id: created.user.id, email }).eq("id", p.id);
        }
        await admin.from("profiles").update({ must_change_password: true }).eq("id", p.id);
        await admin.from("audit_log").insert({ actor: me.id, action: "password_reset", entity: "profiles", entity_id: p.id });
        return json({ ok: true });
      }

      case "set_active": {
        if (!body.profile_id || typeof body.active !== "boolean") return json({ error: "MISSING_FIELDS" }, 400);
        const { data: p } = await admin.from("profiles").select("id, auth_user_id, role").eq("id", body.profile_id).single();
        if (!p) return json({ error: "NOT_FOUND" }, 404);
        if (p.role !== "promoter" && me.role !== "admin") return json({ error: "FORBIDDEN" }, 403);
        await admin.from("profiles").update({ active: body.active }).eq("id", p.id);
        if (p.auth_user_id) {
          // banning revokes refresh tokens => the app is logged out at next sync
          await admin.auth.admin.updateUserById(p.auth_user_id, { ban_duration: body.active ? "none" : "876000h" });
        }
        await admin.from("audit_log").insert({ actor: me.id, action: body.active ? "account_enable" : "account_disable", entity: "profiles", entity_id: p.id });
        return json({ ok: true });
      }

      default:
        return json({ error: "UNKNOWN_ACTION" }, 400);
    }
  } catch (e) {
    return json({ error: String((e as Error).message ?? e) }, 500);
  }
});
