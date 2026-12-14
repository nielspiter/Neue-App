// Rendert alle Entwürfe zu JPG (Playwright, Chromium, deviceScaleFactor 1).
// Aufruf: node Apps/Heimtunnel/entwuerfe/quellen/render.js   (vorher python3 bauen.py)
// Ergebnis in ../bilder/: <Bildschirm>-<n>.jpg (Empfehlungs-Stil), stil-<k>-Start.jpg, graustufen-platz1-vs-marktfuehrer.jpg,
// sowie Bildtafeln für Astra in docs/qualitaet/gegenlesen/eingabe/design-vpn/ (blind, gemischte Reihenfolge) und neutrale Marktführer-Bilder m-<k>.jpg.
const { chromium } = require('playwright');
const fs = require('fs');
const path = require('path');
const HERE = __dirname;
const OUT = path.join(HERE, '..', 'bilder');
const AST = process.env.AST || path.join(HERE, '..', '..', '..', '..', 'docs', 'qualitaet', 'gegenlesen', 'eingabe', 'design-vpn');
fs.mkdirSync(OUT, { recursive: true });
fs.mkdirSync(AST, { recursive: true });
const stile = JSON.parse(fs.readFileSync(path.join(HERE, 'stile.json')));
const screens = JSON.parse(fs.readFileSync(path.join(HERE, 'bildschirme.json')));
const blind = JSON.parse(fs.readFileSync(path.join(HERE, 'blind.json')));
const rec = stile.find(s => s.marke === 'empfehlung');
// neutraler Stil für Marktführer-Vorlagen an Astra (Systemschrift, Grau/Blau-neutral)
const NEUTRAL = { vars: { '--bg': '#FFFFFF', '--fg': '#1C1C1E', '--mute': '#6C6C70', '--ac': '#3A3A3C', '--ac2': '#8E8E93', '--warn': '#B0413E',
  '--on-ac': '#FFFFFF', '--card': '#F2F2F4', '--line': '#1C1C1E', '--hair': '#D1D1D6', '--radius': '10px', '--stroke': '4px',
  '--font': '-apple-system,Arial,sans-serif', '--font-head': '-apple-system,Arial,sans-serif', '--font-mono': 'Menlo,monospace' }, fonts: '' };
let FONTS = true;
const wrap = (st, html, extra = '') => '<!doctype html><html><head><meta charset=utf-8>' + (FONTS ? (st.fonts || '') : '') +
  '<style>html,body{margin:0;overflow:hidden}:root{' + Object.entries(st.vars).map(([k, v]) => k + ':' + v).join(';') + '}' + extra + '</style></head><body>' + html + '</body></html>';
const label = t => '<div style="font:700 22px Arial;padding:6px 0 8px;color:#111">' + t + '</div>';

