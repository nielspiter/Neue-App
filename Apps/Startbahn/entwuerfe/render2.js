// Bilder Runde 2: bilder/<stil>-start.png (alle Stile), bilder/hoehenluft-<bildschirm>-<n>.png (alle Varianten im empfohlenen Stil),
// grau/<bildschirm>-platz1.png (Graustufen-Gegenprobe). Aufruf: node render2.js
const { chromium } = require('playwright'); const fs = require('fs');
const H = __dirname; fs.mkdirSync(H + '/bilder', { recursive: true }); fs.mkdirSync(H + '/grau', { recursive: true });
(async () => {
  const b = await chromium.launch(); const pg = await b.newPage({ viewport: { width: 1800, height: 1000 }, deviceScaleFactor: 1 });
  for (const s of ['hoehenluft', 'lagune', 'startlicht']) {
    await pg.goto('file://' + H + '/auswahl.html?stil=' + s); await pg.addStyleTag({ content: 'header.top{position:static}' }); await pg.waitForTimeout(1500);
    await pg.locator('#s-start .var.emp .ph').screenshot({ path: `${H}/bilder/${s}-start.png` });
    if (s !== 'hoehenluft') continue;
    for (const sec of await pg.$$eval('section', x => x.map(e => e.id.slice(2)))) {
      const n = await pg.locator(`#s-${sec} .ph`).count();
      for (let i = 0; i < n; i++) await pg.locator(`#s-${sec} .ph`).nth(i).screenshot({ path: `${H}/bilder/hoehenluft-${sec}-${i}.png` });
    }
    await pg.addStyleTag({ content: '.ph{filter:grayscale(1)}' });
    for (const sec of await pg.$$eval('section', x => x.map(e => e.id.slice(2))))
      await pg.locator(`#s-${sec} .var.emp .ph`).screenshot({ path: `${H}/grau/${sec}-platz1.png` });
  }
  await b.close();
})();
