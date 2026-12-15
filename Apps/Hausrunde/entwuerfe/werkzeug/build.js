// Erzeugt quellen/*.html und rendert bilder/ (node build.js [nurQuellen])
const fs = require('fs'), path = require('path');
const ROOT = path.join(__dirname, '..', 'alt');
const stile = require('./stile');
const BS = [['Heute', 's_heute'], ['Aufzeichnen', 's_auf'], ['Auswertung', 's_ausw'], ['Runden', 's_runden'], ['Verlauf', 's_verlauf'], ['Ich', 's_ich']]
  .filter(([, f]) => fs.existsSync(path.join(__dirname, f + '.js')))
  .map(([t, f]) => [t, require('./' + f)]);
// leichte Verkleinerung ohne Änderung der Darstellung
const mini = h => h.replace(/;"/g, '"').replace(/:0px/g, ':0').replace(/ +/g, ' ');
for (const [, vs] of BS) vs.forEach(v => { v.html = mini(v.html); });
module.exports = { BS };
const rootCss = (st) => `:root{${Object.entries(st.vars).map(([k, v]) => `${k}:${v}`).join(';')}}`;
const doc = (st, body, grau) => `<!doctype html><html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=390"><link rel="stylesheet" href="${st.fonts}"><style>${rootCss(st)}html,body{margin:0;background:var(--bg)}${grau ? 'body{filter:grayscale(1)}' : ''}</style></head><body>${body}</body></html>`;
const emp = stiles => stiles.find(s => s.marke === 'empfehlung');

for (const [t, vs] of BS) vs.forEach((v, i) => {
  fs.writeFileSync(path.join(ROOT, 'quellen', `${t}-${i + 1}.html`), doc(emp(stile), v.html));
  const kb = Buffer.byteLength(v.html) / 1024;
  if (kb > 8.6) console.log('ZU GROSS', t, i + 1, kb.toFixed(1));
});
if (process.argv[2] === 'nurQuellen' || require.main !== module) return;

(async () => {
  const { chromium } = require('/opt/node-tools/node_modules/playwright');
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 1 });
  let fontsOk = true;
  p.on('requestfailed', r => { if (/fonts/.test(r.url())) fontsOk = false; });
  const shot = async (html, file) => {
    await p.setContent(html, { waitUntil: 'networkidle' });
    await p.evaluate(() => document.fonts.ready);
    await p.screenshot({ path: file, type: 'jpeg', quality: 80, clip: { x: 0, y: 0, width: 390, height: 844 } });
  };
  const nur = process.argv[2];
  for (const [t, vs] of BS) {
    if (nur && nur !== t && nur !== 'alle') continue;
    for (let i = 0; i < vs.length; i++) {
      await shot(doc(emp(stile), vs[i].html), path.join(ROOT, 'bilder', `${t}-${i + 1}.jpg`));
      await shot(doc(emp(stile), vs[i].html, true), path.join(ROOT, 'bilder', 'grau', `${t}-${i + 1}.jpg`));
      if (i === 0) await shot(doc(emp(stile), vs[i].html, true), path.join(ROOT, 'astra-eingabe', `marktfuehrer-${BS.findIndex(x => x[0] === t) + 1}.jpg`));
    }
  }
  const heute = BS.find(x => x[0] === 'Heute')[1];
  const ei = heute.findIndex(v => v.marke === 'empfehlung');
  for (let k = 0; k < stile.length; k++) {
    await shot(doc(stile[k], heute[ei].html), path.join(ROOT, 'bilder', `stil-${k + 1}-start.jpg`));
    await shot(doc(stile[k], heute[ei].html, true), path.join(ROOT, 'bilder', 'grau', `stil-${k + 1}-start.jpg`));
  }
  await b.close();
  console.log('fertig, Google Fonts geladen:', fontsOk);
})();
