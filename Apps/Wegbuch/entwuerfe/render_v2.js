// Rendert alle Varianten im Empfehlungs-Stil (oder Stil-Index argv[2]) nach bilder/, plus Graustufen-Gegenüberstellung.
// Aufruf: node render_v2.js [stilIndex] [zielordner]
const { chromium } = require('playwright');
const fs = require('fs'), path = require('path');
const d = JSON.parse(fs.readFileSync(path.join(__dirname, 'entwuerfe_roh.json'), 'utf8'));
const si = process.argv[2] !== undefined ? +process.argv[2] : d.stile.findIndex(s => s.marke === 'empfehlung');
const out = process.argv[3] || path.join(__dirname, 'bilder');
const st = d.stile[si];
const vars = Object.entries(st.vars).map(([k, v]) => `${k}:${v}`).join(';');
const page0 = (body, w) => `<!doctype html><html><head><meta charset="utf-8">${st.fonts}<style>:root{${vars}}body{margin:0;width:${w}px;background:#888;display:flex;gap:20px}</style></head><body>${body}</body></html>`;
(async () => {
  fs.mkdirSync(out, { recursive: true });
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 1 });
  for (const bs of d.bildschirme) {
    for (const [i, v] of bs.varianten.entries()) {
      await p.setViewportSize({ width: 390, height: 844 });
      await p.setContent(page0(v.html, 390), { waitUntil: 'networkidle' });
      await p.evaluate(() => document.fonts.ready);
      await p.screenshot({ path: path.join(out, `${bs.key}-${i + 1}.jpg`), type: 'jpeg', quality: 70 });
    }
    if (process.argv[3]) continue;
    const mf = bs.varianten.find(v => v.marke === 'marktfuehrer'), p1 = bs.varianten.find(v => v.marke === 'empfehlung');
    const lab = t => `<div style="position:absolute;top:0;left:0;background:#000;color:#fff;font:700 14px sans-serif;padding:4px 8px;z-index:9">${t}</div>`;
    const body = `<div style="position:relative;filter:grayscale(1)">${lab('A')}${p1.html}</div><div style="position:relative;filter:grayscale(1)">${lab('B')}${mf.html}</div>`;
    await p.setViewportSize({ width: 800, height: 844 });
    await p.setContent(page0(body, 800), { waitUntil: 'networkidle' });
    await p.evaluate(() => document.fonts.ready);
    await p.screenshot({ path: path.join(out, `${bs.key}-grau-platz1-vs-marktfuehrer.jpg`), type: 'jpeg', quality: 70 });
  }
  await b.close();
})();
