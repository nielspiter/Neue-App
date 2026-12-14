// Runde 2: je Bildschirm drei Kandidaten blind nebeneinander (unser Platz 1 + Astra a/b), alle im Grundstil Stillgrau.
// Reihenfolge je Bildschirm aus REIHE (Schlüssel in astra/vergleich_schluessel.json). Ergebnis astra/bilder/r2-<n>.jpg
const { chromium } = require('playwright'); const fs = require('fs'); const path = require('path');
const Q = path.join(__dirname, '..', 'quellen'), O = path.join(__dirname, 'bilder');
const stile = JSON.parse(fs.readFileSync(path.join(Q, 'stile.json'))); const screens = JSON.parse(fs.readFileSync(path.join(Q, 'bildschirme.json')));
const sg = stile.find(s => s.name === 'Stillgrau');
const vars = Object.assign({}, sg.vars, { '--font': "-apple-system,'Inter',sans-serif", '--font-head': "-apple-system,'Inter',sans-serif" });
const P1 = { Start: 2, WLAN: 2, Zuhause: 2, Einrichten: 3, Tagebuch: 2, Profil: 2, Bezahlen: 2 };
const REIHE = ['Cab', 'aCb', 'baC', 'Cba', 'abC', 'bCa', 'aCb']; // C = Claude Platz 1
const key = {};
(async () => {
  const b = await chromium.launch(); const p = await b.newPage({ deviceScaleFactor: 1 });
  for (let i = 0; i < screens.length; i++) {
    const s = screens[i], n = i + 1; key[s.key] = {};
    const cells = [...REIHE[i]].map((c, j) => {
      const L = 'XYZ'[j]; key[s.key][L] = c === 'C' ? `Claude ${s.key}-${P1[s.key]}` : `Astra ${n}-${c}`;
      return c === 'C' ? `<iframe srcdoc="${('<!doctype html><meta charset=utf-8><link rel=stylesheet href=\'https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&family=Azeret+Mono&display=swap\'><style>html,body{margin:0;overflow:hidden}:root{' + Object.entries(vars).map(([k, v]) => k + ':' + v).join(';') + '}</style>' + s.varianten[P1[s.key] - 1].html).replace(/&/g, '&amp;').replace(/"/g, '&quot;')}"`
        : `<iframe src="file://${path.join(__dirname, 'html', `${n}-${c}-stillgrau.html`)}"`;
    }).map((f, j) => `<div><div style="font:700 22px Arial;padding:6px 0">${screens[i].key} · ${'XYZ'[j]}</div>${f} width=390 height=844 style="border:0;outline:1px solid #999"></iframe></div>`);
    fs.writeFileSync(path.join(O, '_v.html'), `<body style="margin:0;display:flex;gap:28px;padding:20px;background:#fff">${cells.join('')}</body>`);
    await p.setViewportSize({ width: 3 * 418 + 40, height: 934 }); await p.goto('file://' + path.join(O, '_v.html')); await p.waitForTimeout(1500);
    await p.screenshot({ path: path.join(O, `r2-${n}.jpg`), type: 'jpeg', quality: 80 });
  }
  fs.unlinkSync(path.join(O, '_v.html')); fs.writeFileSync(path.join(__dirname, 'vergleich_schluessel.json'), JSON.stringify(key, null, 1)); await b.close();
})();
