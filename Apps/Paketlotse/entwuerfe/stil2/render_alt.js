// Frühere Empfehlung je Bildschirm (Runde 1, ../auswahl.html) in Farbe: alt/<bildschirm>-runde1.png
const { chromium } = require('playwright'); const fs = require('fs'), path = require('path'); const H = __dirname;
fs.mkdirSync(H + '/alt', { recursive: true });
(async () => {
  const b = await chromium.launch(); const p = await b.newPage({ viewport: { width: 1400, height: 1000 } });
  await p.goto('file://' + path.resolve(H, '../auswahl.html')); await p.waitForTimeout(500);
  const map = { start: 's-start', add: 's-add', menu: 's-bar', detail: 's-detail', pickup: 's-pickup', returns: 's-returns', profile: 's-profile', welcome: 's-welcome' };
  for (const [k, id] of Object.entries(map)) await p.locator(`#${id} article.is-e .dev`).first().screenshot({ path: `${H}/alt/${k}-runde1.png` });
  await b.close();
})();
