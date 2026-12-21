// Aufruf: node test/pruefen.mjs <Adresse> <Kennwort>  (gegen `wrangler dev`, Speicher vorher gefüllt)
const [, , host, tok] = process.argv; const b = `${host}/t/${tok}/`; let bad = 0;
const ok = (n, v) => { if (!v) bad++; console.log(v ? "OK    " : "FEHLER", n); };
const get = (p, o) => fetch(p, { redirect: "manual", ...o });
ok("ohne Kennwort 404", (await get(host + "/")).status === 404 && (await get(`${host}/t/${"x".repeat(24)}/`)).status === 404);
const p = await (await get(b)).text(); ok("Seite nennt App", p.includes("Probe &#38; Co") && p.includes("itms-services://"));
const mc = await get(b + "anmelden"); ok("Profil", mc.headers.get("content-type") === "application/x-apple-aspen-config" && (await mc.text()).includes("Profile Service"));
const post = (x) => get(b + "geraet", { method: "POST", body: Buffer.concat([Buffer.from([0x30, 0x82, 0xff]), Buffer.from(x), Buffer.from([0xfe])]) });
const r = await post("<key>UDID</key>\n<string>00008130-001A2B3C4D5E6F70</string>"); ok("Gerätenummer angenommen, 301", r.status === 301 && r.headers.get("location").endsWith("?ok=1"));
ok("Unsinn abgelehnt", (await post("<key>UDID</key><string>../../x</string>")).headers.get("location").endsWith("?fehler=1"));
const m = await (await get(b + "Probe.plist")).text(); ok("Installationsliste", m.includes(`${b}Probe.ipa`) && m.includes("com.test.probe"));
const i = await get(b + "Probe.ipa"); const buf = Buffer.from(await i.arrayBuffer()); ok("App-Datei aus zwei Teilen", i.headers.get("content-length") === "10" && buf.toString() === "HALLOWELT!");
ok("unbekannte App 404", (await get(b + "Nix.ipa")).status === 404);
process.exit(bad ? 1 : 0);