(async () => {
  const b = await chromium.launch();
  const ctx = await b.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 1 });
  const page = await ctx.newPage();
  try { await page.setContent(wrap(rec, '<p>x</p>'), { waitUntil: 'load', timeout: 8000 }); } catch (e) { FONTS = false; console.log('Google Fonts nicht erreichbar – Ersatzschriften'); }
  const shot = async (st, html, file) => {
    await page.setViewportSize({ width: 390, height: 844 });
    await page.setContent(wrap(st, html), { waitUntil: 'load', timeout: 20000 });
    await page.evaluate(() => document.fonts.ready);
    await page.screenshot({ path: file, type: 'jpeg', quality: 82 });
  };
  for (const s of screens) for (let n = 0; n < s.varianten.length; n++)
    await shot(rec, s.varianten[n].html, path.join(OUT, `${s.key}-${n + 1}.jpg`));
  const start = screens.find(s => s.key === 'Start');
  const sv = start.varianten.find(v => v.marke === 'empfehlung');
  for (let k = 0; k < stile.length; k++) await shot(stile[k], sv.html, path.join(OUT, `stil-${k + 1}-Start.jpg`));
  // neutrale Marktführer-Nachzeichnungen (für Astras Entwurfsauftrag)
  for (let i = 0; i < screens.length; i++)
    await shot(NEUTRAL, screens[i].varianten.find(v => v.marke === 'marktfuehrer').html, path.join(AST, `m-${i + 1}.jpg`));

  // Tafeln: mehrere Bildschirme nebeneinander mit Beschriftung
  const sheet = async (cells, file, gray = false, st = rec) => {
    const cols = cells.length;
    const html = '<div style="display:flex;gap:28px;padding:20px;background:#fff;width:max-content' + (gray ? ';filter:grayscale(1)' : '') + '">' +
      cells.map(c => '<div>' + label(c.t) + '<div style="width:390px;height:844px;overflow:hidden;outline:1px solid #999">' + c.h + '</div></div>').join('') + '</div>';
    await page.setViewportSize({ width: cols * 418 + 40, height: 844 + 90 });
    await page.setContent(wrap(st, html), { waitUntil: 'load', timeout: 30000 });
    await page.evaluate(() => document.fonts.ready);
    await page.screenshot({ path: file, type: 'jpeg', quality: 78, fullPage: true });
  };
  // Blind-Tafeln je Bildschirm (Reihenfolge aus blind.json, Namen nur Buchstaben)
  for (let i = 0; i < screens.length; i++) {
    const s = screens[i];
    const order = blind[s.key];
    await sheet(order.map((n, j) => ({ t: `${s.key} · ${'ABCDE'[j]}`, h: s.varianten[n - 1].html })), path.join(AST, `vpn2-${i + 1}.jpg`));
  }
  // Stile-Tafel (Start-Empfehlung in allen 5 Stilen)
  {
    const html = '<div style="display:flex;gap:28px;padding:20px;background:#fff;width:max-content">' + stile.map((st, k) =>
      '<div>' + label('Stil ' + (k + 1)) + '<div style="width:390px;height:844px;overflow:hidden;outline:1px solid #999;' +
      Object.entries(st.vars).map(([a, v]) => a + ':' + v).join(';') + '">' + sv.html + '</div></div>').join('') + '</div>';
    const fl = stile.map(s => s.fonts).join('');
    await page.setViewportSize({ width: stile.length * 418 + 40, height: 934 });
    await page.setContent('<!doctype html><html><head><meta charset=utf-8>' + (FONTS ? fl : '') + '<style>body{margin:0}</style></head><body>' + html + '</body></html>', { waitUntil: 'load', timeout: 30000 });
    await page.evaluate(() => document.fonts.ready);
    await page.screenshot({ path: path.join(AST, 'vpn2-stile.jpg'), type: 'jpeg', quality: 78, fullPage: true });
    await page.screenshot({ path: path.join(OUT, 'stile-start.jpg'), type: 'jpeg', quality: 78, fullPage: true });
  }
  // Graustufen-Gegenprobe: oben Marktführer, unten Platz 1, alle 7 Bildschirme, ohne Namen
  const pick = m => screens.map(s => s.varianten.find(v => v.marke === m).html);
  const mf = pick('marktfuehrer'), p1 = pick('empfehlung');
  for (const [part, idx] of [[1, [0, 1, 2, 3]], [2, [4, 5, 6]]]) {
    const cells = idx.flatMap(i => [{ t: `Bild ${i + 1} · links`, h: mf[i] }, { t: `Bild ${i + 1} · rechts`, h: p1[i] }]);
    await sheet(cells, path.join(AST, `vpn2-grau-${part}.jpg`), true);
  }
  await sheet(mf.slice(0, 4).map((h, i) => ({ t: 'L' + (i + 1), h })).concat(p1.slice(0, 4).map((h, i) => ({ t: 'R' + (i + 1), h }))),
    path.join(OUT, 'graustufen-platz1-vs-marktfuehrer.jpg'), true);
  await b.close();
  console.log('fertig', fs.readdirSync(OUT).length, 'Bilder;', fs.readdirSync(AST).length, 'Astra-Bilder; Fonts:', FONTS);
})();
