// Rendert alle Varianten aus entwuerfe.json im Empfehlungs-Stil nach bilder/<bildschirm>-<n>.jpg,
// dazu bilder/stile.jpg (Start-Platz-1 in allen Grundstilen) und je Bildschirm
// bilder/<bildschirm>-grau-platz1-vs-marktfuehrer.jpg (Graustufen, A = Platz 1, B = Marktführer, ohne Namen).
// Aufruf: node render.js [stilIndex]
const { chromium } = require('playwright');
const fs = require('fs'), path = require('path');
const d = JSON.parse(fs.readFileSync(path.join(__dirname, 'entwuerfe.json'), 'utf8'));
const KEYS = ['garage', 'rundgang', 'bericht', 'menue', 'berichte', 'fin', 'profil'];
const si = process.argv[2] !== undefined ? +process.argv[2] : d.stile.findIndex(s => s.marke === 'empfehlung');
const out = path.join(__dirname, 'bilder');
const vars = st => Object.entries(st.vars).map(([k, v]) => `${k}:${v}`).join(';');
const page0 = (st, body, w, h) => `<!doctype html><html><head><meta charset="utf-8">${st.fonts}<style>:root{${vars(st)}}` +
  `body{margin:0;width:${w}px;height:${h}px;background:#7d7d7d;display:flex;gap:20px;align-items:flex-start}</style></head><body>${body}</body></html>`;
const lab = t => `<div style="position:absolute;top:0;left:0;background:#000;color:#fff;font:700 15px sans-serif;padding:4px 9px;z-index:9">${t}</div>`;

async function load(p, html) {
  try { await p.setContent(html, { waitUntil: 'networkidle', timeout: 15000 }); }
  catch (e) { await p.setContent(html, { waitUntil: 'load' }); }   // Schriften nicht erreichbar: Ersatzschrift
  try { await p.evaluate(() => document.fonts.ready); } catch (e) {}
}

(async () => {
  fs.mkdirSync(out, { recursive: true });
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 1 });
  const st = d.stile[si];
  for (const [bi, bs] of d.bildschirme.entries()) {
    const key = KEYS[bi];
    for (const [i, v] of bs.varianten.entries()) {
      await p.setViewportSize({ width: 390, height: 844 });
      await load(p, page0(st, v.html, 390, 844));
      await p.screenshot({ path: path.join(out, `${key}-${i + 1}.jpg`), type: 'jpeg', quality: 70 });
    }
    const mf = bs.varianten.find(v => v.marke === 'marktfuehrer'), p1 = bs.varianten.find(v => v.marke === 'empfehlung');
    const body = `<div style="position:relative;filter:grayscale(1)">${lab('A')}${p1.html}</div>` +
                 `<div style="position:relative;filter:grayscale(1)">${lab('B')}${mf.html}</div>`;
    await p.setViewportSize({ width: 800, height: 844 });
    await load(p, page0(st, body, 800, 844));
    await p.screenshot({ path: path.join(out, `${key}-grau-platz1-vs-marktfuehrer.jpg`), type: 'jpeg', quality: 70 });
  }
  // Stil-Übersicht: Start-Platz-1 in allen Grundstilen nebeneinander (je Stil eigene Variablen auf dem Rahmen)
  const start = d.bildschirme[0].varianten.find(v => v.marke === 'empfehlung');
  const fontsAll = d.stile.map(s => s.fonts).join('');
  const cols = d.stile.map((s, i) => `<div style="position:relative;${vars(s)}">${lab((i + 1) + ' ' + s.name + (s.marke ? ' ★' : ''))}${start.html}</div>`).join('');
  await p.setViewportSize({ width: d.stile.length * 390 + (d.stile.length - 1) * 20, height: 844 });
  await load(p, `<!doctype html><html><head><meta charset="utf-8">${fontsAll}<style>body{margin:0;background:#7d7d7d;display:flex;gap:20px}</style></head><body>${cols}</body></html>`);
  await p.screenshot({ path: path.join(out, 'stile.jpg'), type: 'jpeg', quality: 70 });
  await b.close();
})();
