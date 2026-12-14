// Bilder der Entwürfe Runde 2. Aufruf: node render.js
// bilder/<stil>-<bildschirm>.png (Empfehlung „frachtbrief“ alle Bildschirme, übrige Stile nur Start),
// grau/<bildschirm>-platz1.png und grau/<bildschirm>-marktfuehrer.png (erste .dev je Abschnitt in ../auswahl.html).
const { chromium } = require('playwright');
const fs = require('fs'), path = require('path');
const H = __dirname;
fs.mkdirSync(H + '/bilder', { recursive: true }); fs.mkdirSync(H + '/grau', { recursive: true });
(async () => {
  const b = await chromium.launch();
  const pg = await b.newPage({ viewport: { width: 390, height: 854 }, deviceScaleFactor: 1 });
  for (const f of fs.readdirSync(H + '/screens').sort()) {
    const n = f.slice(0, -5);
    if (!(n.startsWith('briefmarke-') || n.endsWith('-start'))) continue;
    await pg.goto('file://' + H + '/screens/' + f); await pg.waitForTimeout(800);
    await pg.locator('.ph').screenshot({ path: `${H}/bilder/${n}.png` });
    if (n.startsWith('briefmarke-')) {
      await pg.addStyleTag({ content: 'html{filter:grayscale(1)}' });
      await pg.locator('.ph').screenshot({ path: `${H}/grau/${n.slice(11)}-platz1.png` });
    }
  }
  const map = { start: 's-start', add: 's-add', menu: 's-bar', detail: 's-detail', pickup: 's-pickup', returns: 's-returns', profile: 's-profile', welcome: 's-welcome' };
  const p2 = await b.newPage({ viewport: { width: 1400, height: 1000 }, deviceScaleFactor: 1 });
  await p2.goto('file://' + path.resolve(H, '../auswahl.html')); await p2.waitForTimeout(500);
  await p2.addStyleTag({ content: 'html{filter:grayscale(1)}' });
  const ids = await p2.$$eval('section', s => s.map(x => x.id));
  for (const [k, id] of Object.entries(map)) {
    const sel = ids.includes(id) ? `#${id} .dev` : null;
    if (!sel) { console.log('fehlt', id, ids.join(',')); continue; }
    await p2.locator(sel).first().screenshot({ path: `${H}/grau/${k}-marktfuehrer.png` });
  }
  await b.close();
})();
