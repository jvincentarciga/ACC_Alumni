import type { Env } from "./types";

const COOKIE_NAME = "ACCALUMNISESSID";
const SESSION_TTL_SECONDS = 12 * 60 * 60;

export interface SessionData {
  accountId?: number;
  accountEmail?: string;
  adminId?: number;
  flash?: Array<{
    type: "error" | "success" | "info" | "warning";
    message: string;
  }>;
  attempts?: Record<string, number[]>;
  [key: string]: unknown;
}

export interface SessionContext {
  id: string;
  hash: string;
  data: SessionData;
  oldHash?: string;
  dirty: boolean;
}

function randomSessionId(): string {
  const bytes = crypto.getRandomValues(new Uint8Array(32));
  const binary = Array.from(bytes, (byte) => String.fromCharCode(byte)).join("");
  return btoa(binary).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/g, "");
}

async function hashSessionId(id: string): Promise<string> {
  const digest = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(id));
  return Array.from(new Uint8Array(digest), (byte) => byte.toString(16).padStart(2, "0")).join("");
}

function cookieValue(request: Request, name: string): string | null {
  const header = request.headers.get("Cookie");
  if (!header) {
    return null;
  }

  for (const cookie of header.split(";")) {
    const separator = cookie.indexOf("=");
    if (separator < 0 || cookie.slice(0, separator).trim() !== name) {
      continue;
    }

    return cookie.slice(separator + 1).trim();
  }

  return null;
}

export async function loadSession(request: Request, env: Env): Promise<SessionContext> {
  const id = cookieValue(request, COOKIE_NAME);
  if (id && /^[A-Za-z0-9_-]{43}$/.test(id)) {
    const hash = await hashSessionId(id);
    const row = await env.DB.prepare(
      "SELECT session_data, expires_at FROM web_sessions WHERE session_hash = ?",
    ).bind(hash).first<{ session_data: string; expires_at: string }>();

    if (row && Date.parse(row.expires_at) > Date.now()) {
      const parsed: unknown = JSON.parse(row.session_data);
      if (parsed && typeof parsed === "object" && !Array.isArray(parsed)) {
        return { id, hash, data: parsed as SessionData, dirty: false };
      }

      throw new Error("Stored session data has an invalid shape.");
    }

    if (row) {
      await env.DB.prepare("DELETE FROM web_sessions WHERE session_hash = ?").bind(hash).run();
    }
  }

  const newId = randomSessionId();
  return { id: newId, hash: await hashSessionId(newId), data: {}, dirty: true };
}

export function rotateSession(session: SessionContext): void {
  session.oldHash = session.hash;
  session.id = randomSessionId();
  session.hash = "";
  session.dirty = true;
}

export function markSessionDirty(session: SessionContext): void {
  session.dirty = true;
}

export async function attachSession(
  response: Response,
  session: SessionContext,
  env: Env,
  request: Request,
): Promise<Response> {
  if (!session.dirty) {
    return response;
  }

  if (session.hash === "") {
    session.hash = await hashSessionId(session.id);
  }

  const expiresAt = new Date(Date.now() + SESSION_TTL_SECONDS * 1000).toISOString();
  await env.DB.prepare(
    `INSERT INTO web_sessions (session_hash, session_data, expires_at, updated_at)
     VALUES (?, ?, ?, CURRENT_TIMESTAMP)
     ON CONFLICT(session_hash) DO UPDATE SET
       session_data = excluded.session_data,
       expires_at = excluded.expires_at,
       updated_at = CURRENT_TIMESTAMP`,
  ).bind(session.hash, JSON.stringify(session.data), expiresAt).run();

  if (session.oldHash) {
    await env.DB.prepare("DELETE FROM web_sessions WHERE session_hash = ?").bind(session.oldHash).run();
  }

  const headers = new Headers(response.headers);
  const secure = new URL(request.url).protocol === "https:" ? "; Secure" : "";
  headers.append(
    "Set-Cookie",
    `${COOKIE_NAME}=${session.id}; Path=/; HttpOnly; SameSite=Lax; Max-Age=${SESSION_TTL_SECONDS}${secure}`,
  );

  return new Response(response.body, {
    status: response.status,
    statusText: response.statusText,
    headers,
  });
}
