// Entwürfe Fassung 2 (Auftrag 23:05, DESIGN_STANDARD 23:25): 3 leichte Claude-Grundstile auf die 6 Platz-1-Bildschirme.
// node werkzeug/v2.js  → v2/quellen/*.html, v2/bilder/*.jpg, v2/tafel-*.jpg
const fs = require('fs'), path = require('path');
const ROOT = path.join(__dirname, '..'), OUT = path.join(ROOT, 'v2');
const NEU = require('./v2_screens');
const BS = Object.entries(NEU).map(([t, h]) => [t, [{ html: h }]]);
const P1 = { Heute: 5, Aufzeichnen: 2, Auswertung: 4, Runden: 2, Verlauf: 2, Ich: 2 };
const gf = q => `https://fonts.googleapis.com/css2?${q}&display=swap`;
const basis = { '--bg': '#F6F7F9', '--card': '#FFFFFF', '--ink': '#111318', '--sub': '#6B7280', '--line': '#ECEDF0', '--hair': '#ECEDF0',
  '--onac': '#FFFFFF', '--warn': '#E5484D', '--ok': '#12A27A', '--radius': '20px', '--rule': '1px' };
const STILE = [
  { id: 'A', name: 'Morgenlauf', idee: 'klarer, kühler Morgen: frisches Blau, Minze nur für das Bestzeit-Ich',
    vars: { ...basis, '--ac': '#2F5BFF', '--ac2': '#12B886', '--tint': '#EAF0FF', '--font': "'Inter',sans-serif", '--font-head': "'Inter',sans-serif", '--font-num': "'Inter',sans-serif" },
    fonts: gf('family=Inter:wght@300;400;500;600') },
  { id: 'B', name: 'Reflex', idee: 'Reflexstreifen an der Laufjacke: Schwarz-Weiß, Neon-Reflexgelb nur als Fläche (nie Schrift), schwarzer Hauptknopf',
    vars: { ...basis, '--bg': '#FFFFFF', '--card': '#F6F7F9', '--ac': '#111318', '--ac2': '#C8F031', '--tint': '#E9EBEF', '--ok': '#0F7F63', '--font': "'Manrope',sans-serif", '--font-head': "'Manrope',sans-serif", '--font-num': "'Manrope',sans-serif" },
    fonts: gf('family=Manrope:wght@300;400;600;700') },
  { id: 'C', name: 'Tartan', idee: 'rote Kunststoffbahn im Stadion: Bahnrot als einziger Akzent, viel Weiß, feine Bahnlinien',
    vars: { ...basis, '--ac': '#F0433A', '--ac2': '#2F5BFF', '--tint': '#FDECEB', '--font': "'Plus Jakarta Sans',sans-serif", '--font-head': "'Plus Jakarta Sans',sans-serif", '--font-num': "'Plus Jakarta Sans',sans-serif" },
    fonts: gf('family=Plus+Jakarta+Sans:wght@300;400;600;700') },
];
// leichter machen: dicke Kanten, Versalien-Etiketten und harte Schatten der alten Entwürfe dämpfen
const leicht = '';
const doc = (st, body) => `<!doctype html><html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=390"><link rel="stylesheet" href="${st.fonts}"><style>:root{${Object.entries(st.vars).map(([k, v]) => `${k}:${v}`).join(';')}}html,body{margin:0;background:var(--bg)}${leicht}</style></head><body>${body}</body></html>`;
module.exports = { STILE, P1 };
if (require.main !== module) return;
(async () => {
  for (const d of ['quellen', 'bilder']) fs.mkdirSync(path.join(OUT, d), { recursive: true });
  const { chromium } = require('/opt/node-tools/node_modules/playwright');
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 1 });
  for (const st of STILE) for (const [t, vs] of BS) {
    const html = doc(st, vs[0].html);
    fs.writeFileSync(path.join(OUT, 'quellen', `${st.id}-${t}.html`), html);
    await p.setContent(html, { waitUntil: 'networkidle' }); await p.evaluate(() => document.fonts.ready);
    await p.screenshot({ path: path.join(OUT, 'bilder', `${st.id}-${t}.jpg`), type: 'jpeg', quality: 80, clip: { x: 0, y: 0, width: 390, height: 844 } });
  }
  // Tafeln: je Stil alle 6 Bildschirme nebeneinander
  for (const st of STILE) {
    const imgs = BS.map(([t]) => `<img src="data:image/jpeg;base64,${fs.readFileSync(path.join(OUT, 'bilder', `${st.id}-${t}.jpg`)).toString('base64')}" style="width:390px;height:844px">`).join('');
    await p.setViewportSize({ width: 6 * 390 + 7 * 20, height: 884 });
    await p.setContent(`<body style="margin:0;padding:20px;background:#ddd;display:flex;gap:20px">${imgs}</body>`, { waitUntil: 'load' });
    await p.screenshot({ path: path.join(OUT, `tafel-${st.id}.jpg`), type: 'jpeg', quality: 70 });
  }
  await b.close(); console.log('fertig');
})();
