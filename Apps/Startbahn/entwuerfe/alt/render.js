// Bilder: bilder/<stil>-start.png (alle Stile), bilder/bordkarte-<bildschirm>-<n>.png (alle Varianten im empfohlenen Stil),
// grau/<bildschirm>-platz1.png und -marktfuehrer.png (Graustufen-Gegenprobe). Aufruf: node render.js
const { chromium } = require('playwright'); const fs = require('fs');
const H = __dirname; fs.mkdirSync(H + '/bilder', { recursive: true }); fs.mkdirSync(H + '/grau', { recursive: true });
(async () => {
  const b = await chromium.launch(); const pg = await b.newPage({ viewport: { width: 1800, height: 1000 }, deviceScaleFactor: 1 });
  for (const s of ['bordkarte', 'klappanzeige', 'flugschreiber', 'hoehenkarte', 'nachtflug']) {
    await pg.goto('file://' + H + '/auswahl.html?stil=' + s); await pg.addStyleTag({ content: 'header.top{position:static}' }); await pg.waitForTimeout(1200);
    await pg.locator('#s-start .var.emp .ph').screenshot({ path: `${H}/bilder/${s}-start.png` });
    if (s !== 'bordkarte') continue;
    for (const sec of await pg.$$eval('section', x => x.map(e => e.id.slice(2)))) {
      const n = await pg.locator(`#s-${sec} .ph`).count();
      for (let i = 0; i < n; i++) await pg.locator(`#s-${sec} .ph`).nth(i).screenshot({ path: `${H}/bilder/bordkarte-${sec}-${i}.png` });
    }
    await pg.addStyleTag({ content: '.ph{filter:grayscale(1)}' });
    for (const sec of await pg.$$eval('section', x => x.map(e => e.id.slice(2)))) {
      await pg.locator(`#s-${sec} .var.emp .ph`).screenshot({ path: `${H}/grau/${sec}-platz1.png` });
      await pg.locator(`#s-${sec} .var.mfx .ph`).screenshot({ path: `${H}/grau/${sec}-marktfuehrer.png` });
    }
  }
  await b.close();
})();
