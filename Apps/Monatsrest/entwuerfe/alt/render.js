// Rendert alle Varianten im Empfehlungs-Stil nach bilder/, dazu Stil-Vergleich (Start) und Graustufen Platz 1 vs. Marktführer.
// Aufruf: node render.js   (vorher python3 gen.py)
const { chromium } = require('playwright');
const fs = require('fs'), path = require('path');
const d = JSON.parse(fs.readFileSync(path.join(__dirname, 'entwuerfe.json'), 'utf8'));
const out = path.join(__dirname, 'bilder');
const ei = d.stile.findIndex(s => s.marke === 'empfehlung');
const vars = s => Object.entries(s.vars).map(([k, v]) => `${k}:${v}`).join(';');
const allFonts = d.stile.map(s => s.fonts).join('');
const page = (body, w, rootVars) => `<!doctype html><html><head><meta charset="utf-8">${allFonts}<style>:root{${rootVars}}body{margin:0;width:${w}px;background:#8A8A8A;display:flex;gap:20px}</style></head><body>${body}</body></html>`;
const only = process.argv[2];
(async () => {
  fs.mkdirSync(out, { recursive: true });
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 1 });
  const shot = async (html, w, file) => {
    await p.setViewportSize({ width: w, height: 844 });
    await p.setContent(html, { waitUntil: 'networkidle' });
    await p.evaluate(() => document.fonts.ready);
    await p.screenshot({ path: path.join(out, file), type: 'jpeg', quality: 82 });
  };
  const ev = vars(d.stile[ei]);
  for (const bs of d.bildschirme) {
    if (only && only !== bs.key && only !== 'stile') continue;
    if (only !== 'stile') {
      for (const [i, v] of bs.varianten.entries()) await shot(page(v.html, 390, ev), 390, `${bs.key}-${i + 1}.jpg`);
      const mf = bs.varianten.find(v => v.marke === 'marktfuehrer'), p1 = bs.varianten.find(v => v.marke === 'empfehlung');
      const lab = t => `<div style="position:absolute;top:0;left:0;background:#000;color:#fff;font:700 14px sans-serif;padding:4px 8px;z-index:9">${t}</div>`;
      const body = `<div style="position:relative;filter:grayscale(1)">${lab('A')}${p1.html}</div><div style="position:relative;filter:grayscale(1)">${lab('B')}${mf.html}</div>`;
      await shot(page(body, 800, ev), 800, `${bs.key}-grau-platz1-vs-marktfuehrer.jpg`);
    }
  }
  if (!only || only === 'stile') {
    const start = d.bildschirme[0].varianten.find(v => v.marke === 'empfehlung');
    const body = d.stile.map((s, i) => `<div style="${vars(s)};position:relative">${start.html.replace(/mon2/g, 'mon2s' + i)}<div style="position:absolute;left:0;bottom:0;background:#000;color:#fff;font:700 13px sans-serif;padding:3px 8px">${s.name}${s.marke ? ' · Empfehlung' : ''}</div></div>`).join('');
    await shot(page(body, 390 * 5 + 80, ev), 390 * 5 + 80, 'stile-monat.jpg');
  }
  await b.close();
})();
