/**
 * eBay-Anmeldung für Wiederwert (Paket WW-0098). Zwei kleine Wege, sonst nichts:
 *
 * 1. `GET /ebay/auth`: Annahme-Seite des eBay-RuName. eBay schickt den Nutzer nach der Anmeldung hierher; wir leiten
 *    nur `code`, `state` und `error` an die App weiter (`wiederwert://ebay-auth?...`). Nichts wird gespeichert.
 * 2. `POST /v1/ebay/token`: tauscht den einmaligen Code (oder das Erneuerungs-Zeichen) bei eBay gegen Zeichen.
 *    Dafür braucht es das Geheimnis der App (Cert-ID), das nie in der App liegt. Die Zeichen gehen unverändert an die
 *    App zurück und werden hier weder gespeichert noch protokolliert.
 *
 * Fehlen die eBay-Einstellungen, antworten beide Wege ehrlich „nicht eingerichtet“; die App zeigt dann nichts an.
 */
function json(status: number, body: unknown): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "content-type": "application/json; charset=utf-8", "cache-control": "no-store" },
  });
}

export interface EbayEnv {
  /** App-ID (Client ID) aus dem eBay-Entwicklerkonto. Keine Geheimsache. */
  EBAY_CLIENT_ID?: string;
  /** Cert-ID (Client Secret). Geheimnis: nur per `wrangler secret put EBAY_CERT_ID`. */
  EBAY_CERT_ID?: string;
  /** RuName (eBay-Name der Rücksprung-Adresse). Keine Geheimsache. */
  EBAY_RUNAME?: string;
  /** "sandbox" für die eBay-Testumgebung, sonst echte Umgebung. */
  EBAY_ENV?: string;
  APP_SHARED_SECRET?: string;
  PER_DEVICE?: { limit(opts: { key: string }): Promise<{ success: boolean }> };
}

/** Rechte wie in der App (`EbayConnect.scopes`); beim Erneuern verlangt eBay sie erneut. */
export const EBAY_SCOPES = [
  "https://api.ebay.com/oauth/api_scope/sell.inventory",
  "https://api.ebay.com/oauth/api_scope/sell.account",
];

export const APP_CALLBACK = "wiederwert://ebay-auth";

const MAX_CODE = 2048;
const MAX_REFRESH = 4096;

export function ebayConfigured(env: EbayEnv): boolean {
  return Boolean(env.EBAY_CLIENT_ID?.trim() && env.EBAY_CERT_ID?.trim() && env.EBAY_RUNAME?.trim());
}

export function ebayTokenURL(env: EbayEnv): string {
  return env.EBAY_ENV === "sandbox"
    ? "https://api.sandbox.ebay.com/identity/v1/oauth2/token"
    : "https://api.ebay.com/identity/v1/oauth2/token";
}

/** Annahme-Seite: nur die drei bekannten Angaben, gekürzt, weiter an die App. */
export function handleEbayAuthPage(request: Request, env: EbayEnv): Response {
  if (!env.EBAY_CLIENT_ID?.trim() || !env.EBAY_RUNAME?.trim()) return json(503, { error: "ebay_not_configured", retryable: false });
  const from = new URL(request.url).searchParams;
  const to = new URLSearchParams();
  for (const name of ["code", "state", "error"]) {
    const value = from.get(name);
    if (value) to.set(name, value.slice(0, MAX_CODE));
  }
  if (!to.has("code") && !to.has("error")) to.set("error", "missing_code");
  return new Response(null, { status: 302, headers: { location: `${APP_CALLBACK}?${to.toString()}`, "cache-control": "no-store" } });
}

interface TokenBody {
  grant?: unknown;
  code?: unknown;
  refresh_token?: unknown;
}

type Fetch = (input: string, init: RequestInit) => Promise<Response>;

/** `fetcher` ersetzt in Tests den Aufruf bei eBay. */
export async function handleEbayToken(request: Request, env: EbayEnv, fetcher: Fetch = fetch): Promise<Response> {
  if (env.APP_SHARED_SECRET && request.headers.get("x-app-secret") !== env.APP_SHARED_SECRET) {
    return json(401, { error: "unauthorized" });
  }
  if (!ebayConfigured(env)) return json(503, { error: "ebay_not_configured", retryable: false });
  if (env.PER_DEVICE) {
    const { success } = await env.PER_DEVICE.limit({ key: `ebay:${request.headers.get("x-device-id") ?? "unknown"}` });
    if (!success) return json(429, { error: "rate_limited" });
  }

  let body: TokenBody;
  try {
    body = (await request.json()) as TokenBody;
  } catch {
    return json(400, { error: "invalid_json" });
  }

  const form = new URLSearchParams();
  if (body.grant === "code") {
    if (typeof body.code !== "string" || !body.code || body.code.length > MAX_CODE) return json(400, { error: "invalid_code" });
    form.set("grant_type", "authorization_code");
    form.set("code", body.code);
    form.set("redirect_uri", env.EBAY_RUNAME!.trim());
  } else if (body.grant === "refresh") {
    if (typeof body.refresh_token !== "string" || !body.refresh_token || body.refresh_token.length > MAX_REFRESH) {
      return json(400, { error: "invalid_refresh_token" });
    }
    form.set("grant_type", "refresh_token");
    form.set("refresh_token", body.refresh_token);
    form.set("scope", EBAY_SCOPES.join(" "));
  } else {
    return json(400, { error: "invalid_grant" });
  }

  let answer: Response;
  try {
    answer = await fetcher(ebayTokenURL(env), {
      method: "POST",
      headers: {
        authorization: `Basic ${btoa(`${env.EBAY_CLIENT_ID!.trim()}:${env.EBAY_CERT_ID!.trim()}`)}`,
        "content-type": "application/x-www-form-urlencoded",
      },
      body: form.toString(),
    });
  } catch {
    return json(503, { error: "ebay_unreachable", retryable: true });
  }

  let data: Record<string, unknown>;
  try {
    data = (await answer.json()) as Record<string, unknown>;
  } catch {
    return json(502, { error: "ebay_bad_answer", retryable: true });
  }
  if (!answer.ok) {
    // eBay lehnt ab (Code abgelaufen, schon benutzt, Erneuerung widerrufen): Die App bittet um neue Anmeldung.
    const reason = typeof data.error === "string" ? data.error.slice(0, 60) : "rejected";
    return answer.status >= 500
      ? json(503, { error: "ebay_unavailable", retryable: true })
      : json(400, { error: "ebay_rejected", reason, retryable: false });
  }

  const num = (value: unknown) => (typeof value === "number" && Number.isFinite(value) && value > 0 ? Math.floor(value) : undefined);
  const accessToken = typeof data.access_token === "string" ? data.access_token : "";
  const expiresIn = num(data.expires_in);
  if (!accessToken || expiresIn === undefined) return json(502, { error: "ebay_bad_answer", retryable: true });
  // Nur die Felder, die die App braucht. Beim Erneuern schickt eBay kein neues Erneuerungs-Zeichen: Die App behält ihres.
  const out: Record<string, unknown> = { access_token: accessToken, expires_in: expiresIn };
  if (typeof data.refresh_token === "string" && data.refresh_token) out.refresh_token = data.refresh_token;
  const refreshIn = num(data.refresh_token_expires_in);
  if (refreshIn !== undefined) out.refresh_token_expires_in = refreshIn;
  return json(200, out);
}
