// Setzt die Beispielseiten (Text aus Resources/*.json) und misst jedes Wort. Danach: python3 foto.py
// Aufruf: node seiten.js <Arbeitsordner>
const { chromium } = require('/opt/node22/lib/node_modules/playwright'); const fs = require('fs');
const R = __dirname + '/../../Resources/', out = process.argv[2];
const FILES = { 'diabetes-DE': 'DemoStudy', 'diabetes-EN': 'DemoStudyEN' };
for (const n of ['antidiabetics', 'kidney', 'pancreas']) for (const l of ['DE', 'EN']) FILES[`${n}-${l}`] = `Sample-${n}-${l}`;
// Vier Sorten Blatt, damit man die Skripte in der Liste sofort auseinanderhält: gedruckt mit und ohne Serifen (Liberation, frei, im System),
// Mitschrift in blauer Tinte auf Linien (Caveat, OFL) und in dunkler Tinte auf Karos (Nothing You Could Do, OFL).
const face = [['Hand', 400, 'nothing-you-could-do-latin-400-normal'], ['Tinte', 500, 'caveat-latin-500-normal']]
  .map(([n, w, f]) => `@font-face{font-family:${n};font-weight:${w};src:url(data:font/woff2;base64,${fs.readFileSync(`${__dirname}/${f}.woff2`).toString('base64')})}`).join('');
