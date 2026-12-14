// Bilder von Astras Entwürfen: bilder/<id>.png
const { chromium } = require('playwright'); const fs = require('fs'); const H = __dirname;
fs.mkdirSync(H + '/bilder', { recursive: true });
(async () => { const b = await chromium.launch(); const p = await b.newPage({ viewport: { width: 390, height: 844 } });
  for (const f of fs.readdirSync(H + '/screens').sort()) { await p.goto('file://' + H + '/screens/' + f); await p.waitForTimeout(700);
    const el = p.locator('.ph').first(); if (await el.count()) await el.screenshot({ path: `${H}/bilder/${f.slice(0, -5)}.png` }); else console.log('kein .ph', f); }
  await b.close(); })();
