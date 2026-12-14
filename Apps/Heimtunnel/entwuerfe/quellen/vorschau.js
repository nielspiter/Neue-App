// Schnelle Vorschau: rendert alle Varianten eines Bildschirms (oder aller) in allen 3 Stilen als Tafel.
// Aufruf: python3 bauen.py && node vorschau.js [Bildschirm] [Stil-Index 0..2|alle]  → ../bilder/vorschau-<Bildschirm>-<stil>.jpg
const { chromium } = require('playwright'); const fs = require('fs'); const path = require('path');
const HERE = __dirname, OUT = path.join(HERE, '..', 'bilder'); fs.mkdirSync(OUT, { recursive: true });
const stile = JSON.parse(fs.readFileSync(path.join(HERE, 'stile.json'))), screens = JSON.parse(fs.readFileSync(process.env.VJSON || path.join(HERE, 'bildschirme.json')));
const want = process.argv[2], si = process.argv[3] || '0';
(async () => {
  const b = await chromium.launch(); const page = await b.newPage();
  for (const s of screens.filter(s => !want || s.key === want)) for (const k of (si === 'alle' ? [0, 1, 2] : [+si])) {
    const st = stile[k], vs = s.varianten;
    const html = '<!doctype html><html><head><meta charset=utf-8>' + st.fonts + '<style>body{margin:0}:root{' + Object.entries(st.vars).map(([a, v]) => a + ':' + v).join(';') +
      '}</style></head><body><div style="display:flex;gap:24px;padding:16px;background:#fff;width:max-content">' + vs.map((v, n) =>
      '<div><div style="font:600 18px Arial;padding:4px 0 8px">' + s.key + '-' + (n + 1) + (v.marke ? ' · ' + v.marke : '') + '</div><div style="width:390px;height:844px;overflow:hidden;outline:1px solid #ccc">' + v.html + '</div></div>').join('') + '</div></body></html>';
    await page.setViewportSize({ width: vs.length * 414 + 40, height: 900 });
    try { await page.setContent(html, { waitUntil: 'load', timeout: 15000 }); } catch (e) { await page.setContent(html.replace(st.fonts, ''), { waitUntil: 'load' }); }
    await page.evaluate(() => document.fonts.ready);
    const f = path.join(OUT, `vorschau-${s.key}-${k + 1}.jpg`); await page.screenshot({ path: f, type: 'jpeg', quality: 80, fullPage: true }); console.log(f);
  }
  await b.close();
})();