const PEN = '#2b45a6';
const hand = (t, x, y, s = 38, r = -4) => `<text transform="translate(${x} ${y}) rotate(${r})" font-family="Hand" font-size="${s}" fill="${PEN}" stroke="${PEN}" stroke-width=".9">${t}</text>`;
const stroke = d => `<path d="${d}" fill="none" stroke="${PEN}" stroke-width="3.2" stroke-linecap="round" stroke-linejoin="round"/>`;
const tube = (d, w) => `<path d="${d}" fill="none" stroke="#2b2e36" stroke-width="${w}" stroke-linejoin="round"/><path d="${d}" fill="none" stroke="#dfe4ec" stroke-width="${w - 5}" stroke-linejoin="round"/>`;
const num = (n, x, y) => `<circle cx="${x}" cy="${y}" r="17" fill="#fff" stroke="#2b2e36" stroke-width="2"/><text x="${x}" y="${y + 8}" text-anchor="middle" font-size="23">${n}</text>`;
// Schema eines Nephrons: Kapsel (1), proximaler Tubulus (2), Henle-Schleife (3), distaler Tubulus (4), Sammelrohr (5). Lage nach OpenStax 25.6.
const LOOK = {
  diabetes: { font: 'Liberation Serif', ink: '#141414', size: 36, head: 38, weight: 400 },
  kidney: { font: 'Liberation Sans', ink: '#1b1f27', headInk: '#1f4fa8', size: 32, head: 36, weight: 400 },
  antidiabetics: { font: 'Tinte', ink: '#2440a0', size: 43, head: 48, weight: 500, paper: 'lined', isHand: true },
  pancreas: { font: 'Hand', ink: '#23262e', size: 34, head: 36, weight: 400, thick: 1.1, paper: 'squared', isHand: true }
};
// Linien und Karos liegen im Zeilenraster der Seite (56).
const lines = (kind) => {
  let d = '';
  if (kind) for (let y = 71; y < 1414; y += kind === 'lined' ? 56 : 28) d += `M0 ${y + 0.5}H1000`;
  if (kind === 'squared') for (let x = 6; x < 1000; x += 28) d += `M${x} 0V1414`;
  const margin = kind === 'lined' ? '<path d="M66 0V1414" stroke="#e58f96" stroke-width="2.4"/>' : '';
  return kind ? `<path d="${d}" stroke="${kind === 'lined' ? '#a9bcd9' : '#c3d0e3'}" stroke-width="${kind === 'lined' ? 2 : 1.7}"/>${margin}` : '';
};
const nephron = f => `<g font-family="Liberation Sans" fill="#1f1f1f"><path d="M90 1108H920" stroke="#8b8f98" stroke-width="2" stroke-dasharray="10 8"/>
<text x="90" y="1096" font-size="25" fill="#444">${f.cortex}</text><text x="90" y="1138" font-size="25" fill="#444">${f.medulla}</text>
${tube('M800 930V1340', 32)}${tube('M500 1080V1250C500 1290 548 1290 548 1250V1190', 12)}
${tube('M548 1210V1010C548 950 600 950 600 1000S652 1050 652 1000S704 950 704 990S740 1010 790 1010', 20)}
${tube('M330 1000C360 1000 364 950 392 950S420 1050 448 1050S470 960 486 960S500 990 500 1100', 24)}
<path d="M335 988A48 48 0 1 0 335 1012" fill="#fff" stroke="#2b2e36" stroke-width="3"/>
<path d="M190 978C230 978 246 984 262 990C240 960 280 950 284 980C296 956 326 976 304 994C330 1004 312 1034 292 1016C288 1040 252 1034 266 1008C246 1016 230 1022 190 1022" fill="none" stroke="#2b2e36" stroke-width="7" stroke-linejoin="round"/>
<path d="M800 1290V1326M790 1314L800 1328L810 1314" fill="none" stroke="#2b2e36" stroke-width="3"/>
${num(1, 288, 922)}${num(2, 448, 922)}${num(3, 456, 1262)}${num(4, 652, 922)}${num(5, 850, 1200)}
<text x="90" y="1384" font-size="25" fill="#444">${f.caption}</text></g>
${hand(f.note[0], 596, 1172, 38, -5)}${hand(f.note[1], 600, 1220, 38, -5)}`;
const page = (d, look) => {
  // Kopfzeile, Zeilen und Leerzeilen liegen im selben Raster (56), damit Ausschnitte nie eine Zeile anschneiden.
  let y = 140, s = '', rows = [];
  d.page.forEach((l, i) => {
    const h = l.startsWith('# '), t = h ? l.slice(2) : l;
    if (h && i) y += 56;                       // eine ganze Leerzeile
    s += `<text class="row" x="90" y="${y + 33}" font-size="${h ? look.head : look.size}" font-weight="${h && !look.isHand ? 600 : look.weight}"${h && look.headInk ? ` fill="${look.headInk}"` : ''}${look.isHand ? ` stroke="${look.ink}" stroke-width="${(h ? 1.2 : 0) + (look.thick || 0)}"` : ''}>${t.replace(/&/g, '&amp;')}</text>`;
    rows.push(y); y += 56;
  });
  return { rows, svg: `<svg width="1000" height="1414" viewBox="0 0 1000 1414" style="display:block;background:#fff">${lines(look.paper)}<g font-family="${look.font}" fill="${look.ink}">
<text x="90" y="58" font-size="${look.isHand ? 30 : 25}" fill="${look.isHand ? look.ink : '#444'}">${d.header}</text><text x="920" y="58" text-anchor="end" font-size="${look.isHand ? 30 : 25}" fill="${look.isHand ? look.ink : '#444'}">${d.number}</text>
${look.isHand ? '' : '<rect x="90" y="73" width="830" height="1.5" fill="#777"/>'}${s}</g><g id="pen"></g>${d.figure ? nephron(d.figure) : ''}</svg>` };
};
(async () => {
  const b = await chromium.launch(), p = await b.newPage({ viewport: { width: 1000, height: 1414 }, deviceScaleFactor: 3 }), all = {};
  for (const [name, file] of Object.entries(FILES)) {
    const d = JSON.parse(fs.readFileSync(R + file + '.json')), { rows, svg } = page(d, LOOK[name.split('-')[0]]);
    await p.setContent(`<style>${face}body{margin:0}</style>${svg}<span style="font-family:Hand">.</span><span style="font-family:Tinte;font-weight:500">.</span>`);
    await p.evaluate(() => Promise.all(['30px Hand', '500 30px Tinte'].map(f => document.fonts.load(f))));
    all[name] = { file, rows: await p.evaluate(({ rows, note, i, draw }) => {
      const res = [...document.querySelectorAll('.row')].map((el, k) => {
        let w = el.getComputedTextLength();
        if (w > 830) { el.setAttribute('font-size', el.getAttribute('font-size') * 830 / w); }
        const t = el.textContent, words = []; let from = 0;
        for (const part of t.split(' ')) { const a = el.getStartPositionOfChar(from).x, z = el.getEndPositionOfChar(from + part.length - 1).x; words.push([a, z]); from += part.length + 1; }
        return { y: rows[k], words };
      });
      const r = res[i], end = r.words.at(-1)[1], n = end - 90;
      document.getElementById('pen').innerHTML = draw.replace(/X0/g, 93).replace(/XA/g, 90 + n * .3).replace(/XB/g, 90 + n * .7).replace(/XE/g, end - 3).replace(/XN/g, end + 28)
        .replace(/Y1/g, r.y + 45).replace(/Y2/g, r.y + 41).replace(/Y3/g, r.y + 49).replace(/Y4/g, r.y + 43).replace(/YN/g, r.y + 33);
      return res;
    }, { rows, i: d.note_line, draw: stroke('MX0 Y1CXA Y2 XB Y3 XE Y4') + hand(d.handwriting, 'XN', 'YN') }) };
    await p.screenshot({ path: `${out}/${name}.png`, clip: { x: 0, y: 0, width: 1000, height: 1414 } });
  }
  fs.writeFileSync(`${out}/woerter.json`, JSON.stringify(all)); await b.close();
})();
