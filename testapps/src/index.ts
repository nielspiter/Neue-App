/**
 * Private Installationsseite für Testfassungen der Apps (Inhaber 22.12.2026: Apps testen ohne TestFlight).
 * Alles liegt unter /t/<Kennwort>/; ohne Kennwort antwortet der Dienst mit 404. Eigener Dienst, getrennt vom KI-Vermittler.
 * Gespeichert werden nur die App-Dateien und, bis zur Registrierung bei Apple (höchstens 2 Tage), die Gerätenummer
 * des iPhones, die der Inhaber selbst über das Profil schickt.
 */
export interface Env { TOKEN?: string; DATEN: KVNamespace }
interface Meta { name: string; bundle: string; version: string; bytes: number; teile: number; zeit: string }

const HEAD = { "cache-control": "no-store", "x-robots-tag": "noindex", "referrer-policy": "no-referrer" };
const esc = (s: string) => s.replace(/[&<>"']/g, (c) => `&#${c.charCodeAt(0)};`);
const page = (body: string) => new Response(`<!doctype html><html lang="de"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><meta name="robots" content="noindex"><title>Meine Test-Apps</title><style>
:root{color-scheme:light dark;--bg:#f4f5f7;--card:#fff;--text:#14161a;--soft:#6a707a;--line:#e6e8ec;--blue:#0a66e8}
@media(prefers-color-scheme:dark){:root{--bg:#0f1114;--card:#1a1d22;--text:#f2f3f5;--soft:#a0a6b0;--line:#2a2e35;--blue:#4b94ff}}
body{margin:0;background:var(--bg);color:var(--text);font:17px/1.45 -apple-system,system-ui,sans-serif}main{max-width:560px;margin:auto;padding:28px 16px 60px}
h1{font-size:30px;margin:0 0 6px}p{margin:0 0 16px;color:var(--soft)}.box{background:var(--card);border-radius:18px;padding:16px;margin:0 0 16px}
.row{display:flex;align-items:center;gap:12px;padding:12px 0;border-top:1px solid var(--line)}.row:first-child{border:0}.row img{width:52px;height:52px;border-radius:12px}.row div{flex:1;min-width:0}.row small{color:var(--soft);display:block}
a.b{background:var(--blue);color:#fff;text-decoration:none;border-radius:99px;padding:9px 16px;font-weight:600;white-space:nowrap}ol{padding-left:22px;margin:0 0 16px}li{margin:6px 0}
</style><main>${body}</main></html>`, { headers: { ...HEAD, "content-type": "text/html; charset=utf-8" } });

const plist = (inner: string) => `<?xml version="1.0" encoding="UTF-8"?>\n<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">\n<plist version="1.0">${inner}</plist>`;

export function profile(base: string): string {
  return plist(`<dict><key>PayloadContent</key><dict><key>URL</key><string>${base}geraet</string><key>DeviceAttributes</key><array><string>UDID</string><string>PRODUCT</string><string>VERSION</string></array></dict><key>PayloadOrganization</key><string>Eigene Test-Apps</string><key>PayloadDisplayName</key><string>Dieses iPhone für Test-Apps anmelden</string><key>PayloadDescription</key><string>Schickt einmalig die Gerätenummer dieses iPhones, damit Test-Apps darauf laufen dürfen. Danach bleibt kein Profil auf dem iPhone.</string><key>PayloadVersion</key><integer>1</integer><key>PayloadUUID</key><string>6D0D1F3A-52C1-4B8E-9C0B-2B7E5E0E8A11</string><key>PayloadIdentifier</key><string>com.nielspiter.testapps.anmelden</string><key>PayloadType</key><string>Profile Service</string></dict>`);
}

export function udidFrom(raw: string): string | undefined {
  const id = /<key>UDID<\/key>\s*<string>([0-9A-Fa-f-]{25,40})<\/string>/.exec(raw)?.[1];
  return id && /^([0-9a-fA-F]{40}|[0-9A-Fa-f]{8}-[0-9A-Fa-f]{16})$/.test(id) ? id : undefined;
}

async function same(a: string, b: string): Promise<boolean> {
  const h = async (s: string) => new Uint8Array(await crypto.subtle.digest("SHA-256", new TextEncoder().encode(s)));
  const [x, y] = [await h(a), await h(b)];
  return x.every((v, i) => v === y[i]);
}

export default {
  async fetch(request: Request, env: Env): Promise<Response> {
    const url = new URL(request.url);
    const m = /^\/t\/([A-Za-z0-9]{24,80})\/(.*)$/.exec(url.pathname);
    if (!m || !env.TOKEN || !(await same(m[1]!, env.TOKEN))) return new Response("Nicht gefunden", { status: 404, headers: HEAD });
    const base = `${url.origin}/t/${m[1]}/`, path = m[2]!;

    if (path === "geraet" && request.method === "POST") {
      const body = new Uint8Array(await request.arrayBuffer());
      const id = body.length < 100_000 ? udidFrom(new TextDecoder("latin1").decode(body)) : undefined;
      if (id) await env.DATEN.put(`geraet:${id}`, "neu", { expirationTtl: 172_800 });
      // iOS verlangt hier genau 301.
      return new Response(null, { status: 301, headers: { ...HEAD, location: base + (id ? "?ok=1" : "?fehler=1") } });
    }
    if (request.method !== "GET" && request.method !== "HEAD") return new Response("Nicht erlaubt", { status: 405, headers: HEAD });
    if (path === "anmelden") return new Response(profile(base), { headers: { ...HEAD, "content-type": "application/x-apple-aspen-config", "content-disposition": 'attachment; filename="anmelden.mobileconfig"' } });

    const file = /^([A-Za-z0-9]{1,40})\.(plist|ipa|png)$/.exec(path);
    if (file) {
      const [, id, kind] = file;
      if (kind === "png") {
        const icon = await env.DATEN.get(`icon:${id}`, "stream");
        return icon ? new Response(icon, { headers: { ...HEAD, "content-type": "image/png" } }) : new Response(null, { status: 404 });
      }
      const { metadata: meta } = await env.DATEN.getWithMetadata<Meta>(`app:${id}`);
      if (!meta) return new Response("Nicht gefunden", { status: 404, headers: HEAD });
      if (kind === "plist") return new Response(plist(`<dict><key>items</key><array><dict><key>assets</key><array><dict><key>kind</key><string>software-package</string><key>url</key><string>${base}${id}.ipa</string></dict><dict><key>kind</key><string>display-image</string><key>url</key><string>${base}${id}.png</string></dict></array><key>metadata</key><dict><key>bundle-identifier</key><string>${esc(meta.bundle)}</string><key>bundle-version</key><string>${esc(meta.version)}</string><key>kind</key><string>software</string><key>title</key><string>${esc(meta.name)}</string></dict></dict></array></dict>`), { headers: { ...HEAD, "content-type": "text/xml; charset=utf-8" } });
      const headers = { ...HEAD, "content-type": "application/octet-stream", "content-length": String(meta.bytes) };
      if (request.method === "HEAD") return new Response(null, { headers });
      const { readable, writable } = new FixedLengthStream(meta.bytes);
      (async () => {
        for (let i = 0; i < meta.teile; i++) {
          const part = await env.DATEN.get(`ipa:${id}:${meta.zeit}:${i}`, "stream");
          if (!part) { await writable.abort("Teil fehlt"); return; }
          await part.pipeTo(writable, { preventClose: true });
        }
        await writable.close();
      })().catch(() => {});
      return new Response(readable, { headers });
    }
    if (path !== "") return new Response("Nicht gefunden", { status: 404, headers: HEAD });

    const apps = (await env.DATEN.list<Meta>({ prefix: "app:" })).keys.filter((k) => k.metadata);
    const angemeldet = url.searchParams.has("ok");
    const rows = apps.sort((a, b) => a.metadata!.name.localeCompare(b.metadata!.name, "de")).map((k) => {
      const id = k.name.slice(4), meta = k.metadata!;
      return `<div class="row"><img src="${id}.png" alt=""><div><b>${esc(meta.name)}</b><small>${esc(meta.zeit.slice(0, 10))} · ${Math.max(1, Math.round(meta.bytes / 1e6))} MB</small></div><a class="b" href="itms-services://?action=download-manifest&amp;url=${encodeURIComponent(`${base}${id}.plist`)}">Installieren</a></div>`;
    }).join("");
    return page(`<h1>Meine Test-Apps</h1>${angemeldet ? `<div class="box"><b>Ihr iPhone ist angemeldet.</b><p style="margin:6px 0 0">Die Apps werden jetzt dafür gebaut und erscheinen hier nach und nach.</p></div>` : ""}${url.searchParams.has("fehler") ? `<div class="box"><b>Die Anmeldung hat nicht geklappt.</b><p style="margin:6px 0 0">Bitte noch einmal auf „iPhone anmelden“ tippen.</p></div>` : ""}
${apps.length ? `<p>Auf „Installieren“ tippen, dann im Fenster noch einmal „Installieren“.</p><div class="box">${rows}</div>` : angemeldet ? "" : `<p>Einmal anmelden, danach erscheinen hier alle Apps zum Installieren.</p>`}
${angemeldet ? "" : `<div class="box"><b>${apps.length ? "Neues iPhone anmelden" : "So geht es"}</b><ol><li>Diese Seite in <b>Safari auf dem iPhone</b> öffnen.</li><li>Auf „iPhone anmelden“ tippen, dann „Zulassen“.</li><li>Die App <b>Einstellungen</b> öffnen, ganz oben „Profil geladen“ antippen.</li><li>Oben rechts „Installieren“ antippen und bestätigen.</li></ol><a class="b" href="anmelden">iPhone anmelden</a></div>`}`);
  },
};
