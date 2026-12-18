// Rendert die Platz-1-Entwürfe (und die Astra-Alternativen) neu in den drei leichten Grundstilen (Projektstandard Design 14.12.).
// Aufruf: node werkzeug/stil_v2.js  (aus Apps/Wortfang/entwuerfe)
const { chromium } = require('playwright');
const fs = require('fs');
const STILE = {
  mohn:  { ac: '#D52B23', ac2: '#2B2E35', tint: '#FDECEA' },
  tinte: { ac: '#111318', ac2: '#6B7280', tint: '#F0F1F3' },
  blau:  { ac: '#2346C8', ac2: '#2B2E35', tint: '#EAF0FD' },
};
const quellen = [];
for (const s of ['heute','runde','fangen','szenen','woerter','ich','bezahl']) quellen.push([`quellen/${s}-2.html`, `${s}-p1`]);
for (const f of fs.readdirSync('astra/quellen')) if (f.endsWith('.html')) quellen.push([`astra/quellen/${f}`, f.replace('.html','')]);
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 1 });
  for (const [src, name] of quellen) {
    let html = fs.readFileSync(src, 'utf8');
    for (const [stil, f] of Object.entries(STILE)) {
      const root = `:root{--bg:#F6F7F9;--fg:#111318;--mute:#6B7280;--ac:${f.ac};--onac:#FFFFFF;--ac2:${f.ac2};--card:#FFFFFF;--line:#E6E8EC;--rule:#ECEDF0;--radius:16px;--bw:1px;--font:-apple-system,'Inter','Helvetica Neue',Arial,sans-serif;--font-head:-apple-system,'Inter','Helvetica Neue',Arial,sans-serif;--font-mono:-apple-system,'Inter',Arial,sans-serif;--p1:#E4E7EB;--p2:#9CA3AF;--p3:#FFFFFF;--c1:${f.ac};--c2:${f.ac2};--c3:#111318;--c4:#13804B;--c5:${f.tint}}`;
      let h = html.replace(/:root\{[^}]*\}/, root);
      h = h.replace('</head>', `<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600&display=swap" rel="stylesheet"><style>*{text-transform:none!important;letter-spacing:normal!important;font-weight:inherit}h1,h2,[class$="h1"],[class$="h2"]{font-weight:600!important}[class$="bt"]{border:0!important;border-radius:999px!important;background:#111318!important;color:#fff!important;font-weight:600!important}</style></head>`);
      await p.setContent(h, { waitUntil: 'networkidle' }).catch(()=>{});
      await p.screenshot({ path: `v2/${name}-${stil}.jpg`, type: 'jpeg', quality: 82 });
    }
  }
  await b.close();
})();
