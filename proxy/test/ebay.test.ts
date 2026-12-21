import { test } from "node:test";
import assert from "node:assert/strict";
import { APP_CALLBACK, EBAY_SCOPES, handleEbayAuthPage, handleEbayToken, type EbayEnv } from "../src/ebay.ts";
import worker, { type Env } from "../src/index.ts";

const env: EbayEnv = { EBAY_CLIENT_ID: "app-id", EBAY_CERT_ID: "cert", EBAY_RUNAME: "Ru-Name", APP_SHARED_SECRET: "s3cret" };

function tokenReq(body: unknown, secret = "s3cret") {
  return new Request("https://x/v1/ebay/token", { method: "POST", headers: { "x-app-secret": secret }, body: JSON.stringify(body) });
}

function fakeEbay(status: number, reply: unknown) {
  const calls: { url: string; init: RequestInit }[] = [];
  const fetcher = async (url: string, init: RequestInit) => {
    calls.push({ url, init });
    return new Response(JSON.stringify(reply), { status, headers: { "content-type": "application/json" } });
  };
  return { calls, fetcher };
}

test("ebay: ohne Einstellungen ehrlich 'nicht eingerichtet', kein Aufruf bei eBay", async () => {
  const { calls, fetcher } = fakeEbay(200, {});
  const res = await handleEbayToken(tokenReq({ grant: "code", code: "c" }), { APP_SHARED_SECRET: "s3cret" }, fetcher);
  assert.equal(res.status, 503);
  assert.deepEqual(await res.json(), { error: "ebay_not_configured", retryable: false });
  assert.equal(calls.length, 0);
  const page = handleEbayAuthPage(new Request("https://x/ebay/auth?code=c&state=s"), {});
  assert.equal(page.status, 503);
});

test("ebay: falsches App-Geheimnis wird abgewiesen", async () => {
  const { calls, fetcher } = fakeEbay(200, {});
  const res = await handleEbayToken(tokenReq({ grant: "code", code: "c" }, "nope"), env, fetcher);
  assert.equal(res.status, 401);
  assert.equal(calls.length, 0);
});

test("ebay: Code-Tausch schickt App-ID und Cert-ID nur an eBay und gibt nur die nötigen Felder zurück", async () => {
  const { calls, fetcher } = fakeEbay(200, {
    access_token: "A", expires_in: 7200, refresh_token: "R", refresh_token_expires_in: 47304000, token_type: "User Access Token", extra: "x",
  });
  const res = await handleEbayToken(tokenReq({ grant: "code", code: "v^1.1#abc" }), env, fetcher);
  assert.equal(res.status, 200);
  assert.equal(res.headers.get("cache-control"), "no-store");
  assert.deepEqual(await res.json(), { access_token: "A", expires_in: 7200, refresh_token: "R", refresh_token_expires_in: 47304000 });
  assert.equal(calls.length, 1);
  assert.equal(calls[0].url, "https://api.ebay.com/identity/v1/oauth2/token");
  const headers = calls[0].init.headers as Record<string, string>;
  assert.equal(headers.authorization, `Basic ${btoa("app-id:cert")}`);
  const form = new URLSearchParams(String(calls[0].init.body));
  assert.equal(form.get("grant_type"), "authorization_code");
  assert.equal(form.get("code"), "v^1.1#abc");
  assert.equal(form.get("redirect_uri"), "Ru-Name");
});

test("ebay: Erneuern mit denselben Rechten wie die App, Testumgebung wählbar", async () => {
  const { calls, fetcher } = fakeEbay(200, { access_token: "A2", expires_in: 7200 });
  const res = await handleEbayToken(tokenReq({ grant: "refresh", refresh_token: "R" }), { ...env, EBAY_ENV: "sandbox" }, fetcher);
  assert.equal(res.status, 200);
  assert.deepEqual(await res.json(), { access_token: "A2", expires_in: 7200 });
  assert.equal(calls[0].url, "https://api.sandbox.ebay.com/identity/v1/oauth2/token");
  const form = new URLSearchParams(String(calls[0].init.body));
  assert.equal(form.get("grant_type"), "refresh_token");
  assert.equal(form.get("refresh_token"), "R");
  assert.equal(form.get("scope"), EBAY_SCOPES.join(" "));
});

test("ebay: Ablehnung, Ausfall und unbrauchbare Anfragen", async () => {
  const rejected = await handleEbayToken(tokenReq({ grant: "code", code: "alt" }), env, fakeEbay(400, { error: "invalid_grant" }).fetcher);
  assert.equal(rejected.status, 400);
  assert.deepEqual(await rejected.json(), { error: "ebay_rejected", reason: "invalid_grant", retryable: false });

  const down = await handleEbayToken(tokenReq({ grant: "code", code: "c" }), env, fakeEbay(500, {}).fetcher);
  assert.equal(down.status, 503);

  const offline = await handleEbayToken(tokenReq({ grant: "code", code: "c" }), env, async () => { throw new Error("offline"); });
  assert.equal(offline.status, 503);

  const empty = await handleEbayToken(tokenReq({ grant: "code", code: "c" }), env, fakeEbay(200, { expires_in: 7200 }).fetcher);
  assert.equal(empty.status, 502);

  for (const body of [{ grant: "code" }, { grant: "refresh" }, { grant: "password", code: "c" }, { grant: "code", code: "x".repeat(3000) }]) {
    const { calls, fetcher } = fakeEbay(200, {});
    const res = await handleEbayToken(tokenReq(body), env, fetcher);
    assert.equal(res.status, 400, JSON.stringify(body).slice(0, 40));
    assert.equal(calls.length, 0);
  }
});

test("ebay: Annahme-Seite leitet nur code, state und error an die App weiter", () => {
  const res = handleEbayAuthPage(new Request("https://x/ebay/auth?code=v%5E1%23c&state=s1&expires_in=299&evil=1"), env);
  assert.equal(res.status, 302);
  const location = res.headers.get("location")!;
  assert.ok(location.startsWith(`${APP_CALLBACK}?`));
  const params = new URL(location).searchParams;
  assert.equal(params.get("code"), "v^1#c");
  assert.equal(params.get("state"), "s1");
  assert.equal(params.get("evil"), null);
  assert.equal(params.get("expires_in"), null);

  const declined = new URL(handleEbayAuthPage(new Request("https://x/ebay/auth?state=s1"), env).headers.get("location")!).searchParams;
  assert.equal(declined.get("error"), "missing_code");
});

test("ebay: Wege sind im Vermittler eingehängt", async () => {
  const base: Env = { PROVIDER: "openai", OPENAI_MODEL: "x", ANTHROPIC_MODEL: "y" };
  const token = await worker.fetch(new Request("https://x/v1/ebay/token", { method: "POST", body: "{}" }), base);
  assert.equal(token.status, 503);
  const page = await worker.fetch(new Request("https://x/ebay/auth?code=c"), base);
  assert.equal(page.status, 503);
});
