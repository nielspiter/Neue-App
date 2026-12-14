// Runde 2: rendert alle Varianten im Empfehlungs-Stil nach bilder/<bildschirm>-<n>.jpg (390×844, Faktor 1),
// die Grundstile am Start als bilder/stil-<key>.jpg und stile-monat.jpg, und füllt astra-eingabe-v2/ (gemischt, ohne Empfehlung).
// Aufruf: python3 gen.py && node render.js   (optional: node render.js <bildschirm> | stile | astra)
const { chromium } = require('playwright');
const fs = require('fs'), path = require('path');
const d = JSON.parse(fs.readFileSync(path.join(__dirname, 'entwuerfe.json'), 'utf8'));
const out = path.join(__dirname, 'bilder');
const astra = path.join(__dirname, 'astra-eingabe-v2');
const ei = d.stile.findIndex(s => s.marke === 'empfehlung');
const vars = v => Object.entries(v).map(([k, x]) => `${k}:${x}`).join(';');
const allFonts = d.stile.map(s => s.fonts).join('');
const page = (body, w, rootVars) => `<!doctype html><html><head><meta charset="utf-8">${allFonts}<style>:root{${rootVars}}body{margin:0;width:${w}px;background:#C9CDD3;display:flex;gap:20px}</style></head><body>${body}</body></html>`;
const only = process.argv[2];
// feste, gemischte Reihenfolge für Astra (Variante 2..5 → Nummer 1..4), je Bildschirm anders
const MIX = { monat: [3, 5, 2, 4], tippen: [4, 2, 5, 3], bon: [5, 3, 4, 2], buchungen: [3, 4, 2, 5], toepfe: [4, 5, 3, 2], fix: [5, 2, 4, 3], profil: [3, 2, 5, 4] };
const STILMIX = [2, 0, 3, 1]; // stil-A..D = Index in d.stile
(async () => {
  fs.mkdirSync(out, { recursive: true });
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 1 });
  const shot = async (html, w, file) => {
    await p.setViewportSize({ width: w, height: 844 });
    await p.setContent(html, { waitUntil: 'networkidle' });
    await p.evaluate(() => document.fonts.ready);
    await p.screenshot({ path: file, type: 'jpeg', quality: 86 });
  };
  const ev = vars(d.stile[ei].vars);
  for (const bs of d.bildschirme) {
    if (only && only !== bs.key) continue;
    for (const [i, v] of bs.varianten.entries()) await shot(page(v.html, 390, ev), 390, path.join(out, `${bs.key}-${i + 1}.jpg`));
  }
  if (!only || only === 'stile' || only === 'astra') {
    const start = d.bildschirme[0].varianten.find(v => v.marke === 'empfehlung');
    for (const [i, s] of d.stile.entries()) await shot(page(start.html, 390, vars(s.vars)), 390, path.join(out, `stil-${s.key}.jpg`));
    const body = d.stile.map((s, i) => `<div style="${vars(s.vars)};position:relative">${start.html.replace(/mon2/g, 'mon2s' + i)}<div style="position:absolute;left:8px;top:8px;background:#15171C;color:#fff;font:600 12px sans-serif;padding:3px 8px;border-radius:99px">${s.name}</div></div>`).join('');
    await shot(page(body, 390 * 4 + 60, ev), 390 * 4 + 60, path.join(out, 'stile-monat.jpg'));
  }
  if (!only || only === 'astra') {
    fs.mkdirSync(astra, { recursive: true });
    for (const f of fs.readdirSync(astra)) if (f.endsWith('.jpg')) fs.unlinkSync(path.join(astra, f));
    for (const bs of d.bildschirme) MIX[bs.key].forEach((vn, k) => fs.copyFileSync(path.join(out, `${bs.key}-${vn}.jpg`), path.join(astra, `${bs.key}-${k + 1}.jpg`)));
    STILMIX.forEach((si, k) => fs.copyFileSync(path.join(out, `stil-${d.stile[si].key}.jpg`), path.join(astra, `stil-${'ABCD'[k]}.jpg`)));
  }
  await b.close();
})();
