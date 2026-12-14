// Rendert alle Varianten aus v1.json im Empfehlungs-Stil zu JPG (bilder/) und je Grundstil den Start (bilder/stil-<n>.jpg).
const { chromium } = require('playwright'); const fs = require('fs'); const path = require('path');
const H = __dirname, ROOT = path.join(H, '../../..'); const d = JSON.parse(fs.readFileSync(path.join(H, 'v1.json')));
fs.mkdirSync(path.join(H, 'bilder'), { recursive: true });
const doc = (st, html) => `<!doctype html><html><head><meta charset=utf-8>${st.fonts || ''}<style>:root{${Object.entries(st.vars).map(([k, v]) => k + ':' + v).join(';')}}</style></head><body>${html}</body></html>`;
(async () => {
  const b = await chromium.launch(); const pg = await b.newPage({ viewport: { width: 390, height: 844 } });
  const set = async (h) => { try { await pg.setContent(h, { waitUntil: 'load', timeout: 8000 }); } catch (e) { } };
  const emp = d.stile.find(s => s.marke === 'empfehlung');
  for (const bs of d.bildschirme) for (const v of bs.varianten) { await set(doc(emp, v.html)); await pg.screenshot({ path: path.join(ROOT, v.bild_repo), type: 'jpeg', quality: 80 }); }
  const start = d.bildschirme[0].varianten[1].html;
  for (const [i, st] of d.stile.entries()) { await set(doc(st, start)); await pg.screenshot({ path: path.join(H, `bilder/stil-${i + 1}.jpg`), type: 'jpeg', quality: 80 }); }
  await b.close(); console.log('ok');
})();
