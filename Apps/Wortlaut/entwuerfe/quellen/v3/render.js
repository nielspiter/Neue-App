const { chromium } = require("playwright");
const fs = require("fs");
const OUT = process.env.OUT || "/home/user/Neue-App/Apps/Wortlaut/entwuerfe/bilder-v3";
const S = require("./screens.js");
const T = require("./themes.js");
const only = process.argv[2];
(async () => {
  fs.mkdirSync(OUT, { recursive: true });
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 1600, height: 1000 }, deviceScaleFactor: 1 });
  await p.goto("file:///home/user/Neue-App/Apps/Wortlaut/entwuerfe/auswahl.html", { waitUntil: "networkidle" });
  await p.evaluate(() => document.documentElement.classList.add("render"));
  await p.evaluate(() => document.fonts.ready);
  console.log("fonts:", await p.evaluate(() => ["Commissioner", "Gantari", "Michroma", "Anybody", "Libre Caslon Display", "Permanent Marker", "Work Sans", "Red Hat Mono", "Familjen Grotesk", "Inter"].map(f => f + "=" + document.fonts.check(`16px "${f}"`)).join(" ")));
  const shot = async (sel, file, gray) => {
    const el = await p.$(sel);
    await el.scrollIntoViewIfNeeded();
    if (gray) await p.evaluate(s => document.querySelector(s).style.filter = "grayscale(1)", sel);
    let q = 80, buf;
    do { buf = await el.screenshot({ type: "jpeg", quality: q }); q -= 8; } while (buf.length > 148000 && q > 30);
    fs.writeFileSync(`${OUT}/${file}`, buf);
    if (gray) await p.evaluate(s => document.querySelector(s).style.filter = "", sel);
    return buf.length;
  };
  const setStil = async id => { await p.evaluate(id => { document.querySelector(`.sw[data-stil="${id}"]`).click(); }, id); await p.waitForTimeout(150); };
  const rec = T.find(t => t.marke === "empfehlung");
  await setStil(rec.id);
  let max = 0;
  for (const s of S) {
    for (let i = 1; i <= 5; i++) {
      if (only && only !== s.kurz) continue;
      const n = `${s.nr}-${s.kurz}-v${i}`;
      max = Math.max(max, await shot(`[data-shot="${n}"]`, `${n}.jpg`));
    }
    if (only) continue;
    await shot(`[data-shot="${s.nr}-${s.kurz}-v1"]`, `grau-${s.nr}-${s.kurz}-otter.jpg`, true);
    await shot(`[data-shot="${s.nr}-${s.kurz}-v${s.empf}"]`, `grau-${s.nr}-${s.kurz}-platz1.jpg`, true);
  }
  if (!only) for (const t of T) {
    await setStil(t.id);
    const s = S[0];
    max = Math.max(max, await shot(`[data-shot="${s.nr}-${s.kurz}-v${s.empf}"]`, `stil-${t.id}.jpg`));
  }
  console.log("max bytes", max);
  await b.close();
})();
