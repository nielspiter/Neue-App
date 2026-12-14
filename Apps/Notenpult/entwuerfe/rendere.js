// Rendert Entwürfe (v2/html/*.html) als Bilder je Grundstil und prüft verbotene Beige-Hintergründe (SOLL.md 23:00).
// Aufruf: node rendere.js [Stil|alle] [Muster, z. B. "3-*"]
// Ohne Stil: Empfehlungs-Stil nach v2/bilder/<nr>-<v>.jpg; mit Stil: v2/bilder/<Stil>/<nr>-<v>.jpg.
const fs = require('fs'), path = require('path');
const { chromium } = require(require('child_process').execSync('npm root -g').toString().trim() + '/playwright');
const V = path.join(__dirname, 'v2');
let stile = JSON.parse(fs.readFileSync(path.join(V, 'stile.json')));
const ea = path.join(V, 'stile-astra.json'); if (fs.existsSync(ea)) stile = stile.concat(JSON.parse(fs.readFileSync(ea)));
function beige(hex) { const h = hex.replace('#', ''); const [r, g, b] = [0, 2, 4].map(i => parseInt(h.substr(i, 2), 16) / 255);
  const mx = Math.max(r, g, b), mn = Math.min(r, g, b), l = (mx + mn) / 2, s = mx === mn ? 0 : (mx - mn) / (l > .5 ? 2 - mx - mn : mx + mn);
  return l > .85 && s > .05 && r > b && (r - b) > 0.03 && g >= b; }
for (const s of stile) for (const k of ['--bg', '--card']) if (s.vars[k] && beige(s.vars[k])) console.log('VERBOTEN Beige:', s.name, k, s.vars[k]);
const wahl = process.argv[2], muster = new RegExp('^' + (process.argv[3] || '*').replace(/\*/g, '.*') + '\\.html$');
const ziel = stile.filter(s => wahl === 'alle' ? true : wahl ? s.name === wahl : s.marke === 'empfehlung');
(async () => {
  const br = await chromium.launch(); const pg = await br.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
  for (const s of ziel) {
    const out = wahl ? path.join(V, 'bilder', s.name) : path.join(V, 'bilder'); fs.mkdirSync(out, { recursive: true });
    const css = ':root{' + Object.entries(s.vars).map(([k, v]) => k + ':' + v).join(';') + '}body{margin:0}';
    for (const f of fs.readdirSync(path.join(V, 'html')).filter(f => muster.test(f)).sort()) {
      await pg.setContent(`<!doctype html><html><head><meta charset=utf-8>${s.fonts}<style>${css}</style></head><body>${fs.readFileSync(path.join(V, 'html', f))}</body></html>`, { waitUntil: 'networkidle' });
      await pg.waitForTimeout(150);
      await pg.screenshot({ path: path.join(out, f.replace('.html', '.jpg')), type: 'jpeg', quality: 82, clip: { x: 0, y: 0, width: 390, height: 844 } });
      console.log('ok', s.name, f);
    }
  }
  await br.close();
})();
